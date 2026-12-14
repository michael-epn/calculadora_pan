import 'package:calculadora_pan/core/database/app_database.dart';
import 'package:calculadora_pan/core/database/sync_status.dart';
import 'package:calculadora_pan/features/calculator/domain/calculation_cache_item.dart';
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
}
