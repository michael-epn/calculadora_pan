const _massOuncesToGrams = 28.349523125;
const _massPoundsToGrams = 453.59237;

enum CalculatorErrorCode {
  invalidInput,
  outsideAllowedRange,
  invalidFatTotal,
  negativeMainWater,
  noIngredients,
  noBaseFlour,
  missingVolumeDensity,
  invalidYield,
}

class CalculatorDomainException implements Exception {
  const CalculatorDomainException(this.code, this.message);

  final CalculatorErrorCode code;
  final String message;

  bool get isBlocking => true;

  @override
  String toString() => 'CalculatorDomainException($code): $message';
}

enum FlourBlendRatio {
  primary70Secondary30(0.7, 0.3),
  primary60Secondary40(0.6, 0.4);

  const FlourBlendRatio(this.primaryShare, this.secondaryShare);

  final double primaryShare;
  final double secondaryShare;
}

enum FatType { butter, margarine, shortening }

class FatAttributeMatrix {
  const FatAttributeMatrix({
    required this.flavor,
    required this.moisture,
    required this.emulsion,
  });

  final String flavor;
  final String moisture;
  final String emulsion;
}

const Map<FatType, FatAttributeMatrix> fatAttributeMatrix = {
  FatType.butter: FatAttributeMatrix(
    flavor: '+ Sabor',
    moisture: '+ Humedad',
    emulsion: '- Emulsión',
  ),
  FatType.margarine: FatAttributeMatrix(
    flavor: '+/- Sabor',
    moisture: '- Humedad',
    emulsion: '+ Emulsión',
  ),
  FatType.shortening: FatAttributeMatrix(
    flavor: '- Sabor',
    moisture: '+ Humedad',
    emulsion: '+/- Emulsión',
  ),
};

enum PreFermentType { sponge, biga, poolish }

class PreFermentInput {
  const PreFermentInput({
    required this.type,
    required this.flourGrams,
    required this.hydrationPercent,
    required this.yeastPercent,
  });

  final PreFermentType type;
  final double flourGrams;
  final double hydrationPercent;
  final double yeastPercent;
}

class PreFermentResult {
  const PreFermentResult({
    required this.type,
    required this.flourGrams,
    required this.hydrationPercent,
    required this.yeastPercent,
    required this.waterGrams,
    required this.yeastGrams,
    required this.totalMassGrams,
    required this.waterPercentOfMainFlour,
  });

  final PreFermentType type;
  final double flourGrams;
  final double hydrationPercent;
  final double yeastPercent;
  final double waterGrams;
  final double yeastGrams;
  final double totalMassGrams;
  final double waterPercentOfMainFlour;
}

class BreadCreationInput {
  const BreadCreationInput({
    required this.mainFlourGrams,
    required this.saltPercent,
    required this.sugarPercent,
    required this.butterPercent,
    required this.margarinePercent,
    required this.shorteningPercent,
    this.flourBlendRatio,
    this.mainFlourName = 'Harina principal',
    this.secondaryFlourName = 'Harina secundaria',
    this.eggsEnabled = false,
    this.eggsPercent,
    this.milkEnabled = false,
    this.milkPercent,
    this.doughYeastPercent = 3,
    this.preFerment,
  });

  /// Total grams of flour, which is the 100% baker's-percentage base.
  ///
  /// If a blend ratio is selected, this total is split between both flours.
  final double mainFlourGrams;
  final String mainFlourName;
  final String secondaryFlourName;
  final FlourBlendRatio? flourBlendRatio;
  final double saltPercent;
  final double sugarPercent;
  final double butterPercent;
  final double margarinePercent;
  final double shorteningPercent;
  final bool eggsEnabled;
  final double? eggsPercent;
  final bool milkEnabled;
  final double? milkPercent;
  final double doughYeastPercent;
  final PreFermentInput? preFerment;
}

class BreadCreationResult {
  const BreadCreationResult({
    required this.mainFlourName,
    required this.mainFlourGrams,
    required this.secondaryFlourName,
    required this.secondaryFlourGrams,
    required this.saltPercent,
    required this.saltGrams,
    required this.sugarPercent,
    required this.sugarGrams,
    required this.sugarWaterAdjustmentPercent,
    required this.fatPercent,
    required this.fatGrams,
    required this.fatWaterAdjustmentPercent,
    required this.eggsPercent,
    required this.eggsGrams,
    required this.milkPercent,
    required this.milkGrams,
    required this.doughYeastPercent,
    required this.doughYeastGrams,
    required this.preFerment,
    required this.mainWaterPercent,
    required this.mainWaterGrams,
    required this.totalDoughGrams,
  });

