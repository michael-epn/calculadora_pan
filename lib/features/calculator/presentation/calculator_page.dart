import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../library/domain/recipe.dart';
import '../domain/calculation_cache_item.dart';
import '../domain/calculator_engine.dart';
import 'recipe_summary_table.dart';

enum _CalculatorMode { fromScratch, existingRecipe }

enum _YieldMode { byUnit, byWeight }

class _IngredientDraft {
  const _IngredientDraft({
    required this.name,
    required this.amount,
    required this.unit,
    required this.category,
    this.density,
    this.unitWeightGrams,
    this.baseOverride,
  });

  final String name;
  final double amount;
  final MeasurementUnit unit;
  final VolumeIngredientCategory category;
  final double? density;
  final double? unitWeightGrams;
  final bool? baseOverride;

  _IngredientDraft withBaseOverride(bool value) => _IngredientDraft(
    name: name,
    amount: amount,
    unit: unit,
    category: category,
    density: density,
    unitWeightGrams: unitWeightGrams,
    baseOverride: value,
  );
}

class _ActiveCalculation {
  const _ActiveCalculation({
    required this.cacheItem,
    required this.recipeMode,
    required this.totalMassGrams,
    required this.displayTotalMass,
    required this.baseDisplayTotalMass,
    required this.displayUnit,
    required this.ingredients,
    required this.summaryRows,
    required this.baseFlourGrams,
    required this.scaleFactor,
    required this.hydrationPercent,
    required this.hydrationDiagnostic,
    required this.bakedMassGrams,
    required this.prefermentData,
    required this.division,
    required this.yieldMode,
    required this.yieldValue,
    this.existingIngredientResults,
    this.existingRecipeSummary,
  });

  final CalculationCacheItem cacheItem;
  final RecipeMode recipeMode;
  final double totalMassGrams;
  final double displayTotalMass;
  final double baseDisplayTotalMass;
  final String displayUnit;
  final List<RecipeIngredient> ingredients;
  final List<RecipeSummaryRow> summaryRows;
  final double baseFlourGrams;
  final double scaleFactor;
  final double hydrationPercent;
  final HydrationDiagnostic hydrationDiagnostic;
  final double bakedMassGrams;
  final PrefermentData? prefermentData;
  final DoughDivisionResult division;
  final _YieldMode yieldMode;
  final double yieldValue;
  final List<ExistingRecipeIngredientResult>? existingIngredientResults;
  final ExistingRecipeResult? existingRecipeSummary;

  _ActiveCalculation copyWith({
    CalculationCacheItem? cacheItem,
    DoughDivisionResult? division,
    _YieldMode? yieldMode,
    double? yieldValue,
    double? scaleFactor,
    double? displayTotalMass,
    double? bakedMassGrams,
  }) => _ActiveCalculation(
    cacheItem: cacheItem ?? this.cacheItem,
    recipeMode: recipeMode,
    totalMassGrams: totalMassGrams,
    displayTotalMass: displayTotalMass ?? this.displayTotalMass,
    baseDisplayTotalMass: baseDisplayTotalMass,
    displayUnit: displayUnit,
    ingredients: ingredients,
    summaryRows: summaryRows,
    baseFlourGrams: baseFlourGrams,
    scaleFactor: scaleFactor ?? this.scaleFactor,
    hydrationPercent: hydrationPercent,
    hydrationDiagnostic: hydrationDiagnostic,
    bakedMassGrams: bakedMassGrams ?? this.bakedMassGrams,
    prefermentData: prefermentData,
    division: division ?? this.division,
    yieldMode: yieldMode ?? this.yieldMode,
    yieldValue: yieldValue ?? this.yieldValue,
    existingIngredientResults: existingIngredientResults,
    existingRecipeSummary: existingRecipeSummary,
  );
}

class CalculatorPage extends ConsumerStatefulWidget {
  const CalculatorPage({super.key});

