import 'package:calculadora_pan/features/calculator/domain/calculator_engine.dart';
import 'package:flutter_test/flutter_test.dart';

const engine = CalculatorEngine();

BreadCreationInput creationInput({
  double flour = 1000,
  FlourBlendRatio? flourBlendRatio,
  double salt = 1.5,
  double sugar = 8,
  double butter = 10,
  double margarine = 0,
  double shortening = 0,
  bool eggsEnabled = false,
  double? eggs,
  bool milkEnabled = false,
  double? milk,
  double yeast = 3,
  PreFermentInput? preFerment,
}) {
  return BreadCreationInput(
    mainFlourGrams: flour,
    flourBlendRatio: flourBlendRatio,
    saltPercent: salt,
    sugarPercent: sugar,
    butterPercent: butter,
    margarinePercent: margarine,
    shorteningPercent: shortening,
    eggsEnabled: eggsEnabled,
    eggsPercent: eggs,
    milkEnabled: milkEnabled,
    milkPercent: milk,
    doughYeastPercent: yeast,
    preFerment: preFerment,
  );
}

ExistingRecipeIngredientInput ingredient(
  String name,
  double amount,
  MeasurementUnit unit, {
  VolumeIngredientCategory category = VolumeIngredientCategory.other,
  double? density,
  double? unitWeightGrams,
  bool? base,
}) {
  return ExistingRecipeIngredientInput(
    name: name,
    amount: amount,
    unit: unit,
    category: category,
    customDensityGramsPerMilliliter: density,
    unitWeightGrams: unitWeightGrams,
    baseFlourOverride: base,
  );
}