  final String mainFlourName;
  final double mainFlourGrams;
  final String secondaryFlourName;
  final double secondaryFlourGrams;
  final double saltPercent;
  final double saltGrams;
  final double sugarPercent;
  final double sugarGrams;
  final double sugarWaterAdjustmentPercent;
  final double fatPercent;
  final Map<FatType, double> fatGrams;
  final double fatWaterAdjustmentPercent;
  final double eggsPercent;
  final double eggsGrams;
  final double milkPercent;
  final double milkGrams;
  final double doughYeastPercent;
  final double doughYeastGrams;
  final PreFermentResult? preFerment;
  final double mainWaterPercent;
  final double mainWaterGrams;
  final double totalDoughGrams;

  double get totalFatGrams =>
      fatGrams.values.fold(0, (total, grams) => total + grams);

  double get hydrationPercent =>
      (mainWaterGrams +
          milkGrams +
          eggsGrams +
          (preFerment?.waterGrams ?? 0)) /
      (mainFlourGrams +
          secondaryFlourGrams +
          (preFerment?.flourGrams ?? 0)) *
      100;

  HydrationDiagnostic get hydrationDiagnostic =>
      HydrationDiagnostic.fromPercent(hydrationPercent);

  double get bakedMassGrams => totalDoughGrams * 0.86;
}

enum MeasurementUnit {
  milligram,
  gram,
  kilogram,
  milliliter,
  liter,
  ounce,
  pound,
  cup,
  tablespoon,
  teaspoon,
  unit,

  ;

  String get symbol => switch (this) {
    MeasurementUnit.milligram => 'mg',
    MeasurementUnit.gram => 'g',
    MeasurementUnit.kilogram => 'kg',
    MeasurementUnit.milliliter => 'ml',
    MeasurementUnit.liter => 'l',
    MeasurementUnit.ounce => 'oz',
    MeasurementUnit.pound => 'lb',
    MeasurementUnit.cup => 'taza',
    MeasurementUnit.tablespoon => 'cda',
    MeasurementUnit.teaspoon => 'cdta',
    MeasurementUnit.unit => 'unidad',
  };
}

enum VolumeIngredientCategory { flour, liquid, fat, salt, sugar, yeast, other }

enum OutputMassUnit { gram, kilogram, pound, ounce }

enum HydrationDiagnostic {
  firm('Masa firme'),
  dailyBread('Pan diario'),
  openCrumb('Miga abierta/artesanal'),
  highHydration('Alta hidratación');

  const HydrationDiagnostic(this.label);

  final String label;

  static HydrationDiagnostic fromPercent(double hydrationPercent) {
    const roundingTolerance = 1e-10;
    if (hydrationPercent < 58 - roundingTolerance) {
      return HydrationDiagnostic.firm;
    }
    if (hydrationPercent <= 68 + roundingTolerance) {
      return HydrationDiagnostic.dailyBread;
    }
    if (hydrationPercent <= 78 + roundingTolerance) {
      return HydrationDiagnostic.openCrumb;
    }
    return HydrationDiagnostic.highHydration;
  }
}

typedef HydrationClassification = HydrationDiagnostic;

class RecipeSummaryRow {
  const RecipeSummaryRow({
    required this.ingredientName,
    required this.bakerPercent,
    required this.baseGrams,
    this.originalAmount,
    this.originalUnit,
  });

  final String ingredientName;
  final double bakerPercent;
  final double baseGrams;
  final double? originalAmount;
  final String? originalUnit;

  RecipeSummaryRow scaled(double scaleFactor) => RecipeSummaryRow(
    ingredientName: ingredientName,
    bakerPercent: bakerPercent,
    baseGrams: _scaleMass(baseGrams, scaleFactor),
    originalAmount: originalAmount == null
        ? null
        : _scaleMass(originalAmount!, scaleFactor),
    originalUnit: originalUnit,
  );

