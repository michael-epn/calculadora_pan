import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'config/app_config.dart';
import 'database/app_database.dart';
import '../features/account/domain/user_profile.dart';
import '../features/account/data/cloudinary_uploader.dart';
import '../features/account/data/firebase_auth_service.dart';
import '../features/account/data/google_drive_backup_service.dart';
import '../features/account/data/offline_sync_coordinator.dart';
import '../features/account/data/portable_backup_service.dart';
import '../features/calculator/domain/calculation_cache_item.dart';
import '../features/library/domain/bread_collection.dart';
import '../features/library/domain/recipe.dart';
import '../features/library/data/cloudinary_deletion_processor.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw StateError('SharedPreferences has not been initialized'),
);

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  throw StateError('AppDatabase has not been initialized');
});

final firebaseAuthProvider = Provider<FirebaseAuth>(
  (ref) => FirebaseAuth.instance,
);

final authStateProvider = StreamProvider<User?>(
  (ref) => ref.watch(firebaseAuthProvider).authStateChanges(),
);

final firebaseAuthServiceProvider = Provider<FirebaseAuthService>(
  (ref) => FirebaseAuthService(
    auth: ref.watch(firebaseAuthProvider),
    googleWebClientId: appConfig.googleWebClientId,
  ),
);

final portableBackupServiceProvider = Provider<PortableBackupService>(
  (ref) => PortableBackupService(database: ref.watch(appDatabaseProvider)),
);

final googleDriveBackupServiceProvider = Provider<GoogleDriveBackupService>(
  (ref) => GoogleDriveBackupService(
    authService: ref.watch(firebaseAuthServiceProvider),
  ),
);

final cloudinaryUploaderProvider = Provider<CloudinaryUploader>((ref) {
  final uploader = CloudinaryUploader(
    cloudName: appConfig.cloudinaryCloudName,
    uploadPreset: appConfig.cloudinaryUploadPreset,
  );
  ref.onDispose(uploader.dispose);
  return uploader;
});

final offlineSyncCoordinatorProvider = Provider<OfflineSyncCoordinator>((ref) {
  final coordinator = OfflineSyncCoordinator(
    database: ref.watch(appDatabaseProvider),
    uploader: ref.watch(cloudinaryUploaderProvider),
    auth: ref.watch(firebaseAuthProvider),
  );
  coordinator.start();
  ref.onDispose(() => unawaited(coordinator.dispose()));
  return coordinator;
});

final requestSynchronizationProvider = Provider<void Function()>(
  (ref) =>
      () => unawaited(ref.read(offlineSyncCoordinatorProvider).synchronize()),
);

final cloudinaryDeletionProcessorProvider =
    Provider<CloudinaryDeletionProcessor>((ref) {
      final processor = CloudinaryDeletionProcessor(
        database: ref.watch(appDatabaseProvider),
      );
      unawaited(processor.start());
      ref.onDispose(() => unawaited(processor.dispose()));
      return processor;
    });

final userProfileProvider = StreamProvider<UserProfile?>((ref) {
  final userId = ref.watch(authStateProvider).asData?.value?.uid;
  return ref.watch(appDatabaseProvider).watchProfileForUser(userId);
});

final collectionsProvider = StreamProvider<List<BreadCollection>>((ref) {
  return ref.watch(appDatabaseProvider).watchCollections();
});

final recentCalculationsProvider = StreamProvider<List<CalculationCacheItem>>((
  ref,
) {
  return ref.watch(appDatabaseProvider).watchRecentCalculations();
});

final recipesProvider = StreamProvider.family<List<Recipe>, String>((
  ref,
  collectionId,
) {
  return ref.watch(appDatabaseProvider).watchRecipes(collectionId);
});

final libraryRecipesProvider =
    StreamProvider.family<List<Recipe>, (String, String)>((ref, filter) {
      return ref
          .watch(appDatabaseProvider)
          .watchRecipes(filter.$1, search: filter.$2);
    });

final recipeProvider = StreamProvider.family<Recipe?, String>((ref, id) {
  return ref.watch(appDatabaseProvider).watchRecipe(id);
});