  @override
  ConsumerState<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends ConsumerState<CalculatorPage> {
  static const _engine = CalculatorEngine();
  static const _flourOptions = [
    'Harina Blanca (Todo uso)',
    'Harina de Fuerza',
    'Harina Integral',
    'Harina de Centeno',
    'Harina de Espelta',
    'Harina de Avena',
    'Harina de Maíz',
    'Otro',
  ];

  final _mainCustomFlourController = TextEditingController();
  final _secondaryCustomFlourController = TextEditingController();
  final _newIngredientNameController = TextEditingController();
  final _newIngredientAmountController = TextEditingController();
  final _newDensityController = TextEditingController();
  final _newUnitWeightController = TextEditingController();
  final _targetFlourController = TextEditingController();
  final _yieldController = TextEditingController(text: '8');
  final _existingIngredients = <_IngredientDraft>[];
  final _fatPercents = <FatType, double>{
    FatType.butter: 10,
    FatType.margarine: 0,
    FatType.shortening: 0,
  };
  final _selectedFats = <FatType>{FatType.butter};

  _CalculatorMode _mode = _CalculatorMode.fromScratch;
  String _mainFlourSelection = 'Harina Blanca (Todo uso)';
  String _secondaryFlourSelection = 'Harina de Fuerza';
  FlourBlendRatio? _flourBlendRatio;
  double? _mainFlourGrams = 1000;
  double? _saltPercent = 1.8;
  double? _sugarPercent = 8;
  bool _eggsEnabled = false;
  double? _eggsPercent = 10;
  bool _milkEnabled = false;
  double? _milkPercent = 10;
  double? _doughYeastPercent = 3;
  bool _preFermentEnabled = false;
  PreFermentType _preFermentType = PreFermentType.sponge;
  double? _preFermentFlourGrams = 100;
  double? _preFermentHydrationPercent = 65;
  double? _preFermentYeastPercent = 2;
  MeasurementUnit _newUnit = MeasurementUnit.gram;
  VolumeIngredientCategory _newCategory = VolumeIngredientCategory.other;
  bool? _newBaseOverride;
  OutputMassUnit _outputUnit = OutputMassUnit.gram;
  _YieldMode _yieldMode = _YieldMode.byUnit;
  double _yieldValue = 8;
  double? _newIngredientDensity;
  double? _newUnitWeightGrams;
  double? _targetBaseFlourGrams;
  double _recipeScaleMultiplier = 1;
  _ActiveCalculation? _activeCalculation;
  CalculatorDomainException? _calculationError;
  String? _yieldError;
  bool _calculating = false;
  Timer? _cacheUpdateTimer;

  @override
  void dispose() {
    _cacheUpdateTimer?.cancel();
    _mainCustomFlourController.dispose();
    _secondaryCustomFlourController.dispose();
    _newIngredientNameController.dispose();
    _newIngredientAmountController.dispose();
    _newDensityController.dispose();
    _newUnitWeightController.dispose();
    _targetFlourController.dispose();
    _yieldController.dispose();
    super.dispose();
  }

  void _editDraft(VoidCallback update) {
    setState(() {
      update();
      _activeCalculation = null;
      _calculationError = null;
      _yieldError = null;
    });
  }

  double _totalFatPercent() => _selectedFats.fold<double>(
    0,
    (sum, fat) => sum + (_fatPercents[fat] ?? 0),
  );

  double _otherFatsPercent(FatType target) => _selectedFats
      .where((fat) => fat != target)
      .fold<double>(0, (sum, fat) => sum + (_fatPercents[fat] ?? 0));

  double _maxAllowedForFat(FatType target) {
    final remaining = 25.0 - _otherFatsPercent(target);
    if (remaining <= 0) return 0;
    final rounded = (remaining * 10000).round() / 10000;
    return rounded.clamp(0.0, 25.0).toDouble();
  }

  String _formatPercent(double value) {
    final rounded = (value * 100).round() / 100;
    if ((rounded - rounded.roundToDouble()).abs() < 1e-6) {
      return rounded.round().toString();
    }
    return rounded.toStringAsFixed(1);
  }

  String _resolvedFlourName(
    String selection,
    TextEditingController customNameController,
  ) {
    if (selection != 'Otro') return selection;
    final customName = customNameController.text.trim();
    return customName.isEmpty ? 'Otra harina' : customName;
  }

  void _restoreFlourSelection({
    required String? savedName,
    required bool isSecondary,
  }) {
    final defaultSelection = isSecondary
        ? 'Harina de Fuerza'
        : 'Harina Blanca (Todo uso)';
    final controller = isSecondary
        ? _secondaryCustomFlourController
        : _mainCustomFlourController;
    final savedSelection = savedName?.trim();
    if (savedSelection == null ||
        savedSelection.isEmpty ||
        savedSelection == 'Harina principal' ||
        savedSelection == 'Harina secundaria') {
      if (isSecondary) {
        _secondaryFlourSelection = defaultSelection;
      } else {
        _mainFlourSelection = defaultSelection;
      }
      controller.clear();
      return;
    }

    if (_flourOptions.contains(savedSelection)) {
      if (isSecondary) {
        _secondaryFlourSelection = savedSelection;
      } else {
        _mainFlourSelection = savedSelection;
      }
      controller.clear();
      return;
    }
    if (isSecondary) {
      _secondaryFlourSelection = 'Otro';
    } else {
      _mainFlourSelection = 'Otro';
    }
    controller.text = savedSelection;
  }

  BreadCreationInput _creationInput() => BreadCreationInput(
    mainFlourGrams: _mainFlourGrams ?? 0,
    mainFlourName: _flourBlendRatio == null
        ? 'Harina Blanca (Todo uso)'
        : _resolvedFlourName(_mainFlourSelection, _mainCustomFlourController),
    secondaryFlourName: _resolvedFlourName(
      _secondaryFlourSelection,
      _secondaryCustomFlourController,
    ),
    flourBlendRatio: _flourBlendRatio,
    saltPercent: _saltPercent ?? 0,
    sugarPercent: _sugarPercent ?? 0,
    butterPercent: _fatPercents[FatType.butter]!,
    margarinePercent: _fatPercents[FatType.margarine]!,
    shorteningPercent: _fatPercents[FatType.shortening]!,
    eggsEnabled: _eggsEnabled,
    eggsPercent: _eggsPercent,
    milkEnabled: _milkEnabled,
    milkPercent: _milkPercent,
    doughYeastPercent: _doughYeastPercent ?? 0,
    preFerment: _preFermentEnabled
        ? PreFermentInput(
            type: _preFermentType,
            flourGrams: _preFermentFlourGrams ?? 0,
            hydrationPercent: _preFermentHydrationPercent ?? 0,
            yeastPercent: _preFermentYeastPercent ?? 0,
          )
        : null,
  );

  Future<void> _calculate({
    bool persist = true,
    CalculationCacheItem? restoredItem,
  }) async {
    if (_calculating) return;
    setState(() {
      _calculating = true;
      _calculationError = null;
      _activeCalculation = null;
    });

    try {
      _recipeScaleMultiplier = 1;
      _targetBaseFlourGrams = null;
      _targetFlourController.clear();
      final yieldData = _yieldSnapshot();
      late final RecipeMode recipeMode;
      late final double totalMassGrams;
      late final double displayTotalMass;
      late final String displayUnit;
      late final List<RecipeIngredient> recipeIngredients;
      late final List<RecipeSummaryRow> summaryRows;
      late final double baseFlourGrams;
      late final double hydrationPercent;
      late final HydrationDiagnostic hydrationDiagnostic;
      late final double bakedMassGrams;
      PrefermentData? prefermentData;
      List<ExistingRecipeIngredientResult>? existingResults;
      ExistingRecipeResult? existingSummary;
      late final Map<String, Object?> inputs;
      late final Map<String, Object?> results;

      if (_mode == _CalculatorMode.fromScratch) {
        final calculation = _engine.calculateBreadCreation(_creationInput());
        recipeMode = RecipeMode.fromScratch;
        totalMassGrams = calculation.totalDoughGrams;
        displayTotalMass = totalMassGrams;
        displayUnit = 'g';
        recipeIngredients = _creationIngredients(calculation);
        summaryRows = _engine.buildSummaryRows(creationResult: calculation);
        baseFlourGrams =
            calculation.mainFlourGrams +
            calculation.secondaryFlourGrams +
            (calculation.preFerment?.flourGrams ?? 0);
        hydrationPercent = calculation.hydrationPercent;
        hydrationDiagnostic = calculation.hydrationDiagnostic;
        bakedMassGrams = calculation.bakedMassGrams;
        final preferment = calculation.preFerment;
        if (preferment != null) {
          prefermentData = PrefermentData(
            name: _preFermentLabel(preferment.type),
            hydrationPercent: preferment.hydrationPercent,
            ingredientsList: [
              RecipeIngredient(
                name: 'Harina del pre-fermento',
                grams: preferment.flourGrams,
              ),
              RecipeIngredient(
                name: 'Agua del pre-fermento',
                grams: preferment.waterGrams,
              ),
              RecipeIngredient(
                name: 'Levadura del pre-fermento',
                grams: preferment.yeastGrams,
              ),
            ],
          );
        }
        inputs = _creationInputSnapshot(yieldData);
        results = _creationResultSnapshot(
          calculation,
          recipeIngredients,
          prefermentData,
          yieldData,
        );
      } else {
        final calculation = _engine.calculateExistingRecipe(
          ingredients: [
            for (final item in _existingIngredients)
              ExistingRecipeIngredientInput(
                name: item.name,
                amount: item.amount,
                unit: item.unit,
                category: item.category,
                customDensityGramsPerMilliliter: item.density,
                unitWeightGrams: item.unitWeightGrams,
                baseFlourOverride: item.baseOverride,
              ),
          ],
          outputUnit: _outputUnit,
        );
        recipeMode = RecipeMode.existingRecipe;
        totalMassGrams = calculation.totalMassGrams;
        displayTotalMass = calculation.totalMassInOutputUnit;
        displayUnit = _outputUnit.symbol;
        summaryRows = _engine.buildSummaryRows(
          existingRecipeResult: calculation,
        );
        baseFlourGrams = calculation.baseFlourGrams;
        hydrationPercent = calculation.hydrationPercent;
        hydrationDiagnostic = calculation.hydrationClassification;
        bakedMassGrams = calculation.bakedMassGrams;
        existingResults = calculation.ingredients;
        existingSummary = calculation;
        recipeIngredients = [
          for (final item in calculation.ingredients)
            RecipeIngredient(
              name: item.name,
              grams: item.weightGrams,
              originalAmount: item.originalAmount,
              originalUnit: item.originalUnit.symbol,
            ),
        ];
        inputs = _existingInputSnapshot(yieldData);
        results = _existingResultSnapshot(
          calculation,
          recipeIngredients,
          yieldData,
        );
      }

      final division = _calculateDivision(displayTotalMass);
      results['summaryRows'] = summaryRows.map((row) => row.toJson()).toList();
      results['summaryMode'] = recipeMode == RecipeMode.fromScratch
          ? RecipeSummaryMode.creation.name
          : RecipeSummaryMode.existing.name;
      results['scaleFactor'] = 1.0;
      results['baseFlourGrams'] = baseFlourGrams;
      results['hydrationPercent'] = hydrationPercent;
      results['hydrationDiagnostic'] = hydrationDiagnostic.name;
      results['bakedMassGrams'] = bakedMassGrams;
      results['division'] = _divisionSnapshot(
        division,
        _yieldMode,
        _yieldValue,
      );
      final item =
          restoredItem ??
          CalculationCacheItem(
            mode: recipeMode.name,
            inputSnapshotJson: jsonEncode(inputs),
            resultSnapshotJson: jsonEncode(results),
          );
      if (persist) await ref.read(appDatabaseProvider).saveCalculation(item);
      if (!mounted) return;
      setState(() {
        _activeCalculation = _ActiveCalculation(
          cacheItem: item,
          recipeMode: recipeMode,
          totalMassGrams: totalMassGrams,
          displayTotalMass: displayTotalMass,
          baseDisplayTotalMass: displayTotalMass,
          displayUnit: displayUnit,
          ingredients: recipeIngredients,
          summaryRows: summaryRows,
          baseFlourGrams: baseFlourGrams,
          scaleFactor: 1,
          hydrationPercent: hydrationPercent,
          hydrationDiagnostic: hydrationDiagnostic,
          bakedMassGrams: bakedMassGrams,
          prefermentData: prefermentData,
          division: division,
          yieldMode: _yieldMode,
          yieldValue: _yieldValue,
          existingIngredientResults: existingResults,
          existingRecipeSummary: existingSummary,
        );
      });
    } on CalculatorDomainException catch (error) {
      if (mounted) {
        setState(() {
          _calculationError = error;
          _activeCalculation = null;
        });
      }
    } on Exception catch (error) {
      _showMessage('No se pudo guardar el cálculo localmente: $error');
    } finally {
      if (mounted) setState(() => _calculating = false);
    }
  }

  List<RecipeIngredient> _creationIngredients(BreadCreationResult result) {
    final ingredients = <RecipeIngredient>[
      RecipeIngredient(
        name: result.mainFlourName,
        grams: result.mainFlourGrams,
      ),
      if (result.secondaryFlourGrams > 0)
        RecipeIngredient(
          name: result.secondaryFlourName,
          grams: result.secondaryFlourGrams,
        ),
      RecipeIngredient(name: 'Agua', grams: result.mainWaterGrams),
      RecipeIngredient(name: 'Sal', grams: result.saltGrams),
      RecipeIngredient(name: 'Azúcar', grams: result.sugarGrams),
      for (final type in _selectedFats)
        if ((result.fatGrams[type] ?? 0) > 0)
          RecipeIngredient(name: _fatName(type), grams: result.fatGrams[type]!),
      if (result.eggsGrams > 0)
        RecipeIngredient(name: 'Huevo', grams: result.eggsGrams),
      if (result.milkGrams > 0)
        RecipeIngredient(name: 'Leche', grams: result.milkGrams),
      if (result.doughYeastGrams > 0)
        RecipeIngredient(
          name: 'Levadura del amasijo',
          grams: result.doughYeastGrams,
        ),
      if (result.preFerment != null)
        RecipeIngredient(
          name: 'Pre-fermento (${_preFermentLabel(result.preFerment!.type)})',
          grams: result.preFerment!.totalMassGrams,
        ),
    ];
    return ingredients;
  }

  Map<String, Object?> _creationInputSnapshot(
    Map<String, Object?> yieldData,
  ) => {
    'mode': RecipeMode.fromScratch.name,
    'creation': {
      'mainFlourGrams': _mainFlourGrams,
      'mainFlourName': _flourBlendRatio == null
          ? 'Harina Blanca (Todo uso)'
          : _resolvedFlourName(_mainFlourSelection, _mainCustomFlourController),
      'secondaryFlourName': _resolvedFlourName(
        _secondaryFlourSelection,
        _secondaryCustomFlourController,
      ),
      'flourBlendRatio': _flourBlendRatio?.name,
      'saltPercent': _saltPercent,
      'sugarPercent': _sugarPercent,
      'selectedFats': _selectedFats.map((fat) => fat.name).toList(),
      'butterPercent': _fatPercents[FatType.butter],
      'margarinePercent': _fatPercents[FatType.margarine],
      'shorteningPercent': _fatPercents[FatType.shortening],
      'eggsEnabled': _eggsEnabled,
      'eggsPercent': _eggsPercent,
      'milkEnabled': _milkEnabled,
      'milkPercent': _milkPercent,
      'doughYeastPercent': _doughYeastPercent,
      'preFermentEnabled': _preFermentEnabled,
      'preFerment': _preFermentEnabled
          ? {
              'type': _preFermentType.name,
              'flourGrams': _preFermentFlourGrams,
              'hydrationPercent': _preFermentHydrationPercent,
              'yeastPercent': _preFermentYeastPercent,
            }
          : null,
    },
    'yield': yieldData,
  };

  Map<String, Object?> _existingInputSnapshot(Map<String, Object?> yieldData) =>
      {
        'mode': RecipeMode.existingRecipe.name,
        'existing': {
          'outputUnit': _outputUnit.name,
          'ingredients': _existingIngredients
              .map(
                (item) => {
                  'name': item.name,
                  'amount': item.amount,
                  'unit': item.unit.name,
                  'category': item.category.name,
                  'density': item.density,
                  'unitWeightGrams': item.unitWeightGrams,
                  'baseFlourOverride': item.baseOverride,
                },
              )
              .toList(),
          'scaleMultiplier': _recipeScaleMultiplier,
          'targetBaseFlourGrams': _targetBaseFlourGrams,
        },
        'yield': yieldData,
      };

  Map<String, Object?> _creationResultSnapshot(
    BreadCreationResult result,
    List<RecipeIngredient> ingredients,
    PrefermentData? preferment,
    Map<String, Object?> yieldData,
  ) => {
    'totalMassGrams': result.totalDoughGrams,
    'displayTotalMass': result.totalDoughGrams,
    'displayUnit': 'g',
    'mainWaterPercent': result.mainWaterPercent,
    'mainWaterGrams': result.mainWaterGrams,
    'sugarWaterAdjustmentPercent': result.sugarWaterAdjustmentPercent,
    'fatWaterAdjustmentPercent': result.fatWaterAdjustmentPercent,
    'ingredients': ingredients.map((item) => item.toJson()).toList(),
    'preferment': preferment?.toJson(),
    'yield': yieldData,
  };

  Map<String, Object?> _existingResultSnapshot(
    ExistingRecipeResult result,
    List<RecipeIngredient> ingredients,
    Map<String, Object?> yieldData,
  ) => {
    'totalMassGrams': result.totalMassGrams,
    'displayTotalMass': result.totalMassInOutputUnit,
    'displayUnit': result.outputUnit.symbol,
    'baseFlourGrams': result.baseFlourGrams,
    'totalLiquidGrams': result.totalLiquidGrams,
    'hydrationPercent': result.hydrationPercent,
    'hydrationClassification': result.hydrationClassification.name,
    'bakedMassGrams': result.bakedMassGrams,
    'bakedMassInOutputUnit': result.bakedMassInOutputUnit,
    'fallbackWarning': result.fallbackWarning,
    'ingredients': ingredients.map((item) => item.toJson()).toList(),
    'yield': yieldData,
  };

  Map<String, Object?> _yieldSnapshot() => {
    'mode': _yieldMode.name,
    'value': _yieldValue,
    'unit': _mode == _CalculatorMode.fromScratch ? 'g' : _outputUnit.symbol,
  };

  Map<String, Object?> _divisionSnapshot(
    DoughDivisionResult division,
    _YieldMode mode,
    double value,
  ) => {
    'mode': mode.name,
    'value': value,
    'pieceCount': division.pieceCount,
    'massPerPiece': division.massPerPiece,
    'leftoverMass': division.leftoverMass,
  };

  DoughDivisionResult _calculateDivision(double totalMass) {
    if (_yieldMode == _YieldMode.byUnit) {
      if (_yieldValue < 1 || _yieldValue != _yieldValue.roundToDouble()) {
        throw const CalculatorDomainException(
          CalculatorErrorCode.invalidYield,
          'La cantidad de panes debe ser un entero mayor que 0.',
        );
      }
      return _engine.divideByUnits(
        totalMass: totalMass,
        unitCount: _yieldValue.toInt(),
      );
    }
    return _engine.divideByTargetWeight(
      totalMass: totalMass,
      desiredMassPerPiece: _yieldValue,
    );
  }

  Future<void> _changeYieldMode(_YieldMode mode) async {
    final value = mode == _YieldMode.byUnit ? 8.0 : 500.0;
    _yieldController.text = value.toStringAsFixed(0);
    setState(() {
      _yieldMode = mode;
      _yieldValue = value;
      _yieldError = null;
    });
    await _refreshActiveYield();
  }

  Future<void> _changeYieldValue(String raw) async {
    final parsed = double.tryParse(raw.trim().replaceAll(',', '.'));
    if (parsed == null || parsed <= 0 || !parsed.isFinite) {
      setState(() => _yieldError = 'Ingresa un valor mayor que 0.');
      return;
    }
    if (_yieldMode == _YieldMode.byUnit && parsed != parsed.roundToDouble()) {
      setState(() => _yieldError = 'La cantidad de panes debe ser entera.');
      return;
    }
    setState(() {
      _yieldValue = parsed;
      _yieldError = null;
    });
    await _refreshActiveYield();
  }

  Future<void> _refreshActiveYield() async {
    final active = _activeCalculation;
    if (active == null) return;
    try {
      final division = _calculateDivision(active.displayTotalMass);
      final input = Map<String, Object?>.from(
        jsonDecode(active.cacheItem.inputSnapshotJson) as Map,
      );
      final result = Map<String, Object?>.from(
        jsonDecode(active.cacheItem.resultSnapshotJson) as Map,
      );
      final yieldData = _yieldSnapshot();
      input['yield'] = yieldData;
      result['yield'] = yieldData;
      result['division'] = _divisionSnapshot(division, _yieldMode, _yieldValue);
      final updatedItem = CalculationCacheItem(
        id: active.cacheItem.id,
        timestamp: DateTime.now().toUtc(),
        mode: active.cacheItem.mode,
        inputSnapshotJson: jsonEncode(input),
        resultSnapshotJson: jsonEncode(result),
      );
      setState(() {
        _activeCalculation = active.copyWith(
          cacheItem: updatedItem,
          division: division,
          yieldMode: _yieldMode,
          yieldValue: _yieldValue,
        );
      });
      _cacheUpdateTimer?.cancel();
      _cacheUpdateTimer = Timer(const Duration(milliseconds: 350), () async {
        try {
          await ref.read(appDatabaseProvider).saveCalculation(updatedItem);
        } on Exception catch (error) {
          _showMessage('No se pudo actualizar el cálculo reciente: $error');
        }
      });
    } on CalculatorDomainException catch (error) {
      setState(() => _yieldError = error.message);
    }
  }

  Future<void> _restoreCalculation(CalculationCacheItem item) async {
    try {
      final snapshot = Map<String, Object?>.from(
        jsonDecode(item.inputSnapshotJson) as Map,
      );
      final yieldData = snapshot['yield'] is Map
          ? Map<String, Object?>.from(snapshot['yield']! as Map)
          : const <String, Object?>{};
      final yieldMode = yieldData['mode'] == _YieldMode.byWeight.name
          ? _YieldMode.byWeight
          : _YieldMode.byUnit;
      final yieldValue =
          (yieldData['value'] as num?)?.toDouble() ??
          (yieldMode == _YieldMode.byUnit ? 8 : 500);
      final creationData = snapshot['creation'];
      final existingData = snapshot['existing'];
      var isLegacySnapshot = false;

      if (creationData is Map) {
        final data = Map<String, Object?>.from(creationData);
        setState(() {
          _mode = _CalculatorMode.fromScratch;
          _mainFlourGrams = (data['mainFlourGrams'] as num?)?.toDouble();
          _restoreFlourSelection(
            savedName: data['mainFlourName'] as String?,
            isSecondary: false,
          );
          _restoreFlourSelection(
            savedName: data['secondaryFlourName'] as String?,
            isSecondary: true,
          );
          _flourBlendRatio = data['flourBlendRatio'] == null
              ? null
              : FlourBlendRatio.values.byName(
                  data['flourBlendRatio']! as String,
                );
          _saltPercent = (data['saltPercent'] as num?)?.toDouble();
          _sugarPercent = (data['sugarPercent'] as num?)?.toDouble();
          _selectedFats
            ..clear()
            ..addAll(
              (data['selectedFats'] as List<Object?>? ?? const []).map(
                (item) => FatType.values.byName(item! as String),
              ),
            );
          for (final fat in FatType.values) {
            _fatPercents[fat] = _selectedFats.contains(fat)
                ? ((data['${fat.name}Percent'] as num?)?.toDouble() ?? 0)
                : 0;
          }
          _eggsEnabled = data['eggsEnabled'] as bool? ?? false;
          _eggsPercent = (data['eggsPercent'] as num?)?.toDouble();
          _milkEnabled = data['milkEnabled'] as bool? ?? false;
          _milkPercent = (data['milkPercent'] as num?)?.toDouble();
          _doughYeastPercent = (data['doughYeastPercent'] as num?)?.toDouble();
          final preferment = data['preFerment'];
          _preFermentEnabled = data['preFermentEnabled'] as bool? ?? false;
          if (preferment is Map) {
            final pre = Map<String, Object?>.from(preferment);
            _preFermentType = PreFermentType.values.byName(
              pre['type']! as String,
            );
            _preFermentFlourGrams = (pre['flourGrams'] as num?)?.toDouble();
            _preFermentHydrationPercent = (pre['hydrationPercent'] as num?)
                ?.toDouble();
            _preFermentYeastPercent = (pre['yeastPercent'] as num?)?.toDouble();
          }
          _yieldMode = yieldMode;
          _yieldValue = yieldValue;
          _yieldController.text = _yieldText(yieldValue);
          _activeCalculation = null;
          _calculationError = null;
        });
      } else if (existingData is Map) {
        final data = Map<String, Object?>.from(existingData);
        final entries = data['ingredients'] as List<Object?>? ?? const [];
        setState(() {
          _mode = _CalculatorMode.existingRecipe;
          _existingIngredients
            ..clear()
            ..addAll(
              entries.map((raw) {
                final item = Map<String, Object?>.from(raw! as Map);
                return _IngredientDraft(
                  name: item['name']! as String,
                  amount: (item['amount']! as num).toDouble(),
                  unit: MeasurementUnit.values.byName(item['unit']! as String),
                  category: VolumeIngredientCategory.values.byName(
                    item['category']! as String,
                  ),
                  density: (item['density'] as num?)?.toDouble(),
                  unitWeightGrams: (item['unitWeightGrams'] as num?)
                      ?.toDouble(),
                  baseOverride: item['baseFlourOverride'] as bool?,
                );
              }),
            );
          _recipeScaleMultiplier =
              (data['scaleMultiplier'] as num?)?.toDouble() ?? 1;
          _targetBaseFlourGrams = (data['targetBaseFlourGrams'] as num?)
              ?.toDouble();
          _targetFlourController.text =
              _targetBaseFlourGrams?.toString() ?? '';
          _outputUnit = OutputMassUnit.values.byName(
            data['outputUnit']! as String,
          );
          _yieldMode = yieldMode;
          _yieldValue = yieldValue;
          _yieldController.text = _yieldText(yieldValue);
          _activeCalculation = null;
          _calculationError = null;
        });
      } else {
        isLegacySnapshot = true;
        final legacyRows = snapshot.entries
            .where((entry) => entry.value is num)
            .toList();
        if (legacyRows.isEmpty) {
          throw const FormatException(
            'El cálculo no contiene datos restaurables.',
          );
        }
        setState(() {
          _mode = _CalculatorMode.existingRecipe;
          _existingIngredients
            ..clear()
            ..addAll(
              legacyRows.map(
                (entry) => _IngredientDraft(
                  name: entry.key,
                  amount: (entry.value! as num).toDouble(),
                  unit: MeasurementUnit.gram,
                  category: VolumeIngredientCategory.other,
                  baseOverride:
                      entry.key.toLowerCase().contains('harina') ||
                      entry.key.toLowerCase().contains('flour'),
                ),
              ),
            );
          _outputUnit = OutputMassUnit.gram;
          _yieldMode = yieldMode;
          _yieldValue = yieldValue;
          _yieldController.text = _yieldText(yieldValue);
          _activeCalculation = null;
          _calculationError = null;
        });
      }
      await _calculate(
        persist: isLegacySnapshot,
        restoredItem: isLegacySnapshot ? null : item,
      );
    } on Exception catch (error) {
      _showMessage('No se pudo restaurar el cálculo: $error');
    }
  }

  String _yieldText(double value) => value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toString();

  Future<void> _openRecentCalculations() async {
    try {
      final recent = await ref
          .read(appDatabaseProvider)
          .watchRecentCalculations()
          .first;
      if (!mounted) return;
      final selected = await showModalBottomSheet<CalculationCacheItem>(
        context: context,
        isScrollControlled: true,
        builder: (context) => _RecentCalculationsSheet(items: recent),
      );
      if (selected != null && mounted) await _restoreCalculation(selected);
    } on Exception catch (error) {
      _showMessage('No se pudo abrir el historial: $error');
    }
  }

  Future<void> _saveDecision(bool save) async {
    final active = _activeCalculation;
    if (active == null) return;
    if (!save) {
      _resetDraft();
      return;
    }
    try {
      await ref.read(appDatabaseProvider).saveCalculation(active.cacheItem);
    } on Exception catch (error) {
      _showMessage('No se pudo guardar el cálculo antes de registrarlo: $error');
      return;
    }
    if (!mounted) return;
    await context.push('/calculator/save/${active.cacheItem.id}');
  }

  void _resetDraft() {
    _mainCustomFlourController.clear();
    _secondaryCustomFlourController.clear();
    _newIngredientNameController.clear();
    _newIngredientAmountController.clear();
    _newDensityController.clear();
    _newUnitWeightController.clear();
    _targetFlourController.clear();
    _yieldController.clear();
    setState(() {
      _mode = _CalculatorMode.fromScratch;
      _mainFlourSelection = 'Harina Blanca (Todo uso)';
      _secondaryFlourSelection = 'Harina de Fuerza';
      _flourBlendRatio = null;
      _mainFlourGrams = null;
      _saltPercent = null;
      _sugarPercent = null;
      _selectedFats.clear();
      for (final fat in FatType.values) {
        _fatPercents[fat] = 0;
      }
      _eggsEnabled = false;
      _eggsPercent = null;
      _milkEnabled = false;
      _milkPercent = null;
      _doughYeastPercent = null;
      _preFermentEnabled = false;
      _preFermentType = PreFermentType.sponge;
      _preFermentFlourGrams = null;
      _preFermentHydrationPercent = null;
      _preFermentYeastPercent = null;
      _existingIngredients.clear();
      _newUnit = MeasurementUnit.gram;
      _newCategory = VolumeIngredientCategory.other;
      _newIngredientDensity = null;
      _newUnitWeightGrams = null;
      _newBaseOverride = null;
      _recipeScaleMultiplier = 1;
      _targetBaseFlourGrams = null;
      _outputUnit = OutputMassUnit.gram;
      _yieldMode = _YieldMode.byUnit;
      _yieldValue = 8;
      _activeCalculation = null;
      _calculationError = null;
      _yieldError = null;
    });
  }

  void _addExistingIngredient() {
    final name = _newIngredientNameController.text.trim();
    final amount = double.tryParse(
      _newIngredientAmountController.text.trim().replaceAll(',', '.'),
    );
    if (name.isEmpty || amount == null || !amount.isFinite || amount < 0) {
      _showMessage('Ingresa el nombre y una cantidad válida.');
      return;
    }
    final isVolume = _isVolumeUnit(_newUnit);
    if (isVolume &&
        _newCategory == VolumeIngredientCategory.other &&
        (_newIngredientDensity == null ||
            !_newIngredientDensity!.isFinite ||
            _newIngredientDensity! <= 0)) {
      _showMessage('Indica la densidad del ingrediente en g/ml.');
      return;
    }
    if (_newUnit == MeasurementUnit.unit &&
        (_newUnitWeightGrams == null ||
            !_newUnitWeightGrams!.isFinite ||
            _newUnitWeightGrams! <= 0)) {
      _showMessage('Indica un peso por unidad válido en gramos.');
      return;
    }
    _editDraft(() {
      _existingIngredients.add(
        _IngredientDraft(
          name: name,
          amount: amount,
          unit: _newUnit,
          category: _newCategory,
          density: _newIngredientDensity,
          unitWeightGrams: _newUnitWeightGrams,
          baseOverride: _newBaseOverride,
        ),
      );
      _newIngredientNameController.clear();
      _newIngredientAmountController.clear();
      _newDensityController.clear();
      _newUnitWeightController.clear();
      _newIngredientDensity = null;
      _newUnitWeightGrams = null;
      _newBaseOverride = null;
    });
  }

  void _onNewIngredientNameChanged(String value) {
    final detectedCategory = _detectVolumeCategory(value);
    final suggestedWeight = _unitWeightForName(value);
    _editDraft(() {
      _newCategory = detectedCategory ?? VolumeIngredientCategory.other;
      _newBaseOverride = null;
      if (_newUnit == MeasurementUnit.unit) {
        _newUnitWeightGrams = suggestedWeight;
        _newUnitWeightController.text = suggestedWeight?.toString() ?? '';
      }
    });
  }

  void _onUnitWeightChanged(String value) {
    _editDraft(() {
      _newUnitWeightGrams = double.tryParse(
        value.trim().replaceAll(',', '.'),
      );
    });
  }

  void _changeRecipeScale(double multiplier) {
    _targetFlourController.clear();
    _targetBaseFlourGrams = null;
    _applyScaleFactor(multiplier);
  }

  void _changeTargetBaseFlour(String value) {
    final parsed = double.tryParse(value.trim().replaceAll(',', '.'));
    if (value.trim().isNotEmpty &&
        (parsed == null || !parsed.isFinite || parsed <= 0)) {
      return;
    }
    final active = _activeCalculation;
    if (active == null) return;
    _targetBaseFlourGrams = parsed;
    _applyScaleFactor(parsed == null ? 1 : parsed / active.baseFlourGrams);
  }

  void _applyScaleFactor(double factor) {
    final active = _activeCalculation;
    if (active == null || !factor.isFinite || factor <= 0) return;
    try {
      final displayMass = _engine.scaleMass(
        active.baseDisplayTotalMass,
        factor,
      );
      final division = _calculateDivision(displayMass);
      final result = Map<String, Object?>.from(
        jsonDecode(active.cacheItem.resultSnapshotJson) as Map,
      )..['scaleFactor'] = factor;
      final cacheItem = CalculationCacheItem(
        id: active.cacheItem.id,
        timestamp: active.cacheItem.timestamp,
        mode: active.cacheItem.mode,
        inputSnapshotJson: active.cacheItem.inputSnapshotJson,
        resultSnapshotJson: jsonEncode(result),
      );
      setState(() {
        _recipeScaleMultiplier = factor;
        _activeCalculation = active.copyWith(
          cacheItem: cacheItem,
          division: division,
          scaleFactor: factor,
          displayTotalMass: displayMass,
          bakedMassGrams: _engine.scaleMass(active.bakedMassGrams, factor),
        );
        _calculationError = null;
      });
      unawaited(_persistScaledCalculation(cacheItem));
    } on CalculatorDomainException catch (error) {
      setState(() => _calculationError = error);
    }
  }

  Future<void> _persistScaledCalculation(CalculationCacheItem item) async {
    try {
      await ref.read(appDatabaseProvider).saveCalculation(item);
    } on Exception catch (error) {
      _showMessage('No se pudo guardar el escalado del cálculo: $error');
    }
  }

  double? _newIngredientPreviewGrams() {
    final amount = double.tryParse(
      _newIngredientAmountController.text.trim().replaceAll(',', '.'),
    );
    if (amount == null || !amount.isFinite || amount < 0) return null;
    try {
      return _engine.ingredientWeightGrams(
        ExistingRecipeIngredientInput(
          name: _newIngredientNameController.text.trim(),
          amount: amount,
          unit: _newUnit,
          category: _newCategory,
          customDensityGramsPerMilliliter: _newIngredientDensity,
          unitWeightGrams: _newUnitWeightGrams,
        ),
      );
    } on CalculatorDomainException {
      return null;
    }
  }

  double? _unitWeightForName(String name) {
    final words = _ingredientWords(name);
    if (words.contains('huevo') || words.contains('huevos')) return 50;
    if (words.contains('yema') || words.contains('yemas')) return 18;
    if (words.contains('clara') || words.contains('claras')) return 32;
    return null;
  }

  VolumeIngredientCategory? _detectVolumeCategory(String name) {
    final words = _ingredientWords(name);
    if (words.contains('agua') || words.contains('leche')) {
      return VolumeIngredientCategory.liquid;
    }
    if (words.contains('mantequilla') ||
        words.contains('aceite') ||
        words.contains('manteca')) {
      return VolumeIngredientCategory.fat;
    }
    if (words.contains('sal')) return VolumeIngredientCategory.salt;
    if (words.contains('levadura')) return VolumeIngredientCategory.yeast;
    if (words.contains('azucar')) return VolumeIngredientCategory.sugar;
    if (words.contains('harina')) return VolumeIngredientCategory.flour;
    return null;
  }

  bool _canBeBaseFlour(String name, VolumeIngredientCategory category) {
    if (category != VolumeIngredientCategory.flour &&
        category != VolumeIngredientCategory.other) {
      return false;
    }
    final words = _ingredientWords(name);
    const excludedNames = [
      'agua',
      'leche',
      'mantequilla',
      'aceite',
      'manteca',
      'sal',
      'azucar',
      'levadura',
      'huevo',
      'huevos',
      'yema',
      'yemas',
      'clara',
      'claras',
    ];
    return !excludedNames.any(words.contains);
  }

  Set<String> _ingredientWords(String name) => _normalizeIngredientName(
    name,
  ).split(RegExp(r'[^a-z0-9]+')).toSet();

  String _normalizeIngredientName(String name) => name
      .toLowerCase()
      .replaceAll(RegExp(r'[áàä]'), 'a')
      .replaceAll(RegExp(r'[éèë]'), 'e')
      .replaceAll(RegExp(r'[íìï]'), 'i')
      .replaceAll(RegExp(r'[óòö]'), 'o')
      .replaceAll(RegExp(r'[úùü]'), 'u');

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Calculadora'),
      actions: [
        IconButton(
          tooltip: 'Cálculos recientes',
          onPressed: _openRecentCalculations,
          icon: const Icon(Icons.history),
        ),
      ],
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            SegmentedButton<_CalculatorMode>(
              segments: const [
                ButtonSegment(
                  value: _CalculatorMode.fromScratch,
                  icon: Icon(Icons.add_circle_outline),
                  label: Text(
                    'Creación de pan de cero',
                    textAlign: TextAlign.center,
                  ),
                ),
                ButtonSegment(
                  value: _CalculatorMode.existingRecipe,
                  icon: Icon(Icons.menu_book_outlined),
                  label: Text('Agregar receta', textAlign: TextAlign.center),
                ),
              ],
              selected: {_mode},
              onSelectionChanged: (selection) =>
                  _editDraft(() => _mode = selection.first),
            ),
            const SizedBox(height: 20),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: KeyedSubtree(
                key: ValueKey(_mode),
                child: _mode == _CalculatorMode.fromScratch
                    ? _buildCreationForm()
                    : _buildExistingRecipeForm(),
              ),
            ),
            if (_calculationError case final error?)
              _DomainErrorBanner(error: error),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton.icon(
                onPressed: _calculating ? null : () => _calculate(),
                icon: _calculating
                    ? SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      )
                    : const Icon(Icons.calculate_outlined),
                label: Text(_calculating ? 'Calculando…' : 'Calcular'),
              ),
            ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              switchInCurve: Curves.easeOutCubic,
              child: _activeCalculation == null
                  ? const SizedBox.shrink()
                  : Padding(
                      key: ValueKey(_activeCalculation!.cacheItem.id),
                      padding: const EdgeInsets.only(top: 24),
                      child: _buildResultPanel(_activeCalculation!),
                    ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _buildCreationForm() {
    BreadCreationResult? preview;
    CalculatorDomainException? previewError;
    try {
      preview = _engine.calculateBreadCreation(_creationInput());
    } on CalculatorDomainException catch (error) {
      previewError = error;
    }

    final colors = AppTheme.colorsOf(context);
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionCard(
          title: 'Harina y mezcla',
          subtitle: 'Define la base del 100% en gramos',
          children: [
            _SliderNumberField(
              label: _flourBlendRatio == null
                  ? 'Peso de la harina'
                  : 'Total de harina (g)',
              value: _mainFlourGrams,
              min: 0.1,
              max: 10000,
              divisions: 1000,
              decimals: 1,
              suffix: 'g',
              onEditing: () => _editDraft(() {}),
              onChanged: (value) => _editDraft(() => _mainFlourGrams = value),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              key: ValueKey(_flourBlendRatio),
              initialValue: _flourBlendRatio?.name ?? 'single',
              decoration: const InputDecoration(labelText: 'Mezcla de harinas'),
              items: const [
                DropdownMenuItem(
                  value: 'single',
                  child: Text('Una harina (100%)'),
                ),
                DropdownMenuItem(
                  value: 'primary70Secondary30',
                  child: Text('Dos harinas (70/30)'),
                ),
                DropdownMenuItem(
                  value: 'primary60Secondary40',
                  child: Text('Dos harinas (60/40)'),
                ),
              ],
              onChanged: (value) => _editDraft(() {
                _flourBlendRatio = value == null || value == 'single'
                    ? null
                    : FlourBlendRatio.values.byName(value);
              }),
            ),
            if (_flourBlendRatio == null)
              _readOnlyFlourCard()
            else ...[
              const SizedBox(height: 16),
              _buildFlourSelector(isSecondary: false),
              const SizedBox(height: 12),
              _buildFlourSelector(isSecondary: true),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: colors.softWash,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.border),
                ),
                child: Column(
                  children: [
                    _FlourBlendRow(
                      label:
                          'Harina principal '
                          '(${(_flourBlendRatio!.primaryShare * 100).toStringAsFixed(0)}%)',
                      grams: preview?.mainFlourGrams,
                    ),
                    const SizedBox(height: 8),
                    _FlourBlendRow(
                      label:
                          'Harina secundaria '
                          '(${(_flourBlendRatio!.secondaryShare * 100).toStringAsFixed(0)}%)',
                      grams: preview?.secondaryFlourGrams,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 20),
        _SectionCard(
          title: 'Ingredientes panaderos',
          subtitle: 'Porcentajes respecto al total de harina',
          children: [
            _SliderNumberField(
              label: 'Sal',
              value: _saltPercent,
              min: 1.5,
              max: 2,
              divisions: 10,
              decimals: 2,
              suffix: '%',
              onEditing: () => _editDraft(() {}),
              onChanged: (value) => _editDraft(() => _saltPercent = value),
            ),
            const SizedBox(height: 8),
            _SliderNumberField(
              label: 'Azúcar',
              value: _sugarPercent,
              min: 8,
              max: 15,
              divisions: 70,
              suffix: '%',
              onEditing: () => _editDraft(() {}),
              onChanged: (value) => _editDraft(() => _sugarPercent = value),
            ),
            const Divider(),
            Text('Grasas (combinables)', style: textTheme.titleMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final fat in FatType.values)
                  FilterChip(
                    label: Text(_fatName(fat)),
                    selected: _selectedFats.contains(fat),
                    onSelected: (selected) => _editDraft(() {
                      if (selected) {
                        _selectedFats.add(fat);
                        final maxAllowed = _maxAllowedForFat(fat);
                        _fatPercents[fat] = (_fatPercents[fat] ?? 0)
                            .clamp(0.0, maxAllowed)
                            .toDouble();
                      } else {
                        _selectedFats.remove(fat);
                        _fatPercents[fat] = 0;
                      }
                    }),
                  ),
              ],
            ),
            if (_selectedFats.isNotEmpty) const SizedBox(height: 16),
            for (final fat in FatType.values)
              if (_selectedFats.contains(fat))
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: () {
                    final maxAllowed = _maxAllowedForFat(fat);
                    return _SliderNumberField(
                      label: _fatName(fat),
                      value: _fatPercents[fat],
                      min: 0,
                      max: 25,
                      maxAllowed: maxAllowed,
                      helperText: _selectedFats.length > 1
                          ? 'Máximo disponible: ${_formatPercent(maxAllowed)}% '
                                '(límite combinado: 25%)'
                          : null,
                      divisions: 50,
                      suffix: '%',
                      onEditing: () => _editDraft(() {}),
                      onChanged: (value) => _editDraft(() {
                        final limit = _maxAllowedForFat(fat);
                        _fatPercents[fat] = value.clamp(0.0, limit).toDouble();
                      }),
                    );
                  }(),
                ),
            Builder(
              builder: (context) {
                final totalFat = _totalFatPercent();
                final remainingFat = (25.0 - totalFat)
                    .clamp(0.0, 25.0)
                    .toDouble();
                final belowMin = totalFat < 10 - 1e-9;
                final aboveMax = totalFat > 25 + 1e-9;
                final errorColor = Theme.of(context).colorScheme.error;
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colors.softWash,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: (belowMin || aboveMax)
                          ? errorColor.withValues(alpha: 0.45)
                          : colors.border,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Grasa total: ${_formatPercent(totalFat)}% '
                        '(rango permitido: 10–25% · disponible: '
                        '${_formatPercent(remainingFat)}%)',
                        style: AppTheme.tabularNumber(textTheme.labelMedium)
                            .copyWith(color: aboveMax ? errorColor : null),
                      ),
                      if (belowMin)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            _selectedFats.isEmpty
                                ? 'Selecciona al menos una grasa hasta sumar entre 10% y 25%.'
                                : 'Falta ${_formatPercent(10 - totalFat)}% para alcanzar el mínimo de 10%.',
                            style: textTheme.bodySmall?.copyWith(
                              color: errorColor,
                            ),
                          ),
                        ),
                      if (aboveMax)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            'La suma de grasas no puede superar el 25%.',
                            style: textTheme.bodySmall?.copyWith(
                              color: errorColor,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
            if (_selectedFats.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Propiedades de las grasas', style: textTheme.titleSmall),
                    const SizedBox(height: 4),
                    for (final fat in FatType.values)
                      if (_selectedFats.contains(fat))
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            '${_fatName(fat)}: '
                            '${fatAttributeMatrix[fat]!.flavor} | '
                            '${fatAttributeMatrix[fat]!.moisture} | '
                            '${fatAttributeMatrix[fat]!.emulsion}',
                            style: textTheme.bodySmall,
                          ),
                        ),
                  ],
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 20),
        _SectionCard(
          title: 'Líquidos opcionales y fermentación',
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Agregar huevo'),
              value: _eggsEnabled,
              onChanged: (enabled) => _editDraft(() => _eggsEnabled = enabled),
            ),
            if (_eggsEnabled) ...[
              const SizedBox(height: 8),
              _SliderNumberField(
                label: 'Huevo',
                value: _eggsPercent,
                min: 10,
                max: 20,
                divisions: 100,
                suffix: '%',
                onEditing: () => _editDraft(() {}),
                onChanged: (value) => _editDraft(() => _eggsPercent = value),
              ),
            ],
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Agregar leche'),
              value: _milkEnabled,
              onChanged: (enabled) => _editDraft(() => _milkEnabled = enabled),
            ),
            if (_milkEnabled) ...[
              const SizedBox(height: 8),
              _SliderNumberField(
                label: 'Leche',
                value: _milkPercent,
                min: 10,
                max: 20,
                divisions: 100,
                suffix: '%',
                onEditing: () => _editDraft(() {}),
                onChanged: (value) => _editDraft(() => _milkPercent = value),
              ),
            ],
            const Divider(),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              shape: const Border(),
              collapsedShape: const Border(),
              title: const Text('Pre-fermento'),
              subtitle: Text(
                _preFermentEnabled
                    ? _preFermentLabel(_preFermentType)
                    : 'Opcional',
                style: textTheme.bodySmall,
              ),
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Usar pre-fermento'),
                  value: _preFermentEnabled,
                  onChanged: (enabled) =>
                      _editDraft(() => _preFermentEnabled = enabled),
                ),
                if (_preFermentEnabled) ...[
                  const SizedBox(height: 8),
                  DropdownButtonFormField<PreFermentType>(
                    initialValue: _preFermentType,
                    decoration: const InputDecoration(labelText: 'Tipo'),
                    items: [
                      for (final type in PreFermentType.values)
                        DropdownMenuItem(
                          value: type,
                          child: Text(_preFermentLabel(type)),
                        ),
                    ],
                    onChanged: (type) {
                      if (type == null) return;
                      _editDraft(() {
                        _preFermentType = type;
                        _preFermentHydrationPercent = switch (type) {
                          PreFermentType.sponge => 65,
                          PreFermentType.biga => 50,
                          PreFermentType.poolish => 100,
                        };
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  _SliderNumberField(
                    label: 'Harina del pre-fermento',
                    value: _preFermentFlourGrams,
                    min: 0.1,
                    max: 5000,
                    divisions: 500,
                    decimals: 1,
                    suffix: 'g',
                    onEditing: () => _editDraft(() {}),
                    onChanged: (value) =>
                        _editDraft(() => _preFermentFlourGrams = value),
                  ),
                  if (_preFermentType == PreFermentType.sponge)
                    _SliderNumberField(
                      label: 'Hidratación (masa esponja)',
                      value: _preFermentHydrationPercent,
                      min: 60,
                      max: 70,
                      divisions: 100,
                      suffix: '%',
                      onEditing: () => _editDraft(() {}),
                      onChanged: (value) =>
                          _editDraft(() => _preFermentHydrationPercent = value),
                    )
                  else
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Hidratación fija'),
                      trailing: Text(
                        '${_preFermentType == PreFermentType.biga ? 50 : 100}%',
                        style: AppTheme.tabularNumber(textTheme.titleSmall),
                      ),
                    ),
                  _SliderNumberField(
                    label: 'Levadura del pre-fermento',
                    value: _preFermentYeastPercent,
                    min: 0.5,
                    max: 6,
                    divisions: 110,
                    suffix: '%',
                    onEditing: () => _editDraft(() {}),
                    onChanged: (value) =>
                        _editDraft(() => _preFermentYeastPercent = value),
                  ),
                ],
              ],
            ),
            if (!_preFermentEnabled) ...[
              const SizedBox(height: 8),
              _SliderNumberField(
                label: 'Levadura del amasijo',
                value: _doughYeastPercent,
                min: 3,
                max: 5,
                divisions: 20,
                suffix: '%',
                onEditing: () => _editDraft(() {}),
                onChanged: (value) => _editDraft(() => _doughYeastPercent = value),
              ),
            ],
          ],
        ),
        const SizedBox(height: 20),
        _SectionCard(
          title: 'Hidratación calculada',
          children: [
            TextFormField(
              key: ValueKey(
                'water-${preview?.mainWaterGrams}-${previewError?.code}',
              ),
              initialValue: preview == null
                  ? ''
                  : '${preview.mainWaterGrams.toStringAsFixed(1)} g',
              readOnly: true,
              style: AppTheme.tabularNumber(textTheme.titleMedium),
              decoration: InputDecoration(
                labelText: 'Agua principal calculada',
                helperText: preview == null
                    ? 'Se calcula con los ingredientes y la hidratación del pre-fermento.'
                    : 'Hidratación principal ${preview.mainWaterPercent.toStringAsFixed(2)}%',
                suffixIcon: Icon(Icons.water_drop_outlined, color: colors.wheatGold),
              ),
            ),
            if (previewError?.code == CalculatorErrorCode.negativeMainWater)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: _DomainErrorBanner(error: previewError!),
              ),
          ],
        ),
      ],
    );
  }

  Widget _readOnlyFlourCard() {
    final colors = AppTheme.colorsOf(context);
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: colors.softWash,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: const Row(
        children: [
          Icon(Icons.grain, size: 20),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Harina Blanca (Todo uso)',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Text('100%'),
        ],
      ),
    );
  }

  Widget _buildFlourSelector({required bool isSecondary}) {
    final selection = isSecondary
        ? _secondaryFlourSelection
        : _mainFlourSelection;
    final controller = isSecondary
        ? _secondaryCustomFlourController
        : _mainCustomFlourController;
    final label = isSecondary ? 'Harina 2' : 'Harina 1';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<String>(
          key: ValueKey('$label-$selection'),
          initialValue: selection,
          decoration: InputDecoration(labelText: label),
          items: [
            for (final option in _flourOptions)
              DropdownMenuItem(value: option, child: Text(option)),
          ],
          onChanged: (value) {
            if (value == null) return;
            _editDraft(() {
              if (isSecondary) {
                _secondaryFlourSelection = value;
              } else {
                _mainFlourSelection = value;
              }
            });
          },
        ),
        if (selection == 'Otro') ...[
          const SizedBox(height: 10),
          TextFormField(
            controller: controller,
            decoration: InputDecoration(
              labelText: 'Nombre personalizado de $label',
            ),
            onChanged: (_) => _editDraft(() {}),
          ),
        ],
      ],
    );
  }

  Widget _buildExistingRecipeForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionCard(
          title: 'Ingredientes de la receta',
          subtitle: 'Calcula porcentajes panaderos desde tus unidades habituales',
          children: [
            if (_existingIngredients.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  'Agrega ingredientes para calcular sus porcentajes panaderos.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            for (var index = 0; index < _existingIngredients.length; index++)
              Padding(
                padding: EdgeInsets.only(
                  bottom: index == _existingIngredients.length - 1 ? 0 : 12,
                ),
                child: _buildExistingIngredientCard(index),
              ),
          ],
        ),
        const SizedBox(height: 20),
        _buildNewIngredientRow(),
        const SizedBox(height: 20),
        _SectionCard(
          title: 'Formato de salida',
          children: [
            DropdownButtonFormField<OutputMassUnit>(
              initialValue: _outputUnit,
              decoration: const InputDecoration(labelText: 'Unidad de salida'),
              items: [
                for (final unit in OutputMassUnit.values)
                  DropdownMenuItem(value: unit, child: Text(unit.symbol)),
              ],
              onChanged: (unit) {
                if (unit != null) {
                  _editDraft(() => _outputUnit = unit);
                }
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildExistingIngredientCard(int index) {
    final item = _existingIngredients[index];
    final active = _activeCalculation;
    final rowResult =
        active?.recipeMode == RecipeMode.existingRecipe &&
            (active?.existingIngredientResults?.length ?? 0) > index
        ? active!.existingIngredientResults![index]
        : null;
    final autoBase = _engine.detectsBaseFlourName(item.name);
    final isBase = item.baseOverride ?? autoBase;
    final isCalculatedBase = rowResult?.isBaseFlour ?? isBase;
    final canBeBase = _canBeBaseFlour(item.name, item.category);
    final colors = AppTheme.colorsOf(context);
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(item.name, style: textTheme.titleMedium)),
              IconButton(
                tooltip: 'Quitar ingrediente',
                onPressed: () =>
                    _editDraft(() => _existingIngredients.removeAt(index)),
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${_yieldText(item.amount)} ${item.unit.symbol}'
                  '${rowResult == null ? '' : '  →  ${rowResult.weightGrams.toStringAsFixed(1)} g'}',
                  style: AppTheme.tabularNumber(textTheme.bodyMedium),
                ),
              ),
              if (canBeBase)
                isCalculatedBase
                    ? const Chip(label: Text('Base 100%'))
                    : FilterChip(
                        label: const Text('Marcar como harina'),
                        selected: false,
                        onSelected: (selected) {
                          if (selected) {
                            _editDraft(
                              () => _existingIngredients[index] =
                                  item.withBaseOverride(true),
                            );
                          }
                        },
                      ),
            ],
          ),
          if (rowResult != null) ...[
            const SizedBox(height: 6),
            Text(
              '${rowResult.bakerPercent.toStringAsFixed(2)}% panadero',
              style: AppTheme.tabularNumber(textTheme.bodySmall),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNewIngredientRow() {
    final name = _newIngredientNameController.text.trim();
    final autoBase = _engine.detectsBaseFlourName(name);
    final isBase = _newBaseOverride ?? autoBase;
    final canBeBase = _canBeBaseFlour(name, _newCategory);
    final needsCustomDensity =
        _isVolumeUnit(_newUnit) &&
        _newCategory == VolumeIngredientCategory.other;
    return _SectionCard(
      title: 'Nuevo ingrediente',
      children: [
        TextField(
          controller: _newIngredientNameController,
          decoration: const InputDecoration(labelText: 'Nombre'),
          onChanged: _onNewIngredientNameChanged,
        ),
        if (name.isNotEmpty && canBeBase) ...[
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: isBase
                ? const Chip(label: Text('Base 100%'))
                : FilterChip(
                    label: const Text('Marcar como harina'),
                    selected: false,
                    onSelected: (selected) {
                      if (selected) {
                        _editDraft(() => _newBaseOverride = true);
                      }
                    },
                  ),
          ),
        ],
        const SizedBox(height: 12),
        TextField(
          controller: _newIngredientAmountController,
          decoration: const InputDecoration(labelText: 'Cantidad'),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
          ],
          onChanged: (_) => _editDraft(() {}),
        ),
        if (_newIngredientPreviewGrams() case final preview?) ...[
          const SizedBox(height: 4),
          Text(
            '≈ ${preview.toStringAsFixed(1)} g',
            style: AppTheme.tabularNumber(Theme.of(context).textTheme.bodySmall),
          ),
        ],
        const SizedBox(height: 12),
        DropdownButtonFormField<MeasurementUnit>(
          initialValue: _newUnit,
          decoration: const InputDecoration(labelText: 'Unidad original'),
          items: [
            for (final unit in MeasurementUnit.values)
              DropdownMenuItem(value: unit, child: Text(unit.symbol)),
          ],
          onChanged: (unit) {
            if (unit != null) {
              _editDraft(() {
                _newUnit = unit;
                if (unit == MeasurementUnit.unit) {
                  _newUnitWeightGrams = _unitWeightForName(
                    _newIngredientNameController.text,
                  );
                  _newUnitWeightController.text =
                      _newUnitWeightGrams?.toString() ?? '';
                }
              });
            }
          },
        ),
        if (_newUnit == MeasurementUnit.unit) ...[
          const SizedBox(height: 12),
          TextField(
            controller: _newUnitWeightController,
            decoration: const InputDecoration(labelText: 'Peso por unidad (g)'),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            onChanged: _onUnitWeightChanged,
          ),
        ],
        const SizedBox(height: 12),
        if (_isVolumeUnit(_newUnit)) ...[
          DropdownButtonFormField<VolumeIngredientCategory>(
            key: ValueKey(_newCategory),
            initialValue: _newCategory,
            decoration: const InputDecoration(
              labelText: 'Tipo de ingrediente para convertir volumen',
            ),
            items: const [
              DropdownMenuItem(
                value: VolumeIngredientCategory.flour,
                child: Text('Harina (125 g/taza)'),
              ),
              DropdownMenuItem(
                value: VolumeIngredientCategory.liquid,
                child: Text('Líquido (240 g/taza)'),
              ),
              DropdownMenuItem(
                value: VolumeIngredientCategory.fat,
                child: Text('Grasa (227 g/taza)'),
              ),
              DropdownMenuItem(
                value: VolumeIngredientCategory.salt,
                child: Text('Sal (1.20 g/ml)'),
              ),
              DropdownMenuItem(
                value: VolumeIngredientCategory.sugar,
                child: Text('Azúcar (200 g/taza)'),
              ),
              DropdownMenuItem(
                value: VolumeIngredientCategory.yeast,
                child: Text('Levadura (0.65 g/ml)'),
              ),
              DropdownMenuItem(
                value: VolumeIngredientCategory.other,
                child: Text('Otro (densidad personalizada)'),
              ),
            ],
            onChanged: (category) {
              if (category != null) {
                _editDraft(() => _newCategory = category);
              }
            },
          ),
        ],
        if (needsCustomDensity) ...[
          const SizedBox(height: 12),
          TextField(
            controller: _newDensityController,
            decoration: const InputDecoration(
              labelText: 'Densidad personalizada (g/ml)',
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            onChanged: (value) {
              _editDraft(() {
                _newIngredientDensity = double.tryParse(
                  value.trim().replaceAll(',', '.'),
                );
              });
            },
          ),
        ],
        const SizedBox(height: 16),
        SizedBox(
          height: 50,
          child: FilledButton.icon(
            onPressed: _addExistingIngredient,
            icon: const Icon(Icons.add),
            label: const Text('Agregar ingrediente'),
          ),
        ),
      ],
    );
  }

  Widget _buildRecipeScaleControls(_ActiveCalculation calculation) =>
      _SectionCard(
    title: 'Escalar lote',
    subtitle:
        'Mostrando lote ×${_yieldText(calculation.scaleFactor)} '
        '(${calculation.baseFlourGrams.toStringAsFixed(1)} g → '
        '${_engine.scaleMass(calculation.baseFlourGrams, calculation.scaleFactor).toStringAsFixed(1)} g de harina)',
    children: [
      Wrap(
        spacing: 8,
        children: [
          for (final multiplier in [0.5, 1.0, 2.0, 3.0])
            ChoiceChip(
              label: Text(
                multiplier == 1 ? '×1 (Base)' : '×${_yieldText(multiplier)}',
              ),
              selected:
                  _targetBaseFlourGrams == null &&
                  calculation.scaleFactor == multiplier,
              onSelected: (_) => _changeRecipeScale(multiplier),
            ),
        ],
      ),
      const SizedBox(height: 12),
      TextField(
        controller: _targetFlourController,
        decoration: const InputDecoration(
          labelText: 'Harina total deseada (g)',
        ),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
        ],
        onChanged: _changeTargetBaseFlour,
      ),
    ],
  );

  Widget _buildResultPanel(_ActiveCalculation calculation) {
    final isByUnits = calculation.yieldMode == _YieldMode.byUnit;
    final colors = AppTheme.colorsOf(context);
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Resultado', style: textTheme.titleLarge),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.softWash,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Masa total', style: textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Text(
                    'Masa total: ${calculation.displayTotalMass.toStringAsFixed(2)} '
                    '${calculation.displayUnit}',
                    style: AppTheme.tabularNumber(textTheme.headlineSmall),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildRecipeScaleControls(calculation),
            const SizedBox(height: 12),
            Text('Tabla resumen', style: textTheme.titleMedium),
            RecipeSummaryTable(
              rows: calculation.summaryRows
                  .map((row) => row.scaled(calculation.scaleFactor))
                  .toList(growable: false),
              existingRecipe:
                  calculation.recipeMode == RecipeMode.existingRecipe,
            ),
            if (calculation.recipeMode == RecipeMode.fromScratch)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Agua principal: '
                  '${_activeWaterGrams(calculation).toStringAsFixed(1)} g',
                  style: AppTheme.tabularNumber(textTheme.bodyMedium),
                ),
              ),
            if (calculation.existingIngredientResults case final rows?)
              for (final row in rows)
                if (row.isBaseFlour)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'Base harina: ${row.name} · ${row.bakerPercent.toStringAsFixed(1)}%',
                      style: AppTheme.tabularNumber(textTheme.bodySmall),
                    ),
                  ),
            if (calculation.recipeMode == RecipeMode.existingRecipe)
              _fallbackWarning(calculation),
            _SectionCard(
              title: 'Diagnóstico de hidratación',
              children: [
                Text(
                  '${calculation.hydrationPercent.toStringAsFixed(1)}% · '
                  '${calculation.hydrationDiagnostic.label}',
                  style: AppTheme.tabularNumber(textTheme.bodyMedium),
                ),
                const SizedBox(height: 8),
                Text(
                  'Rendimiento tras horneado (merma 14%): '
                  '${calculation.bakedMassGrams.toStringAsFixed(1)} g',
                  style: AppTheme.tabularNumber(textTheme.bodyMedium),
                ),
              ],
            ),
            if (calculation.existingRecipeSummary case final summary?) ...[
              const SizedBox(height: 8),
              Text(
                'Rendimiento en ${summary.outputUnit.symbol}: '
                '${_engine.scaleMass(summary.bakedMassInOutputUnit, calculation.scaleFactor).toStringAsFixed(2)}',
                style: textTheme.bodySmall,
              ),
            ],
            const Divider(),
            Text('Rendimiento de masa', style: textTheme.titleMedium),
            const SizedBox(height: 12),
            SegmentedButton<_YieldMode>(
              segments: const [
                ButtonSegment(
                  value: _YieldMode.byUnit,
                  label: Text('Por unidad'),
                ),
                ButtonSegment(
                  value: _YieldMode.byWeight,
                  label: Text('Por peso'),
                ),
              ],
              selected: {calculation.yieldMode},
              onSelectionChanged: (selection) =>
                  _changeYieldMode(selection.first),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _yieldController,
              decoration: InputDecoration(
                labelText: isByUnits
                    ? 'Cantidad de panes'
                    : 'Peso deseado por pan (${calculation.displayUnit})',
                errorText: _yieldError,
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              onChanged: _changeYieldValue,
            ),
            const SizedBox(height: 12),
            if (isByUnits)
              Text(
                'Peso por pieza: '
                '${calculation.division.massPerPiece.toStringAsFixed(2)} '
                '${calculation.displayUnit}',
                style: AppTheme.tabularNumber(textTheme.titleSmall),
              )
            else ...[
              Text(
                'Panes completos: ${calculation.division.pieceCount}',
                style: AppTheme.tabularNumber(textTheme.titleSmall),
              ),
              const SizedBox(height: 4),
              Text(
                'Sobrante: ${calculation.division.leftoverMass.toStringAsFixed(2)} '
                '${calculation.displayUnit}',
                style: AppTheme.tabularNumber(textTheme.bodySmall),
              ),
            ],
            const Divider(),
            Text('¿Guardar receta?', style: textTheme.titleMedium),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _saveDecision(false),
                    child: const Text('No'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => _saveDecision(true),
                    child: const Text('Sí'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  double _activeWaterGrams(_ActiveCalculation calculation) {
    final result = jsonDecode(calculation.cacheItem.resultSnapshotJson) as Map;
    return _engine.scaleMass(
      (result['mainWaterGrams'] as num?)?.toDouble() ?? 0,
      calculation.scaleFactor,
    );
  }

  Widget _fallbackWarning(_ActiveCalculation calculation) {
    final result = jsonDecode(calculation.cacheItem.resultSnapshotJson) as Map;
    final warning = result['fallbackWarning'] as String?;
    if (warning == null) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(warning),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.children,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: textTheme.titleLarge),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(subtitle!, style: textTheme.bodySmall),
            ],
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _FlourBlendRow extends StatelessWidget {
  const _FlourBlendRow({required this.label, required this.grams});

  final String label;
  final double? grams;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label, style: Theme.of(context).textTheme.bodySmall),
      Text(
        '${grams?.toStringAsFixed(1) ?? '—'} g',
        style: AppTheme.tabularNumber(Theme.of(context).textTheme.titleSmall),
      ),
    ],
  );
}