  Map<String, Object?> toJson() => {
    'ingredientName': ingredientName,
    'bakerPercent': bakerPercent,
    'baseGrams': baseGrams,
    'originalAmount': originalAmount,
    'originalUnit': originalUnit,
  };

  factory RecipeSummaryRow.fromJson(Map<String, Object?> json) =>
      RecipeSummaryRow(
        ingredientName: json['ingredientName']! as String,
        bakerPercent: (json['bakerPercent']! as num).toDouble(),
        baseGrams: (json['baseGrams']! as num).toDouble(),
        originalAmount: (json['originalAmount'] as num?)?.toDouble(),
        originalUnit: json['originalUnit'] as String?,
      );
}

class ExistingRecipeIngredientInput {
  const ExistingRecipeIngredientInput({
    required this.name,
    required this.amount,
    required this.unit,
    this.category = VolumeIngredientCategory.other,
    this.customDensityGramsPerMilliliter,
    this.baseFlourOverride,
    this.unitWeightGrams,
  });

  final String name;
  final double amount;
  final MeasurementUnit unit;
  final VolumeIngredientCategory category;
  final double? customDensityGramsPerMilliliter;
  final double? unitWeightGrams;

  /// `null` uses lexical detection, otherwise manually forces on or off.
  final bool? baseFlourOverride;
}

class ExistingRecipeIngredientResult {
  const ExistingRecipeIngredientResult({
    required this.name,
    required this.originalAmount,
    required this.originalUnit,
    required this.weightGrams,
    required this.isBaseFlour,
    required this.bakerPercent,
    this.category = VolumeIngredientCategory.other,
  });

  final String name;
  final double originalAmount;
  final MeasurementUnit originalUnit;
  final double weightGrams;
  final bool isBaseFlour;
  final double bakerPercent;
  final VolumeIngredientCategory category;
}

class ExistingRecipeResult {
  const ExistingRecipeResult({
    required this.ingredients,
    required this.baseFlourGrams,
    required this.totalMassGrams,
    required this.outputUnit,
    required this.totalMassInOutputUnit,
    required this.fallbackWarning,
  });

  final List<ExistingRecipeIngredientResult> ingredients;
  final double baseFlourGrams;
  final double totalMassGrams;
  final OutputMassUnit outputUnit;
  final double totalMassInOutputUnit;
  final String? fallbackWarning;

  double get totalLiquidGrams => ingredients
      .where(
        (ingredient) => ingredient.category == VolumeIngredientCategory.liquid,
      )
      .fold(0, (total, ingredient) => total + ingredient.weightGrams);

  double get hydrationPercent => totalLiquidGrams / baseFlourGrams * 100;

  HydrationDiagnostic get hydrationClassification =>
      HydrationDiagnostic.fromPercent(hydrationPercent);

  double get bakedMassGrams => _scaleMass(totalMassGrams, 0.86);

  double get bakedMassInOutputUnit => totalMassInOutputUnit * 0.86;

  ExistingRecipeResult scaled({
    double? multiplier,
    double? targetBaseFlourGrams,
  }) {
    if (multiplier != null && targetBaseFlourGrams != null) {
      throw const CalculatorDomainException(
        CalculatorErrorCode.invalidInput,
        'Usa un multiplicador o un peso objetivo de harina, no ambos.',
      );
    }
    if (targetBaseFlourGrams != null &&
        (!targetBaseFlourGrams.isFinite || targetBaseFlourGrams <= 0)) {
      throw const CalculatorDomainException(
        CalculatorErrorCode.invalidInput,
        'La harina objetivo debe ser mayor que 0 g.',
      );
    }
    final scale = targetBaseFlourGrams == null
        ? multiplier ?? 1
        : targetBaseFlourGrams / baseFlourGrams;
    if (!scale.isFinite || scale <= 0) {
      throw const CalculatorDomainException(
        CalculatorErrorCode.invalidInput,
        'El multiplicador debe ser mayor que 0.',
      );
    }
    final scaledIngredients = List<ExistingRecipeIngredientResult>.unmodifiable(
      ingredients.map(
        (ingredient) => ExistingRecipeIngredientResult(
          name: ingredient.name,
          originalAmount: _scaleMass(ingredient.originalAmount, scale),
          originalUnit: ingredient.originalUnit,
          weightGrams: ingredient.weightGrams * scale,
          isBaseFlour: ingredient.isBaseFlour,
          bakerPercent: ingredient.bakerPercent,
          category: ingredient.category,
        ),
      ),
    );
    final scaledTotalMass = totalMassGrams * scale;
    final scaledBaseFlour = baseFlourGrams * scale;
    if (!scaledTotalMass.isFinite || !scaledBaseFlour.isFinite) {
      throw const CalculatorDomainException(
        CalculatorErrorCode.invalidInput,
        'El peso escalado excede el rango permitido.',
      );
    }
    final scaledFallbackWarning = fallbackWarning == null
        ? null
        : 'No se detectó una harina base; se usó '
              '"${scaledIngredients.firstWhere((ingredient) => ingredient.isBaseFlour).name}" '
              '($scaledBaseFlour g) como base.';
    return ExistingRecipeResult(
      ingredients: scaledIngredients,
      baseFlourGrams: scaledBaseFlour,
      totalMassGrams: scaledTotalMass,
      outputUnit: outputUnit,
      totalMassInOutputUnit: _scaleMass(totalMassInOutputUnit, scale),
      fallbackWarning: scaledFallbackWarning,
    );
  }
}

