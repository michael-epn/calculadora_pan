import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/sync_status.dart';
import '../../library/domain/bread_collection.dart';
import '../../library/domain/recipe.dart';
import '../domain/user_profile.dart';
import 'cloudinary_uploader.dart';

class OfflineSyncCoordinator {
  OfflineSyncCoordinator({
    required this._database,
    required this._uploader,
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    Connectivity? connectivity,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _firestore = firestore ?? FirebaseFirestore.instance,
       _connectivity = connectivity ?? Connectivity();

  final AppDatabase _database;
  final CloudinaryUploader _uploader;
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final Connectivity _connectivity;
  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  final List<StreamSubscription<dynamic>> _remoteSubscriptions = [];
  bool _running = false;
  bool _runAgain = false;
  bool _paused = false;
  bool _disposed = false;
  bool _uploadFailureDuringRun = false;
  String? _listeningUserId;
  Timer? _retryTimer;

  Future<void> pause() {
    _paused = true;
    return Future<void>.value();
  }

  void resume() {
    _paused = false;
    unawaited(synchronize());
  }

  void start() {
    _authSubscription ??= _auth.authStateChanges().listen(
      (user) {
        _listenForRemoteChanges(user);
        unawaited(synchronize());
      },
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('Firebase authentication stream failed: $error');
      },
    );
    _connectivitySubscription ??= _connectivity.onConnectivityChanged.listen(
      (results) {
        if (results.any((result) => result != ConnectivityResult.none)) {
          unawaited(synchronize());
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('Connectivity stream failed: $error');
      },
    );
    unawaited(synchronize());
  }

  Future<void> dispose() async {
    _disposed = true;
    _retryTimer?.cancel();
    await _authSubscription?.cancel();
    await _connectivitySubscription?.cancel();
    for (final subscription in _remoteSubscriptions) {
      await subscription.cancel();
    }
    _remoteSubscriptions.clear();
  }

  void _listenForRemoteChanges(User? user) {
    final uid = user?.uid;
    if (_listeningUserId == uid) return;
    _listeningUserId = uid;
    for (final subscription in _remoteSubscriptions) {
      unawaited(subscription.cancel());
    }
    _remoteSubscriptions.clear();
    if (uid == null) return;

    final userReference = _firestore.collection('users').doc(uid);
    void requestSync() {
      if (_auth.currentUser?.uid == uid) unawaited(synchronize());
    }

    _remoteSubscriptions
      ..add(
        userReference.snapshots().listen(
          (_) => requestSync(),
          onError: (Object error, StackTrace stackTrace) {
            debugPrint('Profile Firestore stream failed: $error');
          },
        ),
      )
      ..add(
        userReference
            .collection('collections')
            .snapshots()
            .listen(
              (_) => requestSync(),
              onError: (Object error, StackTrace stackTrace) {
                debugPrint('Collection Firestore stream failed: $error');
              },
            ),
      )
      ..add(
        userReference
            .collection('recipes')
            .snapshots()
            .listen(
              (_) => requestSync(),
              onError: (Object error, StackTrace stackTrace) {
                debugPrint('Recipe Firestore stream failed: $error');
              },
            ),
      );
  }

  Future<void> synchronize() async {
    if (_disposed || _paused) return;
    if (_running) {
      _runAgain = true;
      return;
    }
    _running = true;
    _uploadFailureDuringRun = false;
    try {
      do {
        _runAgain = false;
        final user = _auth.currentUser;
        if (_paused || user == null || !await _hasNetwork()) return;
        await _syncProfile(user);
        await _syncCollections(user.uid);
        await _syncRecipes(user.uid);
      } while (_runAgain && !_disposed);
      if (!_uploadFailureDuringRun) {
        _retryTimer?.cancel();
        _retryTimer = null;
      }
    } on Exception catch (error, stackTrace) {
      debugPrint('Offline-first synchronization failed: $error\n$stackTrace');
      _retryTimer ??= Timer(const Duration(minutes: 1), () {
        _retryTimer = null;
        unawaited(synchronize());
      });
    } finally {
      _running = false;
    }
  }

  Future<bool> _hasNetwork() async {
    try {
      final results = await _connectivity.checkConnectivity();
      return results.any((result) => result != ConnectivityResult.none);
    } on Exception catch (error) {
      debugPrint('Could not check synchronization connectivity: $error');
      return false;
    }
  }

  Future<void> _syncProfile(User user) async {
    final local = await _database.getProfileForUser(user.uid);
    final remoteReference = _firestore.collection('users').doc(user.uid);
    final remoteSnapshot = await remoteReference.get(
      const GetOptions(source: Source.server),
    );
    if (_paused || _auth.currentUser?.uid != user.uid) return;
    final remote = remoteSnapshot.data();
    if (local == null && remote != null) {
      await _database.saveProfile(_profileFromRemote(user.uid, remote));
      return;
    }
    if (local == null) {
      final profile = UserProfile(
        uid: user.uid,
        userId: user.uid,
        fullName: user.displayName ?? '',
        phone: user.phoneNumber ?? '',
        photoUrl: user.photoURL,
        syncStatus: SyncStatus.pendingCreate,
      );
      await _database.saveProfile(profile);
      return;
    }

    final remoteDate = remote == null ? null : _date(remote['updatedAt']);
    if (remote != null &&
        remoteDate != null &&
        _isAfter(remoteDate, local.updatedAt)) {
      await _database.saveProfile(_profileFromRemote(user.uid, remote));
      return;
    }
    if (remote != null &&
        local.syncStatus == SyncStatus.synced &&
        !_isAfter(local.updatedAt, remoteDate!)) {
      return;
    }
    if (local.fullName.trim().isEmpty || local.phone.trim().isEmpty) return;

    var profile = local;
    var photoPending = false;
    if (local.localPhotoPath != null &&
        (local.photoPublicId == null || local.photoPublicId!.isEmpty)) {
      CloudinaryUpload? upload;
      try {
        upload = await _upload(local.localPhotoPath!, user.uid);
        if (_paused || _auth.currentUser?.uid != user.uid) {
          await _database.enqueueCloudinaryDeletion(upload.publicId);
          return;
        }
      } on Exception catch (error) {
        photoPending = true;
        _uploadFailureDuringRun = true;
        _scheduleRetry();
        debugPrint('Profile photo remains queued for upload: $error');
      }
      if (upload != null) {
        if (_paused || _auth.currentUser?.uid != user.uid) return;
        profile = _copyProfile(
          local,
          photoUrl: upload.secureUrl,
          photoPublicId: upload.publicId,
          syncStatus: SyncStatus.pendingUpdate,
          updatedAt: DateTime.now().toUtc(),
        );
        await _database.saveProfile(profile);
      }
    }
    if (_paused || _auth.currentUser?.uid != user.uid) return;
    await remoteReference.set(_profileToRemote(profile));
    if (_paused || _auth.currentUser?.uid != user.uid || photoPending) return;
    await _database.saveProfile(
      _copyProfile(profile, syncStatus: SyncStatus.synced),
    );
  }

  Future<void> _syncCollections(String uid) async {
    final reference = _firestore
        .collection('users')
        .doc(uid)
        .collection('collections');
    final remoteSnapshot = await reference.get(
      const GetOptions(source: Source.server),
    );
    final remoteById = {
      for (final document in remoteSnapshot.docs) document.id: document.data(),
    };
    final local = await _database.getCollectionsForSync(uid);
    final localIds = local.map((item) => item.id).toSet();

    for (final entry in remoteById.entries) {
      if (_paused || _auth.currentUser?.uid != uid) return;
      if (localIds.contains(entry.key)) continue;
      await _database.saveSyncedCollection(
        BreadCollection.fromJson({
          ...entry.value,
          'id': entry.key,
          'userId': uid,
          'syncStatus': SyncStatus.synced.name,
        }),
      );
    }

    for (final collection in local) {
      if (_paused || _auth.currentUser?.uid != uid) return;
      final remote = remoteById[collection.id];
      final remoteDate = remote == null ? null : _date(remote['updatedAt']);
      if (remote != null && _isAfter(remoteDate!, collection.updatedAt)) {
        await _database.saveSyncedCollection(
          BreadCollection.fromJson({
            ...remote,
            'id': collection.id,
            'userId': uid,
            'syncStatus': SyncStatus.synced.name,
          }),
        );
      } else if (collection.syncStatus == SyncStatus.pendingDelete) {
        if (remote != null) {
          await reference.doc(collection.id).delete();
        }
        await _database.removeSyncedCollection(collection.id);
      } else if (remote == null && collection.syncStatus == SyncStatus.synced) {
        await _database.removeSyncedCollection(collection.id);
      } else if (remote == null ||
          _isAfter(collection.updatedAt, remoteDate!) ||
          collection.syncStatus != SyncStatus.synced) {
        if (_paused || _auth.currentUser?.uid != uid) return;
        await reference.doc(collection.id).set(_collectionToRemote(collection));
        if (_paused || _auth.currentUser?.uid != uid) return;
        await _database.saveSyncedCollection(collection);
      } else {
        await _database.saveSyncedCollection(
          BreadCollection.fromJson({
            ...remote,
            'id': collection.id,
            'userId': uid,
            'syncStatus': SyncStatus.synced.name,
          }),
        );
      }
    }
  }

  Future<void> _syncRecipes(String uid) async {
    final reference = _firestore
        .collection('users')
        .doc(uid)
        .collection('recipes');
    final remoteSnapshot = await reference.get(
      const GetOptions(source: Source.server),
    );
    final remoteById = {
      for (final document in remoteSnapshot.docs) document.id: document.data(),
    };
    final local = await _database.getRecipesForSync(uid);
    final localIds = local.map((item) => item.id).toSet();

    for (final entry in remoteById.entries) {
      if (_paused || _auth.currentUser?.uid != uid) return;
      if (localIds.contains(entry.key)) continue;
      await _database.saveSyncedRecipe(
        Recipe.fromJson({
          ...entry.value,
          'id': entry.key,
          'userId': uid,
          'syncStatus': SyncStatus.synced.name,
          'localPhotoPath': null,
          'localPhotoThumbnailPath': null,
        }),
      );
    }

    for (final recipe in local) {
      if (_paused || _auth.currentUser?.uid != uid) return;
      final remote = remoteById[recipe.id];
      final remoteDate = remote == null ? null : _date(remote['updatedAt']);
      if (remote != null && _isAfter(remoteDate!, recipe.updatedAt)) {
        await _database.saveSyncedRecipe(
          Recipe.fromJson({
            ...remote,
            'id': recipe.id,
            'userId': uid,
            'syncStatus': SyncStatus.synced.name,
            'localPhotoPath': recipe.photoPublicId == remote['photoPublicId']
                ? recipe.localPhotoPath
                : null,
            'localPhotoThumbnailPath':
                recipe.photoPublicId == remote['photoPublicId']
                ? recipe.localPhotoThumbnailPath
                : null,
          }),
        );
      } else if (recipe.syncStatus == SyncStatus.pendingDelete) {
        if (remote != null) await reference.doc(recipe.id).delete();
        await _database.removeSyncedRecipe(recipe.id);
      } else if (remote == null && recipe.syncStatus == SyncStatus.synced) {
        await _database.removeSyncedRecipe(recipe.id);
      } else if (remote == null ||
          _isAfter(recipe.updatedAt, remoteDate!) ||
          recipe.syncStatus != SyncStatus.synced) {
        var current = recipe;
        var photoPending = false;
        var photoUploaded = false;
        if (recipe.localPhotoPath != null &&
            (recipe.photoPublicId == null || recipe.photoPublicId!.isEmpty)) {
          try {
            final upload = await _upload(recipe.localPhotoPath!, uid);
            if (_paused || _auth.currentUser?.uid != uid) {
              await _database.enqueueCloudinaryDeletion(upload.publicId);
              return;
            }
            current = _copyRecipe(
              recipe,
              photoUrl: upload.secureUrl,
              photoPublicId: upload.publicId,
              syncStatus: SyncStatus.pendingUpdate,
              updatedAt: DateTime.now().toUtc(),
            );
            photoUploaded = true;
          } on Exception catch (error) {
            photoPending = true;
            _uploadFailureDuringRun = true;
            _scheduleRetry();
            debugPrint(
              'Recipe photo remains queued for upload (${recipe.id}): $error',
            );
          }
        }
        if (_paused || _auth.currentUser?.uid != uid) return;
        if (photoUploaded) await _database.saveRecipe(current);
        if (_paused || _auth.currentUser?.uid != uid) return;
        await reference.doc(current.id).set(_recipeToRemote(current));
        if (_paused || _auth.currentUser?.uid != uid) return;
        if (!photoPending) await _database.saveSyncedRecipe(current);
      } else {
        await _database.saveSyncedRecipe(
          Recipe.fromJson({
            ...remote,
            'id': recipe.id,
            'userId': uid,
            'syncStatus': SyncStatus.synced.name,
            'localPhotoPath': recipe.photoPublicId == remote['photoPublicId']
                ? recipe.localPhotoPath
                : null,
            'localPhotoThumbnailPath':
                recipe.photoPublicId == remote['photoPublicId']
                ? recipe.localPhotoThumbnailPath
                : null,
          }),
        );
      }
    }
  }

  Future<CloudinaryUpload> _upload(String path, String userId) async {
    if (!_uploader.isConfigured) {
      throw Exception(
        'Configura CLOUDINARY_CLOUD_NAME y CLOUDINARY_UPLOAD_PRESET '
        'para sincronizar fotografías.',
      );
    }
    if (!await File(path).exists()) {
      throw FileSystemException(
        'No existe la foto pendiente de sincronizar',
        path,
      );
    }
    return _uploader.upload(path, userId: userId);
  }

  void _scheduleRetry() {
    _retryTimer ??= Timer(const Duration(minutes: 1), () {
      _retryTimer = null;
      unawaited(synchronize());
    });
  }

  Map<String, Object?> _profileToRemote(UserProfile profile) => {
    'uid': profile.uid,
    'fullName': profile.fullName,
    'phone': profile.phone,
    'bakeryName': profile.bakeryName,
    'photoUrl': profile.photoUrl,
    'photoPublicId': profile.photoPublicId,
    'createdAt': profile.createdAt.toIso8601String(),
    'updatedAt': profile.updatedAt.toIso8601String(),
  };

  UserProfile _profileFromRemote(String uid, Map<String, dynamic> remote) =>
      UserProfile(
        uid: uid,
        userId: uid,
        fullName: remote['fullName'] as String? ?? '',
        phone: remote['phone'] as String? ?? '',
        bakeryName: remote['bakeryName'] as String?,
        photoUrl: remote['photoUrl'] as String?,
        photoPublicId: remote['photoPublicId'] as String?,
        syncStatus: SyncStatus.synced,
        createdAt: _date(remote['createdAt']),
        updatedAt: _date(remote['updatedAt']),
      );

  Map<String, Object?> _collectionToRemote(BreadCollection collection) => {
    ...collection.toJson(),
    'syncStatus': SyncStatus.synced.name,
  };

  Map<String, Object?> _recipeToRemote(Recipe recipe) {
    final json = recipe.toJson()
      ..remove('localPhotoPath')
      ..remove('localPhotoThumbnailPath')
      ..['syncStatus'] = SyncStatus.synced.name;
    return json;
  }

  UserProfile _copyProfile(
    UserProfile profile, {
    String? photoUrl,
    String? photoPublicId,
    SyncStatus? syncStatus,
    DateTime? updatedAt,
  }) => UserProfile(
    id: profile.id,
    uid: profile.uid,
    userId: profile.userId,
    fullName: profile.fullName,
    phone: profile.phone,
    bakeryName: profile.bakeryName,
    photoUrl: photoUrl ?? profile.photoUrl,
    photoPublicId: photoPublicId ?? profile.photoPublicId,
    localPhotoPath: profile.localPhotoPath,
    localPhotoThumbnailPath: profile.localPhotoThumbnailPath,
    syncStatus: syncStatus ?? profile.syncStatus,
    createdAt: profile.createdAt,
    updatedAt: updatedAt ?? profile.updatedAt,
  );

  Recipe _copyRecipe(
    Recipe recipe, {
    String? photoUrl,
    String? photoPublicId,
    SyncStatus? syncStatus,
    DateTime? updatedAt,
  }) => Recipe(
    id: recipe.id,
    userId: recipe.userId,
    collectionId: recipe.collectionId,
    title: recipe.title,
    notes: recipe.notes,
    mode: recipe.mode,
    ingredientsList: recipe.ingredientsList,
    prefermentData: recipe.prefermentData,
    yieldConfig: recipe.yieldConfig,
    portioningConfig: recipe.portioningConfig,
    summaryRows: recipe.summaryRows,
    summaryMode: recipe.summaryMode,
    scaleFactor: recipe.scaleFactor,
    hydrationPercent: recipe.hydrationPercent,
    hydrationDiagnostic: recipe.hydrationDiagnostic,
    bakedMassGrams: recipe.bakedMassGrams,
    totalMassGrams: recipe.totalMassGrams,
    latitude: recipe.latitude,
    longitude: recipe.longitude,
    locationName: recipe.locationName,
    photoUrl: photoUrl ?? recipe.photoUrl,
    photoPublicId: photoPublicId ?? recipe.photoPublicId,
    localPhotoPath: recipe.localPhotoPath,
    localPhotoThumbnailPath: recipe.localPhotoThumbnailPath,
    syncStatus: syncStatus ?? recipe.syncStatus,
    createdAt: recipe.createdAt,
    updatedAt: updatedAt ?? recipe.updatedAt,
  );

  DateTime _date(Object? value) {
    if (value is Timestamp) return value.toDate().toUtc();
    if (value is DateTime) return value.toUtc();
    if (value is String) return DateTime.parse(value).toUtc();
    throw FormatException('Fecha de sincronización inválida: $value');
  }

  bool _isAfter(DateTime first, DateTime second) =>
      first.millisecondsSinceEpoch > second.millisecondsSinceEpoch;
}