void main() {
  group('bread creation', () {
    test('calculates baker percentages and gram weights from main flour', () {
      final result = engine.calculateBreadCreation(creationInput());

      expect(result.mainFlourGrams, 1000);
      expect(result.secondaryFlourGrams, 0);
      expect(result.saltGrams, 15);
      expect(result.sugarGrams, 80);
      expect(result.sugarWaterAdjustmentPercent, 0);
      expect(result.fatPercent, 10);
      expect(result.fatGrams[FatType.butter], 100);
      expect(result.fatWaterAdjustmentPercent, closeTo(10 / 3, 1e-10));
      expect(result.doughYeastGrams, 30);
      expect(result.mainWaterPercent, closeTo(70 - 10 / 3, 1e-10));
      expect(result.mainWaterGrams, closeTo(666.6666667, 1e-6));
      expect(result.totalDoughGrams, closeTo(1891.6666667, 1e-6));
    });

    test('splits total flour by the selected blend ratio', () {
      final ratio70 = engine.calculateBreadCreation(
        creationInput(flourBlendRatio: FlourBlendRatio.primary70Secondary30),
      );
      final ratio60 = engine.calculateBreadCreation(
        creationInput(flourBlendRatio: FlourBlendRatio.primary60Secondary40),
      );

      expect(ratio70.mainFlourGrams, 700);
      expect(ratio70.secondaryFlourGrams, 300);
      expect(ratio70.saltGrams, 15);
      expect(ratio70.sugarGrams, 80);
      expect(ratio70.fatGrams[FatType.butter], 100);
      expect(ratio70.doughYeastGrams, 30);
      expect(ratio70.mainWaterGrams, closeTo(666.6666667, 1e-6));

      expect(ratio60.mainFlourGrams, 600);
      expect(ratio60.secondaryFlourGrams, 400);
      expect(ratio60.saltGrams, 15);
      expect(ratio60.sugarGrams, 80);
      expect(ratio60.fatGrams[FatType.butter], 100);
      expect(ratio60.doughYeastGrams, 30);
      expect(ratio60.mainWaterGrams, closeTo(666.6666667, 1e-6));
    });

    test('accepts inclusive salt and sugar limits', () {
      expect(
        engine
            .calculateBreadCreation(creationInput(salt: 1.5, sugar: 8))
            .saltPercent,
        1.5,
      );
      expect(
        engine
            .calculateBreadCreation(creationInput(salt: 2, sugar: 15))
            .sugarPercent,
        15,
      );
    });

    test('rejects invalid flour, salt, and sugar values', () {
      for (final input in [
        creationInput(flour: 0),
        creationInput(flour: double.nan),
        creationInput(salt: 1.49),
        creationInput(salt: 2.01),
        creationInput(sugar: 7.99),
        creationInput(sugar: 15.01),
      ]) {
        expect(
          () => engine.calculateBreadCreation(input),
          throwsA(isA<CalculatorDomainException>()),
        );
      }
    });

    test('sugar only subtracts water above eight percent', () {
      final atEight = engine.calculateBreadCreation(creationInput(sugar: 8));
      final aboveEight = engine.calculateBreadCreation(
        creationInput(sugar: 8.01),
      );
      final atFifteen = engine.calculateBreadCreation(creationInput(sugar: 15));

      expect(atEight.sugarWaterAdjustmentPercent, 0);
      expect(aboveEight.sugarWaterAdjustmentPercent, closeTo(8.01 / 5, 1e-12));
      expect(atFifteen.sugarWaterAdjustmentPercent, 3);
    });

    test('combines fats and enforces the inclusive total fat range', () {
      final minimum = engine.calculateBreadCreation(
        creationInput(butter: 3, margarine: 4, shortening: 3),
      );
      final maximum = engine.calculateBreadCreation(
        creationInput(butter: 10, margarine: 10, shortening: 5),
      );

      expect(minimum.fatPercent, 10);
      expect(minimum.totalFatGrams, 100);
      expect(maximum.fatPercent, 25);
      expect(maximum.totalFatGrams, 250);
      expect(maximum.fatWaterAdjustmentPercent, closeTo(25 / 3, 1e-12));

      for (final input in [
        creationInput(butter: 9, margarine: 0, shortening: 0),
        creationInput(butter: 25.1, margarine: 0, shortening: 0),
        creationInput(butter: 15, margarine: 10.1, shortening: 0),
        creationInput(butter: 10, margarine: 10, shortening: 5.1),
        creationInput(butter: -1, margarine: 12, shortening: 0),
      ]) {
        expect(
          () => engine.calculateBreadCreation(input),
          throwsA(isA<CalculatorDomainException>()),
        );
      }
    });

    test('handles decimal sums at the 10% and 25% fat boundaries', () {
      final atTen = engine.calculateBreadCreation(
        creationInput(butter: 1.1, margarine: 1.2, shortening: 7.7),
      );
      final atTwentyFive = engine.calculateBreadCreation(
        creationInput(butter: 8.3, margarine: 8.3, shortening: 8.4),
      );

      expect(atTen.fatPercent, 10);
      expect(atTwentyFive.fatPercent, 25);
    });

    test('exposes the requested fat attribute matrix', () {
      expect(fatAttributeMatrix[FatType.butter]?.flavor, '+ Sabor');
      expect(fatAttributeMatrix[FatType.butter]?.moisture, '+ Humedad');
      expect(fatAttributeMatrix[FatType.butter]?.emulsion, '- Emulsión');
      expect(fatAttributeMatrix[FatType.margarine]?.flavor, '+/- Sabor');
      expect(fatAttributeMatrix[FatType.margarine]?.moisture, '- Humedad');
      expect(fatAttributeMatrix[FatType.margarine]?.emulsion, '+ Emulsión');
      expect(fatAttributeMatrix[FatType.shortening]?.flavor, '- Sabor');
      expect(fatAttributeMatrix[FatType.shortening]?.moisture, '+ Humedad');
      expect(fatAttributeMatrix[FatType.shortening]?.emulsion, '+/- Emulsión');
    });

    test(
      'disabled eggs and milk contribute neither mass nor water discount',
      () {
        final result = engine.calculateBreadCreation(
          creationInput(eggs: 20, milk: 20),
        );

        expect(result.eggsPercent, 0);
        expect(result.eggsGrams, 0);
        expect(result.milkPercent, 0);
        expect(result.milkGrams, 0);
        expect(result.mainWaterPercent, closeTo(70 - 10 / 3, 1e-10));
      },
    );

    test('enabled eggs and milk validate ranges and discount water fully', () {
      final result = engine.calculateBreadCreation(
        creationInput(eggsEnabled: true, eggs: 10, milkEnabled: true, milk: 20),
      );

      expect(result.eggsGrams, 100);
      expect(result.milkGrams, 200);
      expect(result.mainWaterPercent, closeTo(70 - 10 / 3 - 10 - 20, 1e-10));

      for (final input in [
        creationInput(eggsEnabled: true),
        creationInput(eggsEnabled: true, eggs: 9.99),
        creationInput(eggsEnabled: true, eggs: 20.01),
        creationInput(milkEnabled: true, milk: 9.99),
        creationInput(milkEnabled: true, milk: 20.01),
      ]) {
        expect(
          () => engine.calculateBreadCreation(input),
          throwsA(isA<CalculatorDomainException>()),
        );
      }
    });

    test('validates dough yeast only when no preferment is active', () {
      expect(
        engine.calculateBreadCreation(creationInput(yeast: 3)).doughYeastGrams,
        30,
      );
      expect(
        engine.calculateBreadCreation(creationInput(yeast: 5)).doughYeastGrams,
        50,
      );
      expect(
        () => engine.calculateBreadCreation(creationInput(yeast: 2.99)),
        throwsA(isA<CalculatorDomainException>()),
      );
      final withPreferment = engine.calculateBreadCreation(
        creationInput(
          yeast: double.nan,
          preFerment: const PreFermentInput(
            type: PreFermentType.biga,
            flourGrams: 100,
            hydrationPercent: 50,
            yeastPercent: 1,
          ),
        ),
      );
      expect(withPreferment.doughYeastPercent, 0);
      expect(withPreferment.doughYeastGrams, 0);
    });

    test('calculates sponge preferment mass and water contribution', () {
      final result = engine.calculateBreadCreation(
        creationInput(
          preFerment: const PreFermentInput(
            type: PreFermentType.sponge,
            flourGrams: 200,
            hydrationPercent: 60,
            yeastPercent: 2,
          ),
        ),
      );
      final preferment = result.preFerment!;

      expect(preferment.waterGrams, 120);
      expect(preferment.yeastGrams, 4);
      expect(preferment.totalMassGrams, 324);
      expect(preferment.waterPercentOfMainFlour, 12);
      expect(result.mainWaterPercent, closeTo(70 - 10 / 3 - 12, 1e-10));
      expect(result.totalDoughGrams, closeTo(2065.6666667, 1e-6));
    });

    test('enforces preferment hydration and yeast bounds for each type', () {
      for (final hydration in [60.0, 70.0]) {
        expect(
          engine
              .calculateBreadCreation(
                creationInput(
                  preFerment: PreFermentInput(
                    type: PreFermentType.sponge,
                    flourGrams: 100,
                    hydrationPercent: hydration,
                    yeastPercent: 0.5,
                  ),
                ),
              )
              .preFerment!
              .hydrationPercent,
          hydration,
        );
      }
      for (final fixedType in [
        (PreFermentType.biga, 50.0),
        (PreFermentType.poolish, 100.0),
      ]) {
        final result = engine.calculateBreadCreation(
          creationInput(
            preFerment: PreFermentInput(
              type: fixedType.$1,
              flourGrams: 100,
              hydrationPercent: fixedType.$2,
              yeastPercent: 6,
            ),
          ),
        );
        expect(result.preFerment!.hydrationPercent, fixedType.$2);
      }
      for (final preferment in [
        const PreFermentInput(
          type: PreFermentType.sponge,
          flourGrams: 100,
          hydrationPercent: 59.9,
          yeastPercent: 2,
        ),
        const PreFermentInput(
          type: PreFermentType.sponge,
          flourGrams: 100,
          hydrationPercent: 70.1,
          yeastPercent: 2,
        ),
        const PreFermentInput(
          type: PreFermentType.biga,
          flourGrams: 100,
          hydrationPercent: 51,
          yeastPercent: 2,
        ),
        const PreFermentInput(
          type: PreFermentType.poolish,
          flourGrams: 100,
          hydrationPercent: 99,
          yeastPercent: 2,
        ),
        const PreFermentInput(
          type: PreFermentType.biga,
          flourGrams: 100,
          hydrationPercent: 50,
          yeastPercent: 0.49,
        ),
        const PreFermentInput(
          type: PreFermentType.biga,
          flourGrams: 100,
          hydrationPercent: 50,
          yeastPercent: 6.01,
        ),
      ]) {
        expect(
          () => engine.calculateBreadCreation(
            creationInput(preFerment: preferment),
          ),
          throwsA(isA<CalculatorDomainException>()),
        );
      }
    });

    test('blocks negative principal water with a domain error', () {
      try {
        engine.calculateBreadCreation(
          creationInput(
            flour: 500,
            sugar: 15,
            butter: 25,
            eggsEnabled: true,
            eggs: 20,
            milkEnabled: true,
            milk: 20,
            preFerment: const PreFermentInput(
              type: PreFermentType.poolish,
              flourGrams: 100,
              hydrationPercent: 100,
              yeastPercent: 1,
            ),
          ),
        );
        fail('Expected a blocking negative-water domain error.');
      } on CalculatorDomainException catch (error) {
        expect(error.code, CalculatorErrorCode.negativeMainWater);
        expect(error.isBlocking, isTrue);
        expect(error.message, contains('ya cubren'));
      }
    });
  });

  group('existing recipe conversion and baker percentages', () {
    test('converts unit measurements using a validated average unit weight', () {
      final result = engine.calculateExistingRecipe(
        ingredients: [
          ingredient(
            'Huevo',
            2,
            MeasurementUnit.unit,
            unitWeightGrams: 50,
          ),
          ingredient('Harina', 100, MeasurementUnit.gram),
        ],
        outputUnit: OutputMassUnit.gram,
      );

      expect(result.ingredients.first.weightGrams, 100);
      expect(
        engine.ingredientWeightGrams(
          ingredient(
            'Yema',
            1,
            MeasurementUnit.unit,
            unitWeightGrams: 18,
          ),
        ),
        18,
      );

      for (final weight in [null, 0.0, -1.0, double.nan, double.infinity]) {
        expect(
          () => engine.calculateExistingRecipe(
            ingredients: [
              ingredient(
                'Huevo',
                1,
                MeasurementUnit.unit,
                unitWeightGrams: weight,
              ),
              ingredient('Harina', 100, MeasurementUnit.gram),
            ],
            outputUnit: OutputMassUnit.gram,
          ),
          throwsA(isA<CalculatorDomainException>()),
        );
      }
    });

    test(
      'converts exact SI and US mass units and preserves original units',
      () {
        final result = engine.calculateExistingRecipe(
          ingredients: [
            ingredient('Harina', 1, MeasurementUnit.kilogram),
            ingredient('Levadura', 1000, MeasurementUnit.milligram),
            ingredient('Sal', 1, MeasurementUnit.ounce),
            ingredient('Azúcar', 1, MeasurementUnit.pound),
            ingredient('Mantequilla', 1, MeasurementUnit.gram),
          ],
          outputUnit: OutputMassUnit.gram,
        );

        expect(result.ingredients[0].weightGrams, 1000);
        expect(result.ingredients[1].weightGrams, 1);
        expect(result.ingredients[2].weightGrams, _closeTo(28.349523125));
        expect(result.ingredients[3].weightGrams, 453.59237);
        expect(result.ingredients[4].weightGrams, 1);
        expect(result.ingredients[2].originalAmount, 1);
        expect(result.ingredients[2].originalUnit, MeasurementUnit.ounce);
        expect(result.baseFlourGrams, 1000);
      },
    );

    test('converts volume using category density and US measures', () {
      final result = engine.calculateExistingRecipe(
        ingredients: [
          ingredient(
            'Harina integral',
            1,
            MeasurementUnit.cup,
            category: VolumeIngredientCategory.flour,
          ),
          ingredient(
            'Agua',
            1,
            MeasurementUnit.cup,
            category: VolumeIngredientCategory.liquid,
          ),
          ingredient(
            'Azúcar',
            1,
            MeasurementUnit.cup,
            category: VolumeIngredientCategory.sugar,
          ),
          ingredient(
            'Leche',
            2,
            MeasurementUnit.tablespoon,
            category: VolumeIngredientCategory.liquid,
          ),
          ingredient(
            'Aceite',
            3,
            MeasurementUnit.teaspoon,
            category: VolumeIngredientCategory.other,
            density: 0.9,
          ),
          ingredient(
            'Jarabe',
            1,
            MeasurementUnit.liter,
            category: VolumeIngredientCategory.liquid,
          ),
          ingredient(
            'Agua extra',
            1,
            MeasurementUnit.milliliter,
            category: VolumeIngredientCategory.liquid,
          ),
        ],
        outputUnit: OutputMassUnit.gram,
      );

      expect(result.ingredients[0].weightGrams, closeTo(125, 1e-12));
      expect(result.ingredients[1].weightGrams, 240);
      expect(result.ingredients[2].weightGrams, closeTo(200, 1e-12));
      expect(result.ingredients[3].weightGrams, 30);
      expect(result.ingredients[4].weightGrams, closeTo(13.5, 1e-12));
      expect(result.ingredients[5].weightGrams, 1000);
      expect(result.ingredients[6].weightGrams, 1);
    });

    test('converts fat, salt, and yeast using their category densities', () {
      final result = engine.calculateExistingRecipe(
        ingredients: [
          ingredient(
            'Harina',
            240,
            MeasurementUnit.milliliter,
            category: VolumeIngredientCategory.flour,
          ),
          ingredient(
            'Mantequilla',
            240,
            MeasurementUnit.milliliter,
            category: VolumeIngredientCategory.fat,
          ),
          ingredient(
            'Sal',
            10,
            MeasurementUnit.milliliter,
            category: VolumeIngredientCategory.salt,
          ),
          ingredient(
            'Levadura',
            10,
            MeasurementUnit.milliliter,
            category: VolumeIngredientCategory.yeast,
          ),
        ],
        outputUnit: OutputMassUnit.gram,
      );

      expect(result.ingredients[0].weightGrams, closeTo(125, 1e-12));
      expect(result.ingredients[1].weightGrams, closeTo(227, 1e-12));
      expect(result.ingredients[2].weightGrams, closeTo(12, 1e-12));
      expect(result.ingredients[3].weightGrams, closeTo(6.5, 1e-12));
    });

    test('requires a valid density for an unclassified volume ingredient', () {
      expect(
        () => engine.calculateExistingRecipe(
          ingredients: [
            ingredient('Mezcla', 1, MeasurementUnit.cup),
            ingredient('Harina', 500, MeasurementUnit.gram),
          ],
          outputUnit: OutputMassUnit.gram,
        ),
        throwsA(
          isA<CalculatorDomainException>().having(
            (error) => error.code,
            'code',
            CalculatorErrorCode.missingVolumeDensity,
          ),
        ),
      );
      expect(
        () => engine.calculateExistingRecipe(
          ingredients: [
            ingredient('Mezcla', 1, MeasurementUnit.cup, density: double.nan),
            ingredient('Harina', 500, MeasurementUnit.gram),
          ],
          outputUnit: OutputMassUnit.gram,
        ),
        throwsA(isA<CalculatorDomainException>()),
      );
    });

    test('normalizes accented names and detects all flour keywords', () {
      for (final name in [
        'Harina de trigo',
        'bread FLOUR',
        'Centeno',
        'Harina integral',
        'Espelta',
        'Sémola',
        'Harina 000',
        'Harina 0000',
        'Harina de fuerza',
      ]) {
        final result = engine.calculateExistingRecipe(
          ingredients: [
            ingredient(name, 100, MeasurementUnit.gram),
            ingredient('Agua', 100, MeasurementUnit.gram, base: false),
          ],
          outputUnit: OutputMassUnit.gram,
        );
        expect(result.ingredients.first.isBaseFlour, isTrue, reason: name);
        expect(result.fallbackWarning, isNull, reason: name);
      }
    });

    test('excludes lexical false positives before applying flour keywords', () {
      for (final name in [
        'Levadura',
        'Levadura de harina',
        'Polvo de hornear',
        'Azúcar',
        'Mantequilla',
      ]) {
        final result = engine.calculateExistingRecipe(
          ingredients: [
            ingredient(
              'Harina de trigo',
              100,
              MeasurementUnit.gram,
              base: true,
            ),
            ingredient(name, 50, MeasurementUnit.gram),
          ],
          outputUnit: OutputMassUnit.gram,
        );
        expect(result.ingredients.last.isBaseFlour, isFalse, reason: name);
      }
    });

    test('manual per-row overrides can force or exclude base flour', () {
      final result = engine.calculateExistingRecipe(
        ingredients: [
          ingredient('Harina integral', 500, MeasurementUnit.gram, base: false),
          ingredient('Mantequilla', 100, MeasurementUnit.gram, base: true),
        ],
        outputUnit: OutputMassUnit.gram,
      );

      expect(result.baseFlourGrams, 100);
      expect(result.ingredients[0].isBaseFlour, isFalse);
      expect(result.ingredients[0].bakerPercent, 500);
      expect(result.ingredients[1].isBaseFlour, isTrue);
      expect(result.ingredients[1].bakerPercent, 100);
    });

    test('sums multiple base flours to calculate baker percentages', () {
      final result = engine.calculateExistingRecipe(
        ingredients: [
          ingredient('Harina de trigo', 700, MeasurementUnit.gram),
          ingredient('Centeno', 300, MeasurementUnit.gram),
          ingredient('Agua', 650, MeasurementUnit.gram),
        ],
        outputUnit: OutputMassUnit.gram,
      );

      expect(result.baseFlourGrams, 1000);
      expect(result.ingredients.map((row) => row.bakerPercent), [70, 30, 65]);
      expect(result.totalMassGrams, 1650);
      expect(result.ingredients[0].isBaseFlour, isTrue);
      expect(result.ingredients[1].isBaseFlour, isTrue);
      expect(result.ingredients[2].isBaseFlour, isFalse);
    });

    test('scales all ingredient weights while preserving baker percentages', () {
      final result = engine.calculateExistingRecipe(
        ingredients: [
          ingredient('Harina blanca', 600, MeasurementUnit.gram),
          ingredient('Harina de centeno', 400, MeasurementUnit.gram),
          ingredient(
            'Agua',
            700,
            MeasurementUnit.gram,
            category: VolumeIngredientCategory.liquid,
          ),
          ingredient('Sal', 20, MeasurementUnit.gram),
        ],
        outputUnit: OutputMassUnit.gram,
      );

      final half = result.scaled(multiplier: 0.5);
      expect(half.baseFlourGrams, 500);
      expect(half.totalMassGrams, 860);
      expect(half.ingredients.map((row) => row.weightGrams), [300, 200, 350, 10]);
      expect(
        half.ingredients.map((row) => row.bakerPercent),
        result.ingredients.map((row) => row.bakerPercent),
      );

      final target = result.scaled(targetBaseFlourGrams: 2000);
      expect(target.baseFlourGrams, 2000);
      expect(target.totalMassGrams, 3440);
      expect(target.ingredients[2].weightGrams, 1400);
    });

    test('diagnoses hydration bands and estimates baked weight in output units', () {
      ExistingRecipeResult resultForWater(double water) =>
          engine.calculateExistingRecipe(
            ingredients: [
              ingredient('Harina', 1000, MeasurementUnit.gram),
              ingredient(
                'Agua',
                water,
                MeasurementUnit.gram,
                category: VolumeIngredientCategory.liquid,
              ),
            ],
            outputUnit: OutputMassUnit.kilogram,
          );

      expect(
        resultForWater(570).hydrationClassification,
        HydrationClassification.firm,
      );
      expect(
        resultForWater(580).hydrationClassification,
        HydrationClassification.dailyBread,
      );
      expect(
        resultForWater(680).hydrationClassification,
        HydrationClassification.dailyBread,
      );
      expect(
        resultForWater(700).hydrationClassification,
        HydrationClassification.openCrumb,
      );
      expect(
        resultForWater(780).hydrationClassification,
        HydrationClassification.openCrumb,
      );
      expect(
        resultForWater(781).hydrationClassification,
        HydrationClassification.highHydration,
      );

      final baked = resultForWater(500);
      expect(baked.hydrationPercent, 50);
      expect(baked.totalLiquidGrams, 500);
      expect(baked.bakedMassGrams, 1290);
      expect(baked.bakedMassInOutputUnit, 1.29);
    });

    test('falls back to the heaviest ingredient and returns an informative warning', () {
      final result = engine.calculateExistingRecipe(
        ingredients: [
          ingredient('Levadura', 20, MeasurementUnit.gram),
          ingredient('Mezcla sin clasificar', 300, MeasurementUnit.gram),
          ingredient('Sal', 50, MeasurementUnit.gram),
        ],
        outputUnit: OutputMassUnit.gram,
      );

      expect(result.baseFlourGrams, 300);
      expect(result.ingredients[1].isBaseFlour, isTrue);
      expect(result.ingredients[0].bakerPercent, closeTo(20 / 3, 1e-12));
      expect(result.fallbackWarning, contains('Mezcla sin clasificar'));
      expect(result.fallbackWarning, contains('300.0 g'));
      expect(
        result.scaled(multiplier: 0.5).fallbackWarning,
        contains('(150.0 g)'),
      );
    });

    test(
      'uses the first row for a tied fallback and rejects zero base weight',
      () {
        final result = engine.calculateExistingRecipe(
          ingredients: [
            ingredient('Primero', 100, MeasurementUnit.gram),
            ingredient('Segundo', 100, MeasurementUnit.gram),
          ],
          outputUnit: OutputMassUnit.gram,
        );

        expect(result.ingredients.first.isBaseFlour, isTrue);
        expect(result.ingredients.last.isBaseFlour, isFalse);
        expect(
          () => engine.calculateExistingRecipe(
            ingredients: [ingredient('Nada', 0, MeasurementUnit.gram)],
            outputUnit: OutputMassUnit.gram,
          ),
          throwsA(
            isA<CalculatorDomainException>().having(
              (error) => error.code,
              'code',
              CalculatorErrorCode.noBaseFlour,
            ),
          ),
        );
      },
    );

    test('converts total mass to the selected output unit', () {
      const inputs = [
        (OutputMassUnit.gram, 1000.0),
        (OutputMassUnit.kilogram, 1.0),
        (OutputMassUnit.pound, 1000 / 453.59237),
        (OutputMassUnit.ounce, 1000 / 28.349523125),
      ];
      for (final output in inputs) {
        final result = engine.calculateExistingRecipe(
          ingredients: [
            ingredient('Harina', 500, MeasurementUnit.gram),
            ingredient('Agua', 500, MeasurementUnit.gram),
          ],
          outputUnit: output.$1,
        );
        expect(result.totalMassInOutputUnit, closeTo(output.$2, 1e-12));
        expect(result.outputUnit, output.$1);
      }
    });

    test(
      'rejects missing ingredients and negative or non-finite quantities',
      () {
        expect(
          () => engine.calculateExistingRecipe(
            ingredients: const [],
            outputUnit: OutputMassUnit.gram,
          ),
          throwsA(
            isA<CalculatorDomainException>().having(
              (error) => error.code,
              'code',
              CalculatorErrorCode.noIngredients,
            ),
          ),
        );
        for (final amount in [-1.0, double.infinity, double.nan]) {
          expect(
            () => engine.calculateExistingRecipe(
              ingredients: [
                ingredient('Harina', 100, MeasurementUnit.gram),
                ingredient('Agua', amount, MeasurementUnit.gram),
              ],
              outputUnit: OutputMassUnit.gram,
            ),
            throwsA(isA<CalculatorDomainException>()),
          );
        }
      },
    );
  });

  group('dough division and yield', () {
    test('divides total mass evenly by a requested unit count', () {
      final result = engine.divideByUnits(totalMass: 1000, unitCount: 4);

      expect(result.pieceCount, 4);
      expect(result.massPerPiece, 250);
      expect(result.leftoverMass, 0);
    });

    test('floors by desired weight and reports exact leftover mass', () {
      final result = engine.divideByTargetWeight(
        totalMass: 1000,
        desiredMassPerPiece: 350,
      );

      expect(result.pieceCount, 2);
      expect(result.massPerPiece, 350);
      expect(result.leftoverMass, 300);
    });

    test('returns zero remainder for exact divisions and total as leftover when below target', () {
      final exact = engine.divideByTargetWeight(
        totalMass: 900,
        desiredMassPerPiece: 300,
      );
      final underweight = engine.divideByTargetWeight(
        totalMass: 200,
        desiredMassPerPiece: 300,
      );

      expect(exact.pieceCount, 3);
      expect(exact.leftoverMass, 0);
      expect(underweight.pieceCount, 0);
      expect(underweight.leftoverMass, 200);
    });

    test(
      'handles decimal exact divisions without hiding a real small remainder',
      () {
        final decimalExact = engine.divideByTargetWeight(
          totalMass: 0.3,
          desiredMassPerPiece: 0.1,
        );
        final smallLeftover = engine.divideByTargetWeight(
          totalMass: 1.0000000001,
          desiredMassPerPiece: 1,
        );

        expect(decimalExact.pieceCount, 3);
        expect(decimalExact.leftoverMass, 0);
        expect(smallLeftover.pieceCount, 1);
        expect(smallLeftover.leftoverMass, closeTo(1e-10, 1e-12));
      },
    );

    test('uses the same selected output unit for existing-recipe division', () {
      final result = engine.divideByTargetWeight(
        totalMass: 2,
        desiredMassPerPiece: 0.75,
      );

      expect(result.pieceCount, 2);
      expect(result.massPerPiece, 0.75);
      expect(result.leftoverMass, 0.5);
    });

    test('rejects invalid unit counts and target weights', () {
      expect(
        () => engine.divideByUnits(totalMass: 100, unitCount: 0),
        throwsA(isA<CalculatorDomainException>()),
      );
      expect(
        () =>
            engine.divideByTargetWeight(totalMass: 100, desiredMassPerPiece: 0),
        throwsA(isA<CalculatorDomainException>()),
      );
      expect(
        () => engine.divideByUnits(totalMass: double.infinity, unitCount: 1),
        throwsA(isA<CalculatorDomainException>()),
      );
    });

    group('summary rows, diagnostics, and scaling', () {
      test('builds creation rows without original units and existing rows with them', () {
        final creation = engine.calculateBreadCreation(creationInput());
        final creationRows = engine.buildSummaryRows(
          creationResult: creation,
        );
        final existing = engine.calculateExistingRecipe(
          ingredients: [
            ingredient('Harina', 500, MeasurementUnit.gram),
            ingredient(
              'Huevo',
              4,
              MeasurementUnit.unit,
              unitWeightGrams: 50,
            ),
          ],
          outputUnit: OutputMassUnit.gram,
        );
        final existingRows = engine.buildSummaryRows(
          existingRecipeResult: existing,
        );

        expect(creationRows, isNotEmpty);
        expect(
          creationRows.every(
            (row) => row.originalAmount == null && row.originalUnit == null,
          ),
          isTrue,
        );
        expect(existingRows, hasLength(2));
        expect(existingRows.last.originalAmount, 4);
        expect(existingRows.last.originalUnit, 'unidad');
      });

      test('scaling preserves baker percentages and scales grams and source units', () {
        final base = engine.calculateExistingRecipe(
          ingredients: [
            ingredient('Harina', 500, MeasurementUnit.gram),
            ingredient(
              'Huevo',
              4,
              MeasurementUnit.unit,
              unitWeightGrams: 50,
            ),
            ingredient(
              'Agua',
              300,
              MeasurementUnit.gram,
              category: VolumeIngredientCategory.liquid,
            ),
          ],
          outputUnit: OutputMassUnit.gram,
        );
        final rows = engine.buildSummaryRows(existingRecipeResult: base);
        final doubledRows = rows.map((row) => row.scaled(2)).toList();
        final doubled = base.scaled(multiplier: 2);
        final divided = engine.divideByUnits(
          totalMass: engine.scaleMass(base.totalMassGrams, 2),
          unitCount: 4,
        );

        expect(doubledRows.map((row) => row.bakerPercent), [100, 40, 60]);
        expect(doubledRows.map((row) => row.baseGrams), [1000, 400, 600]);
        expect(doubledRows[1].originalAmount, 8);
        expect(doubled.ingredients[1].originalAmount, 8);
        expect(doubled.totalMassGrams, 2000);
        expect(doubled.bakedMassGrams, 1720);
        expect(divided.massPerPiece, 500);
      });

      test('diagnoses creation hydration with and without a pre-ferment', () {
        final withoutPreFerment = engine.calculateBreadCreation(
          creationInput(
            eggsEnabled: true,
            eggs: 10,
            milkEnabled: true,
            milk: 10,
          ),
        );
        final withPreFerment = engine.calculateBreadCreation(
          creationInput(
            preFerment: const PreFermentInput(
              type: PreFermentType.sponge,
              flourGrams: 100,
              hydrationPercent: 65,
              yeastPercent: 2,
            ),
          ),
        );

        expect(withoutPreFerment.hydrationPercent, closeTo(66.6667, 0.001));
        expect(
          withoutPreFerment.hydrationDiagnostic,
          HydrationDiagnostic.dailyBread,
        );
        expect(withPreFerment.hydrationPercent, closeTo(60.6061, 0.001));
        expect(
          withPreFerment.hydrationDiagnostic,
          HydrationDiagnostic.dailyBread,
        );
        expect(
          withoutPreFerment.bakedMassGrams,
          closeTo(withoutPreFerment.totalDoughGrams * 0.86, 1e-9),
        );
      });
    });
  });
}

Matcher _closeTo(double value) => closeTo(value, 1e-9);