class DoughDivisionResult {
  const DoughDivisionResult({
    required this.totalMass,
    required this.pieceCount,
    required this.massPerPiece,
    required this.leftoverMass,
  });

  /// All mass values use the same unit supplied to the division method.
  final double totalMass;
  final int pieceCount;
  final double massPerPiece;
  final double leftoverMass;
}

class CalculatorEngine {
  const CalculatorEngine();

  bool detectsBaseFlourName(String name) => _isLikelyBaseFlour(name);

  double scaleMass(double mass, double scaleFactor) =>
      _scaleMass(mass, scaleFactor);

  List<RecipeSummaryRow> buildSummaryRows({
    BreadCreationResult? creationResult,
    ExistingRecipeResult? existingRecipeResult,
  }) {
    if ((creationResult == null) == (existingRecipeResult == null)) {
      throw ArgumentError(
        'Indica exactamente un resultado de creación o receta existente.',
      );
    }

    if (existingRecipeResult case final result?) {
      return List<RecipeSummaryRow>.unmodifiable(
        result.ingredients.map(
          (ingredient) => RecipeSummaryRow(
            ingredientName: ingredient.name,
            bakerPercent: ingredient.bakerPercent,
            baseGrams: ingredient.weightGrams,
            originalAmount: ingredient.originalAmount,
            originalUnit: ingredient.originalUnit.symbol,
          ),
        ),
      );
    }

    final result = creationResult!;
    final flourBase =
        result.mainFlourGrams +
        result.secondaryFlourGrams +
        (result.preFerment?.flourGrams ?? 0);
    final rows = <RecipeSummaryRow>[];
    void add(String name, double grams) {
      if (grams <= 0) return;
      rows.add(
        RecipeSummaryRow(
          ingredientName: name,
          bakerPercent: grams / flourBase * 100,
          baseGrams: grams,
        ),
      );
    }

    add(result.mainFlourName, result.mainFlourGrams);
    add(result.secondaryFlourName, result.secondaryFlourGrams);
    add('Agua', result.mainWaterGrams);
    add('Sal', result.saltGrams);
    add('Azúcar', result.sugarGrams);
    for (final entry in result.fatGrams.entries) {
      add(switch (entry.key) {
        FatType.butter => 'Mantequilla',
        FatType.margarine => 'Margarina',
        FatType.shortening => 'Manteca vegetal',
      }, entry.value);
    }
    add('Huevo', result.eggsGrams);
    add('Leche', result.milkGrams);
    add('Levadura del amasijo', result.doughYeastGrams);
    if (result.preFerment case final preferment?) {
      add('Harina del pre-fermento', preferment.flourGrams);
      add('Agua del pre-fermento', preferment.waterGrams);
      add('Levadura del pre-fermento', preferment.yeastGrams);
    }
    return List<RecipeSummaryRow>.unmodifiable(rows);
  }