class _SliderNumberField extends StatefulWidget {
  const _SliderNumberField({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    required this.onEditing,
    this.maxAllowed,
    this.helperText,
    this.divisions,
    this.decimals = 1,
    this.suffix,
  });

  final String label;
  final double? value;
  final double min;
  final double max;
  final double? maxAllowed;
  final String? helperText;
  final int? divisions;
  final int decimals;
  final String? suffix;
  final ValueChanged<double> onChanged;
  final VoidCallback onEditing;

  @override
  State<_SliderNumberField> createState() => _SliderNumberFieldState();
}

class _SliderNumberFieldState extends State<_SliderNumberField> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  bool _editing = false;
  String? _errorText;

  double get _effectiveMax =>
      (widget.maxAllowed ?? widget.max).clamp(widget.min, widget.max).toDouble();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _format(widget.value));
    _focusNode = FocusNode()..addListener(_handleFocusChange);
  }

  void _handleFocusChange() {
    if (!_focusNode.hasFocus && _editing) {
      _finishEditing(unfocus: false);
    }
  }

  @override
  void didUpdateWidget(covariant _SliderNumberField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value &&
        (!_editing || !_focusNode.hasFocus)) {
      _editing = false;
      _errorText = null;
      _controller.text = _format(widget.value);
    }
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_handleFocusChange)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  String _format(double? value) =>
      value == null ? '' : value.toStringAsFixed(widget.decimals);

  void _onTextChanged(String raw) {
    _editing = true;
    widget.onEditing();
    final parsed = double.tryParse(raw.trim().replaceAll(',', '.'));
    if (parsed == null || !parsed.isFinite) {
      setState(
        () => _errorText = raw.isEmpty ? null : 'Ingresa un número válido.',
      );
      return;
    }
    final effectiveMax = _effectiveMax;
    if (parsed < widget.min || parsed > effectiveMax + 1e-9) {
      setState(() {
        final suffix = widget.suffix ?? '';
        if (effectiveMax < widget.max && parsed <= widget.max) {
          _errorText =
              'Máximo disponible: ${_format(effectiveMax)}$suffix '
              '(el total combinado no puede superar '
              '${widget.max.toStringAsFixed(0)}$suffix).';
        } else {
          _errorText =
              'Usa un valor entre ${widget.min} y ${_format(effectiveMax)}$suffix.';
        }
      });
      return;
    }
    setState(() => _errorText = null);
    widget.onChanged(parsed.clamp(widget.min, effectiveMax).toDouble());
  }

  void _finishEditing({bool unfocus = true}) {
    _editing = false;
    if (_errorText != null) {
      _controller.text = _format(widget.value);
      setState(() => _errorText = null);
    }
    if (unfocus && _focusNode.hasFocus) {
      _focusNode.unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final effectiveMax = _effectiveMax;
    final sliderValue = (widget.value ?? widget.min)
        .clamp(widget.min, effectiveMax)
        .toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          focusNode: _focusNode,
          decoration: InputDecoration(
            labelText: widget.label,
            suffixText: widget.suffix,
            helperText: widget.helperText,
            errorText: _errorText,
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
          ],
          onChanged: _onTextChanged,
          onEditingComplete: _finishEditing,
        ),
        Slider(
          value: sliderValue,
          min: widget.min,
          max: widget.max,
          divisions: widget.divisions,
          label:
              '${sliderValue.toStringAsFixed(widget.decimals)}${widget.suffix ?? ''}',
          onChangeStart: (_) => widget.onEditing(),
          onChanged: (value) {
            final clamped = value.clamp(widget.min, effectiveMax).toDouble();
            _editing = false;
            _controller.text = _format(clamped);
            setState(() => _errorText = null);
            widget.onChanged(clamped);
          },
        ),
      ],
    );
  }
}

