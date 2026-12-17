import 'package:calculadora_pan/core/data/export_dto.dart';
import 'package:calculadora_pan/core/database/sync_status.dart';
import 'package:calculadora_pan/features/account/domain/user_profile.dart';
import 'package:calculadora_pan/features/calculator/domain/calculation_cache_item.dart';
import 'package:calculadora_pan/features/calculator/domain/calculator_engine.dart';
import 'package:calculadora_pan/features/library/domain/bread_collection.dart';
import 'package:calculadora_pan/features/library/domain/recipe.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('export DTO round-trips schema version and domain models', () {
    final profile = UserProfile(
      uid: 'guest',
      fullName: 'Ana Panadera',
      phone: '5550100',
      syncStatus: SyncStatus.pendingUpdate,
    );
    final collection = BreadCollection(name: 'Masa madre');
    final recipe = Recipe(
      collectionId: collection.id,
      title: 'Pan básico',
      mode: RecipeMode.fromScratch,
      ingredientsList: const [
        RecipeIngredient(name: 'Harina', grams: 500),
        RecipeIngredient(name: 'Agua', grams: 350),
      ],
      yieldConfig: const YieldConfig(
        type: YieldType.byWeight,
        targetValue: 850,
        unit: 'g',
      ),
      summaryRows: const [
        RecipeSummaryRow(
          ingredientName: 'Harina',
          bakerPercent: 100,
          baseGrams: 500,
        ),
      ],
      summaryMode: RecipeSummaryMode.creation,
      scaleFactor: 2,
      hydrationPercent: 70,
      hydrationDiagnostic: HydrationDiagnostic.openCrumb,
      bakedMassGrams: 731,
      totalMassGrams: 850,
    );
    final calculation = CalculationCacheItem(
      mode: 'fromScratch',
      inputSnapshotJson: '{"flour":500}',
      resultSnapshotJson: '{"totalMassGrams":500}',
    );

    final exported = AppExportDto(
      profile: profile,
      collections: [collection],
      recipes: [recipe],
      calculations: [calculation],
    );
    final decoded = AppExportDto.decode(exported.encode());

    expect(decoded.schemaVersion, 1);
    expect(decoded.profile?.uid, 'guest');
    expect(decoded.profile?.syncStatus, SyncStatus.pendingUpdate);
    expect(decoded.collections.single.id, collection.id);
    expect(decoded.recipes.single.ingredientsList.last.grams, 350);
    expect(decoded.recipes.single.summaryRows?.single.baseGrams, 500);
    expect(decoded.recipes.single.summaryMode, RecipeSummaryMode.creation);
    expect(decoded.recipes.single.scaleFactor, 2);
    expect(decoded.recipes.single.hydrationPercent, 70);
    expect(
      decoded.recipes.single.hydrationDiagnostic,
      HydrationDiagnostic.openCrumb,
    );
    expect(decoded.recipes.single.bakedMassGrams, 731);
    expect(
      decoded.calculations.single.resultSnapshotJson,
      calculation.resultSnapshotJson,
    );
  });

  test('rejects unsupported export schema versions', () {
    expect(
      () => AppExportDto.fromJson({'schema_version': 2}),
      throwsA(isA<FormatException>()),
    );
  });
}