  BreadCreationResult calculateBreadCreation(BreadCreationInput input) {
    _requirePositiveFinite(input.mainFlourGrams, 'El total de harina');
    _requireRange(input.saltPercent, 1.5, 2, 'La sal');
    _requireRange(input.sugarPercent, 8, 15, 'El azúcar');
    final rawFatPercent =
        input.butterPercent + input.margarinePercent + input.shorteningPercent;
    for (final entry in {
      FatType.butter: input.butterPercent,
      FatType.margarine: input.margarinePercent,
      FatType.shortening: input.shorteningPercent,
    }.entries) {
      _requireNonNegativeFinite(entry.value, 'El porcentaje de ${entry.key}');
    }
    const fatRangeEpsilon = 1e-9;
    if (rawFatPercent < 10 - fatRangeEpsilon ||
        rawFatPercent > 25 + fatRangeEpsilon) {
      throw CalculatorDomainException(
        CalculatorErrorCode.invalidFatTotal,
        'La grasa total debe estar entre 10% y 25%.',
      );
    }
    final fatPercent = rawFatPercent.clamp(10.0, 25.0).toDouble();
    final eggsPercent = input.eggsEnabled
        ? _requireOptionalRange(input.eggsPercent, 10, 20, 'Los huevos')
        : 0.0;
    final milkPercent = input.milkEnabled
        ? _requireOptionalRange(input.milkPercent, 10, 20, 'La leche')
        : 0.0;
    final totalFlourGrams = input.mainFlourGrams;
    final preFerment = input.preFerment == null
        ? null
        : _calculatePreFerment(input.preFerment!, totalFlourGrams);
    final doughYeastPercent = preFerment == null
        ? _requireRange(
            input.doughYeastPercent,
            3,
            5,
            'La levadura del amasijo',
          )
        : 0.0;

    final sugarWaterAdjustment = input.sugarPercent > 8
        ? input.sugarPercent / 5
        : 0.0;
    final fatWaterAdjustment = fatPercent > 8 ? fatPercent / 3 : 0.0;
    final preFermentWaterPercent = preFerment?.waterPercentOfMainFlour ?? 0;
    final mainWaterPercent =
        70 -
        sugarWaterAdjustment -
        fatWaterAdjustment -
        milkPercent -
        eggsPercent -
        preFermentWaterPercent;
    if (mainWaterPercent < 0) {
      throw const CalculatorDomainException(
        CalculatorErrorCode.negativeMainWater,
        'La hidratación del pre-fermento o los líquidos opcionales ya cubren '
        'el total de agua requerido.',
      );
    }

    final mainFlourGrams = input.flourBlendRatio == null
        ? totalFlourGrams
        : totalFlourGrams * input.flourBlendRatio!.primaryShare;
    final secondaryFlourGrams = input.flourBlendRatio == null
        ? 0.0
        : totalFlourGrams * input.flourBlendRatio!.secondaryShare;

    final saltGrams = _grams(totalFlourGrams, input.saltPercent);
    final sugarGrams = _grams(totalFlourGrams, input.sugarPercent);
    final fatGrams = Map<FatType, double>.unmodifiable({
      FatType.butter: _grams(totalFlourGrams, input.butterPercent),
      FatType.margarine: _grams(totalFlourGrams, input.margarinePercent),
      FatType.shortening: _grams(totalFlourGrams, input.shorteningPercent),
    });
    final eggsGrams = _grams(totalFlourGrams, eggsPercent);
    final milkGrams = _grams(totalFlourGrams, milkPercent);
    final doughYeastGrams = _grams(totalFlourGrams, doughYeastPercent);
    final mainWaterGrams = _grams(totalFlourGrams, mainWaterPercent);

    final totalFatGrams = fatGrams.values.fold<double>(
      0,
      (total, grams) => total + grams,
    );
    final totalDoughGrams =
        mainFlourGrams +
        secondaryFlourGrams +
        saltGrams +
        sugarGrams +
        totalFatGrams +
        eggsGrams +
        milkGrams +
        doughYeastGrams +
        mainWaterGrams +
        (preFerment?.totalMassGrams ?? 0);

    return BreadCreationResult(
      mainFlourName: input.mainFlourName,
      mainFlourGrams: mainFlourGrams,
      secondaryFlourName: input.secondaryFlourName,
      secondaryFlourGrams: secondaryFlourGrams,
      saltPercent: input.saltPercent,
      saltGrams: saltGrams,
      sugarPercent: input.sugarPercent,
      sugarGrams: sugarGrams,
      sugarWaterAdjustmentPercent: sugarWaterAdjustment,
      fatPercent: fatPercent,
      fatGrams: fatGrams,
      fatWaterAdjustmentPercent: fatWaterAdjustment,
      eggsPercent: eggsPercent,
      eggsGrams: eggsGrams,
      milkPercent: milkPercent,
      milkGrams: milkGrams,
      doughYeastPercent: doughYeastPercent,
      doughYeastGrams: doughYeastGrams,
      preFerment: preFerment,
      mainWaterPercent: mainWaterPercent,
      mainWaterGrams: mainWaterGrams,
      totalDoughGrams: totalDoughGrams,
    );
  }