class _DomainErrorBanner extends StatelessWidget {
  const _DomainErrorBanner({required this.error});

  final CalculatorDomainException error;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.errorContainer,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.warning_amber_rounded,
          color: Theme.of(context).colorScheme.error,
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(error.message)),
      ],
    ),
  );
}

class _RecentCalculationsSheet extends StatelessWidget {
  const _RecentCalculationsSheet({required this.items});

  final List<CalculationCacheItem> items;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    final textTheme = Theme.of(context).textTheme;
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.75,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Text('Cálculos recientes', style: textTheme.titleLarge),
            ),
            Expanded(
              child: items.isEmpty
                  ? Center(
                      child: Text(
                        'Todavía no hay cálculos guardados.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        final isScratch =
                            item.mode == RecipeMode.fromScratch.name;
                        return Card(
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: colors.softWash,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: colors.border),
                              ),
                              child: Icon(
                                isScratch
                                    ? Icons.bakery_dining_outlined
                                    : Icons.menu_book_outlined,
                                size: 20,
                                color: colors.primaryCrust,
                              ),
                            ),
                            title: Text(
                              _summary(item),
                              style: AppTheme.tabularNumber(
                                textTheme.titleSmall,
                              ),
                            ),
                            subtitle: Text(
                              _timestamp(context, item.timestamp),
                              style: textTheme.bodySmall,
                            ),
                            trailing: Icon(
                              Icons.restore,
                              color: colors.primaryCrust,
                            ),
                            onTap: () => Navigator.pop(context, item),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  String _summary(CalculationCacheItem item) {
    try {
      final result = jsonDecode(item.resultSnapshotJson) as Map;
      final mass =
          (result['displayTotalMass'] ?? result['totalMassGrams'] ?? 0) as num;
      final unit = result['displayUnit'] as String? ?? 'g';
      return '${item.mode == RecipeMode.fromScratch.name ? 'Pan de cero' : 'Receta existente'} · '
          '${mass.toStringAsFixed(1)} $unit';
    } on FormatException {
      return 'Cálculo (${item.mode})';
    }
  }

  String _timestamp(BuildContext context, DateTime timestamp) {
    final local = timestamp.toLocal();
    final time = TimeOfDay.fromDateTime(local);
    return '${MaterialLocalizations.of(context).formatShortDate(local)} · '
        '${MaterialLocalizations.of(context).formatTimeOfDay(time)}';
  }
}

String _fatName(FatType type) => switch (type) {
  FatType.butter => 'Mantequilla',
  FatType.margarine => 'Margarina',
  FatType.shortening => 'Manteca',
};

String _preFermentLabel(PreFermentType type) => switch (type) {
  PreFermentType.sponge => 'Masa esponja',
  PreFermentType.biga => 'Biga',
  PreFermentType.poolish => 'Poolish',
};

bool _isVolumeUnit(MeasurementUnit unit) => switch (unit) {
  MeasurementUnit.milliliter ||
  MeasurementUnit.liter ||
  MeasurementUnit.cup ||
  MeasurementUnit.tablespoon ||
  MeasurementUnit.teaspoon => true,
  _ => false,
};

extension on OutputMassUnit {
  String get symbol => switch (this) {
    OutputMassUnit.gram => 'g',
    OutputMassUnit.kilogram => 'kg',
    OutputMassUnit.pound => 'lb',
    OutputMassUnit.ounce => 'oz',
  };
}
