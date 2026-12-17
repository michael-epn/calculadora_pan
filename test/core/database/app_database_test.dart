import 'package:calculadora_pan/core/database/app_database.dart';
import 'package:calculadora_pan/core/database/sync_status.dart';
import 'package:calculadora_pan/features/calculator/domain/calculation_cache_item.dart';
import 'package:calculadora_pan/features/calculator/domain/calculator_engine.dart';
import 'package:calculadora_pan/features/account/domain/user_profile.dart';
import 'package:calculadora_pan/features/library/domain/bread_collection.dart';
import 'package:calculadora_pan/features/library/domain/recipe.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  test('keeps only the latest 15 calculations', () async {
    for (var index = 0; index < 17; index++) {
      await database.saveCalculation(
        CalculationCacheItem(
          id: 'calculation-$index',
          timestamp: DateTime.utc(2026, 1, 1).add(Duration(minutes: index)),
          mode: 'fromScratch',
          inputSnapshotJson: '{"flour":$index}',
          resultSnapshotJson: '{"totalMassGrams":$index}',
        ),
      );
    }

    final history = await database.watchRecentCalculations().first;
    expect(history, hasLength(15));
    expect(history.first.id, 'calculation-16');
    expect(history.last.id, 'calculation-2');
  });

  test('clears all local tables and pending Cloudinary deletions', () async {
    final collection = BreadCollection(name: 'Local');
    await database.ensureAllRecipesCollection();
    await database.saveProfile(
      UserProfile(
        uid: 'firebase-user',
        userId: 'firebase-user',
        fullName: 'Panadero',
        phone: '5550100',
      ),
    );
    await database.saveCollection(collection);
    await database.saveRecipe(
      Recipe(
        collectionId: collection.id,
        title: 'Pan local',
        mode: RecipeMode.fromScratch,
        ingredientsList: const [RecipeIngredient(name: 'Harina', grams: 300)],
        yieldConfig: const YieldConfig(
          type: YieldType.byUnit,
          targetValue: 1,
          unit: 'pieza',
        ),
        totalMassGrams: 300,
      ),
    );
    await database.saveCalculation(
      CalculationCacheItem(
        id: 'local-calculation',
        timestamp: DateTime.utc(2026, 1, 1),
        mode: 'fromScratch',
        inputSnapshotJson: '{}',
        resultSnapshotJson: '{}',
      ),
    );
    await database.enqueueCloudinaryDeletion('panaderia_app/uid/old');

    await database.clearAllLocalData();

    expect(await database.watchProfile().first, isNull);
    expect(await database.watchCollections().first, isEmpty);
    expect(
      await database.watchRecipes(AppDatabase.allRecipesCollectionId).first,
      isEmpty,
    );
    expect(await database.watchRecentCalculations().first, isEmpty);
    expect(await database.getPendingCloudinaryDeletions(), isEmpty);
  });

  test(
    'saves a recipe and removes its calculation from recent history',
    () async {
      final collection = BreadCollection(name: 'Recetas');
      final calculation = CalculationCacheItem(
        id: 'calculation-to-save',
        timestamp: DateTime.utc(2026, 1, 1),
        mode: 'fromScratch',
        inputSnapshotJson: '{}',
        resultSnapshotJson: '{"totalMassGrams":400}',
      );
      await database.saveCollection(collection);
      await database.saveCalculation(calculation);

      await database.saveRecipeAndDeleteCalculation(
        Recipe(
          collectionId: collection.id,
          title: 'Pan guardado',
          mode: RecipeMode.fromScratch,
          ingredientsList: const [RecipeIngredient(name: 'Harina', grams: 400)],
          yieldConfig: const YieldConfig(
            type: YieldType.byUnit,
            targetValue: 1,
            unit: 'g',
          ),
          portioningConfig: const YieldConfig(
            type: YieldType.byWeight,
            targetValue: 250,
            unit: 'g',
          ),
          summaryRows: const [
            RecipeSummaryRow(
              ingredientName: 'Harina',
              bakerPercent: 100,
              baseGrams: 400,
            ),
          ],
          summaryMode: RecipeSummaryMode.creation,
          scaleFactor: 2,
          hydrationPercent: 68,
          hydrationDiagnostic: HydrationDiagnostic.dailyBread,
          bakedMassGrams: 344,
          totalMassGrams: 400,
          localPhotoThumbnailPath: 'thumbnail.jpg',
        ),
        calculation.id,
      );

      expect(await database.getCalculationById(calculation.id), isNull);
      final savedRecipe =
          (await database.watchRecipes(collection.id).first).single;
      expect(savedRecipe.title, 'Pan guardado');
      expect(savedRecipe.localPhotoThumbnailPath, 'thumbnail.jpg');
      expect(savedRecipe.portioningConfig?.targetValue, 250);
      expect(savedRecipe.summaryRows?.single.baseGrams, 400);
      expect(savedRecipe.summaryMode, RecipeSummaryMode.creation);
      expect(savedRecipe.scaleFactor, 2);
      expect(savedRecipe.hydrationPercent, 68);
      expect(savedRecipe.hydrationDiagnostic, HydrationDiagnostic.dailyBread);
      expect(savedRecipe.bakedMassGrams, 344);
    },
  );

  test(
    'moves collection recipes to all recipes by setting collectionId null',
    () async {
      final collection = BreadCollection(name: 'Recetas guardadas');
      await database.saveCollection(collection);
      await database.saveRecipe(
        Recipe(
          collectionId: collection.id,
          title: 'Pan conservado',
          mode: RecipeMode.fromScratch,
          ingredientsList: const [RecipeIngredient(name: 'Harina', grams: 300)],
          yieldConfig: const YieldConfig(
            type: YieldType.byUnit,
            targetValue: 1,
            unit: 'pieza',
          ),
          totalMassGrams: 300,
        ),
      );

      await database.deleteCollection(collection.id, deleteRecipes: false);

      final allRecipes = await database
          .watchRecipes(AppDatabase.allRecipesCollectionId)
          .first;
      expect(allRecipes, hasLength(1));
      expect(allRecipes.single.collectionId, isNull);
      expect(allRecipes.single.title, 'Pan conservado');
      expect(await database.watchCollections().first, isEmpty);
    },
  );

  test(
    'queues Cloudinary deletion when a collection is deleted with recipes',
    () async {
      final collection = BreadCollection(name: 'Temporal');
      await database.saveCollection(collection);
      await database.saveRecipe(
        Recipe(
          collectionId: collection.id,
          title: 'Pan con foto',
          mode: RecipeMode.fromScratch,
          ingredientsList: const [RecipeIngredient(name: 'Harina', grams: 300)],
          yieldConfig: const YieldConfig(
            type: YieldType.byUnit,
            targetValue: 1,
            unit: 'pieza',
          ),
          totalMassGrams: 300,
          photoPublicId: 'recipes/pan-con-foto',
        ),
      );

      await database.deleteCollection(collection.id, deleteRecipes: true);

      expect(await database.watchRecipes(collection.id).first, isEmpty);
      final pending = await database.getPendingCloudinaryDeletions();
      expect(pending, hasLength(1));
      expect(pending.single.publicId, 'recipes/pan-con-foto');
    },
  );

  test(
    'queues the previous Cloudinary image when a recipe photo is removed',
    () async {
      final recipe = Recipe(
        collectionId: null,
        title: 'Pan con imagen',
        mode: RecipeMode.fromScratch,
        ingredientsList: const [RecipeIngredient(name: 'Harina', grams: 300)],
        yieldConfig: const YieldConfig(
          type: YieldType.byUnit,
          targetValue: 1,
          unit: 'pieza',
        ),
        totalMassGrams: 300,
        photoPublicId: 'recipes/old-image',
      );
      await database.saveRecipe(recipe);

      await database.saveRecipe(
        Recipe(
          id: recipe.id,
          collectionId: recipe.collectionId,
          title: recipe.title,
          mode: recipe.mode,
          ingredientsList: recipe.ingredientsList,
          yieldConfig: recipe.yieldConfig,
          totalMassGrams: recipe.totalMassGrams,
          syncStatus: SyncStatus.pendingUpdate,
          createdAt: recipe.createdAt,
          updatedAt: DateTime.utc(2026, 1, 2),
        ),
      );

      final pending = await database.getPendingCloudinaryDeletions();
      expect(pending, hasLength(1));
      expect(pending.single.publicId, 'recipes/old-image');
    },
  );

  test(
    'migrates v2 recipes to nullable collections and portioning config',
    () async {
      await database.close();
      database = AppDatabase(
        NativeDatabase.memory(
          setup: (rawDatabase) {
            rawDatabase.execute('''
            CREATE TABLE recipes (
              id TEXT NOT NULL PRIMARY KEY,
              user_id TEXT,
              collection_id TEXT NOT NULL,
              title TEXT NOT NULL,
              notes TEXT,
              mode TEXT NOT NULL,
              ingredients_list TEXT NOT NULL,
              preferment_data TEXT,
              yield_config TEXT NOT NULL,
              total_mass_grams REAL NOT NULL,
              latitude REAL,
              longitude REAL,
              location_name TEXT,
              photo_url TEXT,
              photo_public_id TEXT,
              local_photo_path TEXT,
              local_photo_thumbnail_path TEXT,
              sync_status TEXT NOT NULL,
              created_at INTEGER NOT NULL,
              updated_at INTEGER NOT NULL
            )
          ''');
            rawDatabase.execute('PRAGMA user_version = 2');
            rawDatabase.execute(
              '''
            INSERT INTO recipes (
                id, collection_id, title, mode, ingredients_list, yield_config,
                total_mass_grams, sync_status, created_at, updated_at
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            ''',
              [
                'legacy-recipe',
                'legacy-collection',
                'Pan legado',
                'fromScratch',
                '[{"name":"Harina","grams":300}]',
                '{"type":"byUnit","targetValue":1,"unit":"pieza"}',
                300,
                'synced',
                DateTime.utc(2025).millisecondsSinceEpoch,
                DateTime.utc(2025).millisecondsSinceEpoch,
              ],
            );
          },
        ),
      );

      final migrated = await database.watchRecipe('legacy-recipe').first;
      expect(migrated?.collectionId, 'legacy-collection');
      expect(migrated?.portioningConfig, isNull);
    },
  );

  test('exports and imports offline collections and recipes', () async {
    final collection = BreadCollection(name: 'Recetas', userId: null);
    await database.saveCollection(collection);
    await database.saveRecipe(
      Recipe(
        collectionId: collection.id,
        title: 'Pan de prueba',
        mode: RecipeMode.existingRecipe,
        ingredientsList: const [RecipeIngredient(name: 'Harina', grams: 400)],
        yieldConfig: const YieldConfig(
          type: YieldType.byUnit,
          targetValue: 1,
          unit: 'pieza',
        ),
        totalMassGrams: 400,
        syncStatus: SyncStatus.pendingCreate,
      ),
    );
    final archive = await database.exportData();

    await database.importData(archive);

    final restoredCollections = await database.watchCollections().first;
    expect(restoredCollections.single.name, 'Recetas');
    expect(restoredCollections.single.recipeCount, 1);
    final restoredRecipes = await database.watchRecipes(collection.id).first;
    expect(restoredRecipes.single.mode, RecipeMode.existingRecipe);
    expect(restoredRecipes.single.ingredientsList.single.grams, 400);
  });

  test('links guest collections and recipes to the signed-in user', () async {
    final collection = BreadCollection(name: 'Invitado', userId: null);
    final recipe = Recipe(
      collectionId: collection.id,
      title: 'Pan de invitado',
      mode: RecipeMode.fromScratch,
      ingredientsList: const [RecipeIngredient(name: 'Harina', grams: 300)],
      yieldConfig: const YieldConfig(
        type: YieldType.byUnit,
        targetValue: 1,
        unit: 'pieza',
      ),
      totalMassGrams: 300,
    );
    await database.saveCollection(collection);
    await database.saveRecipe(recipe);

    expect(await database.hasGuestLibraryData(), isTrue);
    await database.linkGuestDataToUser('firebase-user');

    final linkedCollection = (await database.getCollectionsForSync(
      'firebase-user',
    )).single;
    final linkedRecipe = (await database.getRecipesForSync('firebase-user'))
        .single;
    expect(linkedCollection.name, 'Invitado');
    expect(linkedCollection.syncStatus, SyncStatus.pendingCreate);
    expect(linkedRecipe.userId, 'firebase-user');
    expect(linkedRecipe.syncStatus, SyncStatus.pendingCreate);
    expect(await database.hasGuestLibraryData(), isFalse);
  });

  test('guest linking and sign-out preserve pending deletions', () async {
    final collection = BreadCollection(name: 'Temporal');
    final recipe = Recipe(
      collectionId: collection.id,
      title: 'Eliminado sin conexión',
      mode: RecipeMode.fromScratch,
      ingredientsList: const [RecipeIngredient(name: 'Harina', grams: 300)],
      yieldConfig: const YieldConfig(
        type: YieldType.byUnit,
        targetValue: 1,
        unit: 'pieza',
      ),
      totalMassGrams: 300,
    );
    await database.saveCollection(collection);
    await database.saveRecipe(recipe);
    await database.deleteRecipe(recipe.id);

    await database.linkGuestDataToUser('firebase-user');
    final linked = (await database.getRecipesForSync('firebase-user')).single;
    expect(linked.syncStatus, SyncStatus.pendingDelete);

    await database.detachAccountDataAsGuest();
    final guest = (await database.getRecipesForSync('firebase-user'));
    expect(guest, isEmpty);
    final guestRows = await (database.select(
      database.recipes,
    )..where((row) => row.userId.isNull())).get();
    expect(guestRows.single.syncStatus, SyncStatus.pendingDelete.name);
    expect(await database.hasGuestLibraryData(), isTrue);
    expect(await database.getPendingCloudinaryDeletions(), isEmpty);
  });

  test('replacing a profile photo queues its previous Cloudinary id', () async {
    final profile = UserProfile(
      uid: 'firebase-user',
      userId: 'firebase-user',
      fullName: 'Panadero',
      phone: '+123456789',
      photoPublicId: 'profiles/old-photo',
    );
    await database.saveProfile(profile);
    await database.saveProfile(
      UserProfile(
        id: profile.id,
        uid: profile.uid,
        userId: profile.userId,
        fullName: profile.fullName,
        phone: profile.phone,
        photoUrl: 'https://example.test/new-photo.jpg',
        photoPublicId: 'profiles/new-photo',
        syncStatus: SyncStatus.pendingUpdate,
        createdAt: profile.createdAt,
        updatedAt: DateTime.utc(2026, 2),
      ),
    );

    final queued = await database.getPendingCloudinaryDeletions();
    expect(queued.map((item) => item.publicId), ['profiles/old-photo']);
  });
}