  ExistingRecipeResult calculateExistingRecipe({
    required List<ExistingRecipeIngredientInput> ingredients,
    required OutputMassUnit outputUnit,
  }) {
    if (ingredients.isEmpty) {
      throw const CalculatorDomainException(
        CalculatorErrorCode.noIngredients,
        'Agrega al menos un ingrediente.',
      );
    }

    final weights = <double>[];
    final detectedBaseFlours = <bool>[];
    for (final ingredient in ingredients) {
      _requireNonNegativeFinite(
        ingredient.amount,
        'La cantidad de ${ingredient.name}',
      );
      weights.add(ingredientWeightGrams(ingredient));
      detectedBaseFlours.add(
        ingredient.baseFlourOverride ?? _isLikelyBaseFlour(ingredient.name),
      );
    }

    String? fallbackWarning;
    var baseFlours = detectedBaseFlours;
    if (!baseFlours.any((isBaseFlour) => isBaseFlour)) {
      var heaviestIndex = 0;
      for (var index = 1; index < weights.length; index++) {
        if (weights[index] > weights[heaviestIndex]) {
          heaviestIndex = index;
        }
      }
      if (weights[heaviestIndex] <= 0) {
        throw const CalculatorDomainException(
          CalculatorErrorCode.noBaseFlour,
          'El peso total de la harina base debe ser mayor que 0 g.',
        );
      }
      baseFlours = List<bool>.generate(
        ingredients.length,
        (index) => index == heaviestIndex,
      );
      fallbackWarning =
          'No se detectó una harina base; se usó "${ingredients[heaviestIndex].name}" '
          '(${weights[heaviestIndex]} g) como base.';
    }

    var baseFlourGrams = 0.0;
    var totalMassGrams = 0.0;
    for (var index = 0; index < ingredients.length; index++) {
      totalMassGrams += weights[index];
      if (baseFlours[index]) baseFlourGrams += weights[index];
    }
    if (baseFlourGrams <= 0) {
      throw const CalculatorDomainException(
        CalculatorErrorCode.noBaseFlour,
        'El peso total de la harina base debe ser mayor que 0 g.',
      );
    }

    final results = List<ExistingRecipeIngredientResult>.generate(
      ingredients.length,
      (index) => ExistingRecipeIngredientResult(
        name: ingredients[index].name,
        originalAmount: ingredients[index].amount,
        originalUnit: ingredients[index].unit,
        weightGrams: weights[index],
        isBaseFlour: baseFlours[index],
        bakerPercent: weights[index] / baseFlourGrams * 100,
        category: ingredients[index].category,
      ),
      growable: false,
    );
    return ExistingRecipeResult(
      ingredients: List.unmodifiable(results),
      baseFlourGrams: baseFlourGrams,
      totalMassGrams: totalMassGrams,
      outputUnit: outputUnit,
      totalMassInOutputUnit: _fromGrams(totalMassGrams, outputUnit),
      fallbackWarning: fallbackWarning,
    );
  }

  DoughDivisionResult divideByUnits({
    required double totalMass,
    required int unitCount,
  }) {
    _requireNonNegativeFinite(totalMass, 'La masa total');
    if (unitCount <= 0) {
      throw const CalculatorDomainException(
        CalculatorErrorCode.invalidYield,
        'La cantidad de unidades debe ser mayor que 0.',
      );
    }
    return DoughDivisionResult(
      totalMass: totalMass,
      pieceCount: unitCount,
      massPerPiece: totalMass / unitCount,
      leftoverMass: 0,
    );
  }

