import 'dart:async';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

import '../../../core/database/app_database.dart';

class CloudinaryDeletionProcessor {
  CloudinaryDeletionProcessor({
    required this._database,
    Connectivity? connectivity,
    FirebaseFunctions? functions,
  }) : _connectivity = connectivity ?? Connectivity(),
       _functions = functions ?? FirebaseFunctions.instance;

  final AppDatabase _database;
  final Connectivity _connectivity;
  final FirebaseFunctions _functions;
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  Timer? _retryTimer;
  bool _isDraining = false;
  bool _drainAgain = false;
  bool _disposed = false;

  Future<void> start() async {
    _subscription ??= _connectivity.onConnectivityChanged.listen(
      (results) {
        if (results.any((result) => result != ConnectivityResult.none)) {
          unawaited(_drain());
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('Cloudinary deletion connectivity stream failed: $error');
      },
    );
    _retryTimer ??= Timer.periodic(
      const Duration(minutes: 1),
      (_) => unawaited(_retryIfConnected()),
    );

    await _retryIfConnected();
  }

  Future<void> dispose() async {
    _disposed = true;
    _retryTimer?.cancel();
    await _subscription?.cancel();
  }

  Future<void> _retryIfConnected() async {
    if (_disposed) return;
    try {
      final results = await _connectivity.checkConnectivity();
      if (results.any((result) => result != ConnectivityResult.none)) {
        await _drain();
      }
    } on Exception catch (error) {
      debugPrint('Could not check connectivity for Cloudinary queue: $error');
    }
  }

  Future<void> _drain() async {
    if (_disposed) return;
    if (_isDraining) {
      _drainAgain = true;
      return;
    }

    _isDraining = true;
    try {
      do {
        _drainAgain = false;
        final pending = await _loadPendingDeletions();
        if (pending == null) return;
        for (final deletion in pending) {
          if (_disposed) return;
          try {
            await _functions
                .httpsCallable('deleteCloudinaryImages')
                .call<Object?>({
                  'publicIds': [deletion.publicId],
                });
            await _database.completeCloudinaryDeletion(deletion.id);
          } on Exception catch (error) {
            await _database.recordCloudinaryDeletionFailure(
              deletion.id,
              error.toString(),
            );
            debugPrint(
              'Cloudinary image deletion remains queued '
              '(${deletion.publicId}): $error',
            );
            return;
          }
        }
      } while (_drainAgain && !_disposed);
    } finally {
      _isDraining = false;
    }
  }

  Future<List<PendingCloudinaryDeletion>?> _loadPendingDeletions() async {
    try {
      return await _database.getPendingCloudinaryDeletions();
    } on Exception catch (error) {
      debugPrint('Could not read the Cloudinary deletion queue: $error');
      return null;
    }
  }
}
