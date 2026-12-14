import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'database/app_database.dart';
import '../features/account/domain/user_profile.dart';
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
  return ref.watch(appDatabaseProvider).watchProfile();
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