  DoughDivisionResult divideByTargetWeight({
    required double totalMass,
    required double desiredMassPerPiece,
  }) {
    _requireNonNegativeFinite(totalMass, 'La masa total');
    _requirePositiveFinite(desiredMassPerPiece, 'El peso deseado por pieza');
    final quotient = totalMass / desiredMassPerPiece;
    if (!quotient.isFinite) {
      throw const CalculatorDomainException(
        CalculatorErrorCode.invalidYield,
        'La cantidad de piezas supera el rango calculable.',
      );
    }
    final nearestCount = quotient.round();
    final integerTolerance = 1e-12 * (quotient.abs() > 1 ? quotient.abs() : 1);
    final adjustedPieceCount =
        (quotient - nearestCount).abs() <= integerTolerance
        ? nearestCount
        : quotient.floor();
    final rawLeftover = totalMass - adjustedPieceCount * desiredMassPerPiece;
    final zeroTolerance = 1e-12 * (totalMass > 1 ? totalMass : 1);
    final leftoverMass = rawLeftover.abs() <= zeroTolerance ? 0.0 : rawLeftover;
    return DoughDivisionResult(
      totalMass: totalMass,
      pieceCount: adjustedPieceCount,
      massPerPiece: desiredMassPerPiece,
      leftoverMass: leftoverMass,
    );
  }

  PreFermentResult _calculatePreFerment(
    PreFermentInput input,
    double mainFlourGrams,
  ) {
    _requirePositiveFinite(input.flourGrams, 'La harina del pre-fermento');
    _requireRange(input.yeastPercent, 0.5, 6, 'La levadura del pre-fermento');
    switch (input.type) {
      case PreFermentType.sponge:
        _requireRange(
          input.hydrationPercent,
          60,
          70,
          'La hidratación de la masa esponja',
        );
      case PreFermentType.biga:
        _requireRange(
          input.hydrationPercent,
          50,
          50,
          'La hidratación de la biga',
        );
      case PreFermentType.poolish:
        _requireRange(
          input.hydrationPercent,
          100,
          100,
          'La hidratación del poolish',
        );
    }

    final waterGrams = _grams(input.flourGrams, input.hydrationPercent);
    final yeastGrams = _grams(input.flourGrams, input.yeastPercent);
    return PreFermentResult(
      type: input.type,
      flourGrams: input.flourGrams,
      hydrationPercent: input.hydrationPercent,
      yeastPercent: input.yeastPercent,
      waterGrams: waterGrams,
      yeastGrams: yeastGrams,
      totalMassGrams: input.flourGrams + waterGrams + yeastGrams,
      waterPercentOfMainFlour: waterGrams / mainFlourGrams * 100,
    );
  }

  double _toGrams(ExistingRecipeIngredientInput ingredient) {
    final unit = ingredient.unit;
    switch (unit) {
      case MeasurementUnit.milligram:
        return ingredient.amount / 1000;
      case MeasurementUnit.gram:
        return ingredient.amount;
      case MeasurementUnit.kilogram:
        return ingredient.amount * 1000;
      case MeasurementUnit.ounce:
        return ingredient.amount * _massOuncesToGrams;
      case MeasurementUnit.pound:
        return ingredient.amount * _massPoundsToGrams;
      case MeasurementUnit.milliliter:
        return _volumeToGrams(ingredient, ingredient.amount);
      case MeasurementUnit.liter:
        return _volumeToGrams(ingredient, ingredient.amount * 1000);
      case MeasurementUnit.cup:
        return _volumeToGrams(ingredient, ingredient.amount * 240);
      case MeasurementUnit.tablespoon:
        return _volumeToGrams(ingredient, ingredient.amount * 15);
      case MeasurementUnit.teaspoon:
        return _volumeToGrams(ingredient, ingredient.amount * 5);
      case MeasurementUnit.unit:
        final unitWeightGrams = ingredient.unitWeightGrams;
        if (unitWeightGrams == null ||
            !unitWeightGrams.isFinite ||
            unitWeightGrams <= 0) {
          throw CalculatorDomainException(
            CalculatorErrorCode.invalidInput,
            'Indica un peso por unidad válido para "${ingredient.name}".',
          );
        }
        return ingredient.amount * unitWeightGrams;
    }
  }

  double ingredientWeightGrams(ExistingRecipeIngredientInput ingredient) {
    _requireNonNegativeFinite(
      ingredient.amount,
      'La cantidad de ${ingredient.name}',
    );
    final weight = _toGrams(ingredient);
    if (!weight.isFinite) {
      throw const CalculatorDomainException(
        CalculatorErrorCode.invalidInput,
        'El peso calculado excede el rango permitido.',
      );
    }
    return weight;
  }

  double _volumeToGrams(
    ExistingRecipeIngredientInput ingredient,
    double milliliters,
  ) {
    final density = switch (ingredient.category) {
      VolumeIngredientCategory.flour => 125 / 240,
      VolumeIngredientCategory.liquid => 1.0,
      VolumeIngredientCategory.fat => 227 / 240,
      VolumeIngredientCategory.salt => 1.20,
      VolumeIngredientCategory.sugar => 200 / 240,
      VolumeIngredientCategory.yeast => 0.65,
      VolumeIngredientCategory.other =>
        ingredient.customDensityGramsPerMilliliter,
    };
    if (density == null || !density.isFinite || density <= 0) {
      throw CalculatorDomainException(
        CalculatorErrorCode.missingVolumeDensity,
        'Falta una densidad válida para medir por volumen "${ingredient.name}".',
      );
    }
    return milliliters * density;
  }

  double _fromGrams(double grams, OutputMassUnit unit) => switch (unit) {
    OutputMassUnit.gram => grams,
    OutputMassUnit.kilogram => grams / 1000,
    OutputMassUnit.pound => grams / _massPoundsToGrams,
    OutputMassUnit.ounce => grams / _massOuncesToGrams,
  };

  bool _isLikelyBaseFlour(String name) {
    final normalized = _normalizeLexicalText(name);
    const excluded = {'levadura', 'polvo', 'azucar', 'mantequilla'};
    if (normalized.any(excluded.contains)) return false;
    const flourTerms = {
      'harina',
      'flour',
      'centeno',
      'integral',
      'espelta',
      'semola',
      '000',
      '0000',
      'fuerza',
    };
    return normalized.any(flourTerms.contains);
  }
}

Set<String> _normalizeLexicalText(String value) {
  var normalized = value.toLowerCase();
  const substitutions = {
    'á': 'a',
    'é': 'e',
    'í': 'i',
    'ó': 'o',
    'ú': 'u',
    'ü': 'u',
    'ñ': 'n',
  };
  for (final substitution in substitutions.entries) {
    normalized = normalized.replaceAll(substitution.key, substitution.value);
  }
  return normalized
      .split(RegExp(r'[^a-z0-9]+'))
      .where((word) => word.isNotEmpty)
      .toSet();
}

double _scaleMass(double mass, double scaleFactor) {
  _requireNonNegativeFinite(mass, 'La masa');
  _requirePositiveFinite(scaleFactor, 'El factor de escalado');
  final scaledMass = mass * scaleFactor;
  if (!scaledMass.isFinite) {
    throw const CalculatorDomainException(
      CalculatorErrorCode.invalidInput,
      'El peso escalado excede el rango permitido.',
    );
  }
  return scaledMass;
}

double _grams(double flourGrams, double percent) => flourGrams * percent / 100;

void _requirePositiveFinite(double value, String label) {
  if (!value.isFinite || value <= 0) {
    throw CalculatorDomainException(
      CalculatorErrorCode.invalidInput,
      '$label debe ser un valor finito mayor que 0.',
    );
  }
}

void _requireNonNegativeFinite(double value, String label) {
  if (!value.isFinite || value < 0) {
    throw CalculatorDomainException(
      CalculatorErrorCode.invalidInput,
      '$label debe ser un valor finito igual o mayor que 0.',
    );
  }
}

double _requireOptionalRange(
  double? value,
  double minimum,
  double maximum,
  String label,
) {
  if (value == null) {
    throw CalculatorDomainException(
      CalculatorErrorCode.invalidInput,
      'Indica el porcentaje de $label.',
    );
  }
  return _requireRange(value, minimum, maximum, label);
}

double _requireRange(
  double value,
  double minimum,
  double maximum,
  String label,
) {
  if (!value.isFinite || value < minimum || value > maximum) {
    throw CalculatorDomainException(
      CalculatorErrorCode.outsideAllowedRange,
      '$label debe estar entre $minimum% y $maximum%.',
    );
  }
  return value;
}
