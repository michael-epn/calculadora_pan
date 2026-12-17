import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/database/sync_status.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../calculator/domain/calculator_engine.dart';
import '../../calculator/presentation/recipe_summary_table.dart';
import '../../account/domain/user_profile.dart';
import '../domain/recipe.dart';

enum _PortionMode { byUnit, byWeight }

enum _ShareFormat { text, image }

class _ShareOptions {
  const _ShareOptions({
    required this.includeName,
    required this.includeBakery,
    required this.includePhone,
    required this.includeLocation,
    required this.asImage,
  });

  final bool includeName;
  final bool includeBakery;
  final bool includePhone;
  final bool includeLocation;
  final bool asImage;
}

class RecipeDetailPage extends ConsumerStatefulWidget {
  const RecipeDetailPage({required this.recipeId, super.key});

  final String recipeId;

  @override
  ConsumerState<RecipeDetailPage> createState() => _RecipeDetailPageState();
}

class _RecipeDetailPageState extends ConsumerState<RecipeDetailPage> {
  static const _engine = CalculatorEngine();

  final _portionController = TextEditingController();
  final _scaleTargetController = TextEditingController();
  _PortionMode _portionMode = _PortionMode.byWeight;
  double _scaleFactor = 1;
  String? _initializedRecipeId;
  String? _portionError;
  bool _savingPortioning = false;

  @override
  void dispose() {
    _portionController.dispose();
    _scaleTargetController.dispose();
    super.dispose();
  }

  void _initializePortioning(Recipe recipe) {
    if (_initializedRecipeId == recipe.id) return;
    final config = recipe.portioningConfig ?? recipe.yieldConfig;
    _portionMode = config.type == YieldType.byUnit
        ? _PortionMode.byUnit
        : _PortionMode.byWeight;
    final gramsPerUnit = switch (config.unit.toLowerCase()) {
      'kg' => 1000.0,
      'lb' => 453.59237,
      'oz' => 28.349523125,
      _ => 1.0,
    };
    _portionController.text = _format(
      _portionMode == _PortionMode.byWeight
          ? config.targetValue * gramsPerUnit
          : config.targetValue,
    );
    _scaleFactor = recipe.scaleFactor;
    _scaleTargetController.clear();
    _initializedRecipeId = recipe.id;
  }

  Future<void> _savePortioning(Recipe recipe) async {
    final value = double.tryParse(
      _portionController.text.trim().replaceAll(',', '.'),
    );
    if (value == null || !value.isFinite || value <= 0) {
      setState(() => _portionError = 'Ingresa un valor mayor que cero.');
      return;
    }
    if (_portionMode == _PortionMode.byUnit && value != value.roundToDouble()) {
      setState(() => _portionError = 'La cantidad de piezas debe ser entera.');
      return;
    }

    setState(() {
      _savingPortioning = true;
      _portionError = null;
    });
    try {
      final updated = _updatedRecipe(
        recipe,
        portioningConfig: YieldConfig(
          type: _portionMode == _PortionMode.byUnit
              ? YieldType.byUnit
              : YieldType.byWeight,
          targetValue: value,
          unit: _portionMode == _PortionMode.byUnit ? 'unidades' : 'g',
        ),
      );
      await ref.read(appDatabaseProvider).saveRecipe(updated);
      ref.read(requestSynchronizationProvider)();
      if (mounted) _showMessage('Ajuste de porcionado guardado.');
    } on Exception catch (error) {
      _showMessage('No se pudo guardar el porcionado: $error');
    } finally {
      if (mounted) setState(() => _savingPortioning = false);
    }
  }

  Future<void> _saveScaleFactor(Recipe recipe) async {
    if (!_scaleFactor.isFinite || _scaleFactor <= 0) {
      _showMessage('El factor de escalado debe ser mayor que cero.');
      return;
    }
    try {
      await ref
          .read(appDatabaseProvider)
          .saveRecipe(_updatedRecipe(recipe, scaleFactor: _scaleFactor));
      ref.read(requestSynchronizationProvider)();
      if (mounted) _showMessage('Escalado guardado.');
    } on Exception catch (error) {
      _showMessage('No se pudo guardar el escalado: $error');
    }
  }

  Recipe _updatedRecipe(
    Recipe recipe, {
    YieldConfig? portioningConfig,
    double? scaleFactor,
  }) =>
      Recipe(
        id: recipe.id,
        userId: recipe.userId,
        collectionId: recipe.collectionId,
        title: recipe.title,
        notes: recipe.notes,
        mode: recipe.mode,
        ingredientsList: recipe.ingredientsList,
        prefermentData: recipe.prefermentData,
        yieldConfig: recipe.yieldConfig,
        portioningConfig: portioningConfig ?? recipe.portioningConfig,
        summaryRows: recipe.summaryRows,
        summaryMode: recipe.summaryMode,
        scaleFactor: scaleFactor ?? recipe.scaleFactor,
        hydrationPercent: recipe.hydrationPercent,
        hydrationDiagnostic: recipe.hydrationDiagnostic,
        bakedMassGrams: recipe.bakedMassGrams,
        totalMassGrams: recipe.totalMassGrams,
        latitude: recipe.latitude,
        longitude: recipe.longitude,
        locationName: recipe.locationName,
        photoUrl: recipe.photoUrl,
        photoPublicId: recipe.photoPublicId,
        localPhotoPath: recipe.localPhotoPath,
        localPhotoThumbnailPath: recipe.localPhotoThumbnailPath,
        syncStatus: recipe.syncStatus == SyncStatus.pendingCreate
            ? SyncStatus.pendingCreate
            : SyncStatus.pendingUpdate,
        createdAt: recipe.createdAt,
        updatedAt: DateTime.now().toUtc(),
      );

  Future<void> _deleteRecipe(Recipe recipe) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar receta'),
        content: Text('¿Eliminar “${recipe.title}” de la Librería?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await ref.read(appDatabaseProvider).deleteRecipe(recipe.id);
      ref.read(requestSynchronizationProvider)();
      if (mounted) context.go('/library');
    } on Exception catch (error) {
      _showMessage('No se pudo eliminar la receta: $error');
    }
  }

  Future<void> _shareRecipe(Recipe recipe) async {
    final profile = ref.read(userProfileProvider).value;
    final options = await showModalBottomSheet<_ShareOptions>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _RecipeShareOptionsSheet(
        hasBakeryName: profile?.bakeryName?.trim().isNotEmpty ?? false,
        hasLocation: recipe.latitude != null || recipe.locationName != null,
      ),
    );
    if (options == null || !mounted) return;

    if (options.asImage) {
      await _showShareCard(recipe, profile, options);
      return;
    }

    try {
      await SharePlus.instance.share(
        ShareParams(
          text: _buildShareText(recipe, profile, options),
          subject: recipe.title,
        ),
      );
    } on Exception catch (error) {
      _showMessage('No se pudo compartir la receta: $error');
    }
  }

  String _buildShareText(
    Recipe recipe,
    UserProfile? profile,
    _ShareOptions options,
  ) {
    final flourGrams = recipe.ingredientsList
        .where((ingredient) => _engine.detectsBaseFlourName(ingredient.name))
        .fold<double>(0, (total, ingredient) => total + ingredient.grams);
    final lines = <String>[
      recipe.title,
      '',
      'Fórmula panadera',
      for (final ingredient in recipe.ingredientsList)
        _formatIngredient(ingredient, flourGrams),
      '',
      'Masa total: ${recipe.totalMassGrams.toStringAsFixed(1)} g',
      if ((recipe.notes ?? '').trim().isNotEmpty) ...[
        '',
        'Notas / procedimiento',
        recipe.notes!.trim(),
      ],
      '',
      ..._creditLines(recipe, profile, options),
    ];
    return lines.join('\n').trim();
  }

  String _formatIngredient(RecipeIngredient ingredient, double flourGrams) {
    final amount = ingredient.originalAmount;
    final unit = ingredient.originalUnit;
    final original = amount != null && unit != null
        ? ' (${_format(amount)} $unit)'
        : '';
    final percent = flourGrams > 0
        ? ' · ${((ingredient.grams / flourGrams) * 100).toStringAsFixed(1)}%'
        : '';
    return '• ${ingredient.name}: ${ingredient.grams.toStringAsFixed(1)} g'
        '$original$percent';
  }

  List<String> _creditLines(
    Recipe recipe,
    UserProfile? profile,
    _ShareOptions options,
  ) => [
    if (options.includeName && (profile?.fullName.trim().isNotEmpty ?? false))
      'Panadero/a: ${profile!.fullName}',
    if (options.includeBakery &&
        (profile?.bakeryName?.trim().isNotEmpty ?? false))
      'Panadería: ${profile!.bakeryName}',
    if (options.includePhone && (profile?.phone.trim().isNotEmpty ?? false))
      'Contacto: ${profile!.phone}',
    if (options.includeLocation && recipe.locationName != null)
      'Ubicación: ${recipe.locationName}',
    if (options.includeLocation &&
        recipe.locationName == null &&
        recipe.latitude != null &&
        recipe.longitude != null)
      'Ubicación: ${recipe.latitude}, ${recipe.longitude}',
  ];

  Future<void> _showShareCard(
    Recipe recipe,
    UserProfile? profile,
    _ShareOptions options,
  ) async {
    final cardKey = GlobalKey();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Tarjeta de receta'),
        content: SingleChildScrollView(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: RepaintBoundary(
              key: cardKey,
              child: _RecipeShareCard(
                recipe: recipe,
                flourGrams: recipe.ingredientsList
                    .where(
                      (ingredient) =>
                          _engine.detectsBaseFlourName(ingredient.name),
                    )
                    .fold<double>(
                      0,
                      (total, ingredient) => total + ingredient.grams,
                    ),
                credits: _creditLines(recipe, profile, options),
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cerrar'),
          ),
          FilledButton.icon(
            onPressed: () =>
                _captureAndShareCard(dialogContext, cardKey, recipe.title),
            icon: const Icon(Icons.share_outlined),
            label: const Text('Compartir'),
          ),
        ],
      ),
    );
  }

  Future<void> _captureAndShareCard(
    BuildContext dialogContext,
    GlobalKey key,
    String title,
  ) async {
    try {
      await WidgetsBinding.instance.endOfFrame;
      final object = key.currentContext?.findRenderObject();
      if (object is! RenderRepaintBoundary) {
        throw Exception('No se pudo preparar la tarjeta para compartir.');
      }
      final image = await object.toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ImageByteFormat.png);
      image.dispose();
      if (data == null) {
        throw Exception('No se pudo generar la imagen de la receta.');
      }
      final directory = await getTemporaryDirectory();
      final file = File(
        '${directory.path}${Platform.pathSeparator}recipe-card.png',
      );
      await file.writeAsBytes(data.buffer.asUint8List(), flush: true);
      await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path)], subject: title),
      );
      if (dialogContext.mounted) Navigator.pop(dialogContext);
    } on Exception catch (error) {
      _showMessage('No se pudo compartir la tarjeta: $error');
    }
  }

  double? _portionValue(Recipe recipe) {
    final value = double.tryParse(
      _portionController.text.trim().replaceAll(',', '.'),
    );
    if (value == null || !value.isFinite || value <= 0) return null;
    return value;
  }

  String _format(double value) => value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toString();

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final recipeState = ref.watch(recipeProvider(widget.recipeId));
    final recipe = recipeState.value;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de receta'),
        actions: [
          recipe == null
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: 'Editar receta',
                  onPressed: () =>
                      context.push('/recipe/${widget.recipeId}/edit'),
                  icon: const Icon(Icons.edit_outlined),
                ),
          recipe == null
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: 'Compartir receta',
                  onPressed: () => _shareRecipe(recipe),
                  icon: const Icon(Icons.share_outlined),
                ),
          recipe == null
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: 'Eliminar receta',
                  onPressed: () => _deleteRecipe(recipe),
                  icon: const Icon(Icons.delete_outline),
                ),
        ],
      ),
      body: recipeState.when(
        data: (recipe) => recipe == null
            ? const Center(child: Text('No se encontró la receta.'))
            : _buildRecipe(recipe),
        error: (error, _) =>
            Center(child: Text('No se pudo cargar la receta: $error')),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }

  Widget _buildRecipe(Recipe recipe) {
    _initializePortioning(recipe);
    final baseFlourGrams = recipe.ingredientsList
        .where((ingredient) => _engine.detectsBaseFlourName(ingredient.name))
        .fold<double>(0, (total, ingredient) => total + ingredient.grams);
    final scaledTotalMass = _engine.scaleMass(
      recipe.totalMassGrams,
      _scaleFactor,
    );
    final summaryRows =
        recipe.summaryRows ??
        (baseFlourGrams > 0
            ? recipe.ingredientsList
                  .map(
                    (ingredient) => RecipeSummaryRow(
                      ingredientName: ingredient.name,
                      bakerPercent: ingredient.grams / baseFlourGrams * 100,
                      baseGrams: ingredient.grams,
                      originalAmount: ingredient.originalAmount,
                      originalUnit: ingredient.originalUnit,
                    ),
                  )
                  .toList(growable: false)
            : null);
    final scaledSummaryRows = summaryRows
        ?.map((row) => row.scaled(_scaleFactor))
        .toList(growable: false);
    final value = _portionValue(recipe);
    final validUnitCount =
        value != null &&
        _portionMode == _PortionMode.byUnit &&
        value == value.roundToDouble();
    final pieceCount = value == null
        ? null
        : _portionMode == _PortionMode.byUnit
        ? value.toInt()
        : (scaledTotalMass / value).floor();
    final perPiece = value == null
        ? null
        : _portionMode == _PortionMode.byUnit
        ? scaledTotalMass / value
        : value;
    final remainder = value == null
        ? null
        : _portionMode == _PortionMode.byUnit
        ? 0.0
        : scaledTotalMass - pieceCount! * value;

    final colors = AppTheme.colorsOf(context);
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        if (recipe.localPhotoPath != null || recipe.photoUrl != null) ...[
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: SizedBox(height: 240, child: _buildDetailImage(recipe)),
          ),
          const SizedBox(height: 20),
        ],
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(recipe.title, style: textTheme.headlineSmall),
                if (recipe.locationName != null ||
                    (recipe.latitude != null && recipe.longitude != null)) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(
                        Icons.place_outlined,
                        size: 18,
                        color: colors.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          recipe.locationName ??
                              '${recipe.latitude}, ${recipe.longitude}',
                          style: textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ],
                if (recipe.notes != null && recipe.notes!.trim().isNotEmpty) ...[
                  const Divider(),
                  Text('Observaciones', style: textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(
                    recipe.notes!,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Ingredientes', style: textTheme.titleLarge),
                if (scaledSummaryRows == null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Sin harina base identificada; porcentajes no disponibles.',
                      style: textTheme.bodySmall,
                    ),
                  ),
                const SizedBox(height: 8),
                if (scaledSummaryRows case final rows?)
                  RecipeSummaryTable(
                    rows: rows,
                    existingRecipe:
                        recipe.summaryMode == RecipeSummaryMode.existing ||
                        (recipe.summaryMode == null &&
                            recipe.mode == RecipeMode.existingRecipe),
                  )
                else
                  for (final ingredient in recipe.ingredientsList)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(ingredient.name, style: textTheme.titleSmall),
                      subtitle:
                          ingredient.originalAmount != null &&
                              ingredient.originalUnit != null
                          ? Text(
                              'Ingresado: ${_format(_engine.scaleMass(ingredient.originalAmount!, _scaleFactor))} '
                              '${ingredient.originalUnit}',
                              style: textTheme.bodySmall,
                            )
                          : null,
                      trailing: Text(
                        '${_engine.scaleMass(ingredient.grams, _scaleFactor).toStringAsFixed(1)} g'
                        '${baseFlourGrams > 0 ? ' · ${((ingredient.grams / baseFlourGrams) * 100).toStringAsFixed(1)}%' : ''}',
                        style: AppTheme.tabularNumber(textTheme.labelLarge),
                      ),
                    ),
                if (recipe.prefermentData case final preferment?) ...[
                  const Divider(),
                  Text(
                    'Pre-fermento: ${preferment.name}',
                    style: textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Hidratación: ${preferment.hydrationPercent.toStringAsFixed(1)}%',
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  for (final ingredient in preferment.ingredientsList)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(ingredient.name),
                      trailing: Text(
                        '${_engine.scaleMass(ingredient.grams, _scaleFactor).toStringAsFixed(1)} g',
                        style: AppTheme.tabularNumber(textTheme.bodyMedium),
                      ),
                    ),
                ],
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Masa total', style: textTheme.titleMedium),
                    Text(
                      '${scaledTotalMass.toStringAsFixed(1)} g',
                      style: AppTheme.tabularNumber(textTheme.titleLarge),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        _buildRecipeScalePanel(recipe, baseFlourGrams),
        const SizedBox(height: 20),
        _buildHydrationAndBakedPanel(recipe),
        const SizedBox(height: 20),
        _buildPortioningPanel(
          recipe,
          pieceCount: validUnitCount || _portionMode == _PortionMode.byWeight
              ? pieceCount
              : null,
          perPiece: validUnitCount || _portionMode == _PortionMode.byWeight
              ? perPiece
              : null,
          remainder: validUnitCount || _portionMode == _PortionMode.byWeight
              ? remainder
              : null,
        ),
      ],
    );
  }

  Widget _buildRecipeScalePanel(Recipe recipe, double baseFlourGrams) {
    final scaledFlour = _engine.scaleMass(baseFlourGrams, _scaleFactor);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Escalar lote', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Mostrando lote ×${_format(_scaleFactor)} '
              '(${baseFlourGrams.toStringAsFixed(1)} g → '
              '${scaledFlour.toStringAsFixed(1)} g de harina)',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                for (final factor in [0.5, 1.0, 2.0, 3.0])
                  ChoiceChip(
                    label: Text(
                      factor == 1 ? '×1 (Base)' : '×${_format(factor)}',
                    ),
                    selected:
                        _scaleFactor == factor &&
                        _scaleTargetController.text.isEmpty,
                    onSelected: (_) {
                      setState(() {
                        _scaleFactor = factor;
                        _scaleTargetController.clear();
                      });
                      _saveScaleFactor(recipe);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _scaleTargetController,
              decoration: const InputDecoration(
                labelText: 'Harina total deseada (g)',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (raw) {
                final target = double.tryParse(
                  raw.trim().replaceAll(',', '.'),
                );
                if (target == null ||
                    !target.isFinite ||
                    target <= 0 ||
                    baseFlourGrams <= 0) {
                  return;
                }
                setState(() => _scaleFactor = target / baseFlourGrams);
              },
              onSubmitted: (_) => _saveScaleFactor(recipe),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () => _saveScaleFactor(recipe),
              child: const Text('Guardar escalado'),
            ),
            Text(
              'La receta base ×1 se conserva; el escalado se guarda aparte.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHydrationAndBakedPanel(Recipe recipe) {
    final hydration = recipe.hydrationPercent;
    final diagnostic = recipe.hydrationDiagnostic;
    final baseBakedMass =
        recipe.bakedMassGrams ?? recipe.totalMassGrams * 0.86;
    final scaledBakedMass = _engine.scaleMass(baseBakedMass, _scaleFactor);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Diagnóstico de hidratación',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              hydration == null
                  ? 'No disponible para esta receta guardada.'
                  : '${hydration.toStringAsFixed(1)}% · '
                        '${diagnostic?.label ?? 'Diagnóstico no disponible'}',
              style: AppTheme.tabularNumber(
                Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            const Divider(),
            Text(
              'Rendimiento tras horneado (merma 14%)',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              '${scaledBakedMass.toStringAsFixed(1)} g',
              style: AppTheme.tabularNumber(
                Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailImage(Recipe recipe) {
    final localPath = recipe.localPhotoPath ?? recipe.localPhotoThumbnailPath;
    if (localPath != null) {
      return Image.file(
        File(localPath),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            _networkDetailImage(recipe.photoUrl),
      );
    }
    return _networkDetailImage(recipe.photoUrl);
  }

  Widget _networkDetailImage(String? url) {
    final colors = AppTheme.colorsOf(context);
    if (url == null || url.isEmpty) {
      return ColoredBox(
        color: colors.softWash,
        child: Center(
          child: Icon(
            Icons.bakery_dining_outlined,
            size: 48,
            color: colors.primaryCrust,
          ),
        ),
      );
    }
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      placeholder: (context, url) =>
          const Center(child: CircularProgressIndicator()),
      errorWidget: (context, url, error) =>
          const Center(child: Icon(Icons.broken_image_outlined)),
    );
  }

  Widget _buildPortioningPanel(
    Recipe recipe, {
    required int? pieceCount,
    required double? perPiece,
    required double? remainder,
  }) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Porcionar masa',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          SegmentedButton<_PortionMode>(
            segments: const [
              ButtonSegment(
                value: _PortionMode.byUnit,
                label: Text('Por unidad'),
              ),
              ButtonSegment(
                value: _PortionMode.byWeight,
                label: Text('Por peso'),
              ),
            ],
            selected: {_portionMode},
            onSelectionChanged: (selection) => setState(() {
              _portionMode = selection.first;
              _portionController.text = _portionMode == _PortionMode.byUnit
                  ? '8'
                  : '500';
              _portionError = null;
            }),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _portionController,
            decoration: InputDecoration(
              labelText: _portionMode == _PortionMode.byUnit
                  ? 'Cantidad de piezas'
                  : 'Peso deseado por pieza',
              suffixText: _portionMode == _PortionMode.byWeight ? 'g' : null,
              errorText: _portionError,
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() => _portionError = null),
          ),
          if (pieceCount != null && perPiece != null && remainder != null) ...[
            const SizedBox(height: 12),
            Text('Panes: $pieceCount'),
            Text('Peso por pieza: ${perPiece.toStringAsFixed(1)} g'),
            Text('Sobrante: ${remainder.toStringAsFixed(1)} g'),
          ],
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _savingPortioning ? null : () => _savePortioning(recipe),
            child: Text(_savingPortioning ? 'Guardando…' : 'Guardar ajuste'),
          ),
          Text(
            'Este ajuste se guarda aparte y no modifica la fórmula original.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    ),
  );
}

class _RecipeShareOptionsSheet extends StatefulWidget {
  const _RecipeShareOptionsSheet({
    required this.hasBakeryName,
    required this.hasLocation,
  });

  final bool hasBakeryName;
  final bool hasLocation;

  @override
  State<_RecipeShareOptionsSheet> createState() =>
      _RecipeShareOptionsSheetState();
}

class _RecipeShareOptionsSheetState extends State<_RecipeShareOptionsSheet> {
  bool _includeName = true;
  bool _includeBakery = true;
  bool _includePhone = false;
  bool _includeLocation = false;
  _ShareFormat _format = _ShareFormat.text;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Compartir receta',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SwitchListTile(
              minTileHeight: 48,
              title: const Text('Nombre y apellido del panadero'),
              value: _includeName,
              onChanged: (value) => setState(() => _includeName = value),
            ),
            SwitchListTile(
              minTileHeight: 48,
              title: const Text('Nombre de la panadería'),
              value: widget.hasBakeryName && _includeBakery,
              onChanged: widget.hasBakeryName
                  ? (value) => setState(() => _includeBakery = value)
                  : null,
            ),
            SwitchListTile(
              minTileHeight: 48,
              title: const Text('Número de celular'),
              value: _includePhone,
              onChanged: (value) => setState(() => _includePhone = value),
            ),
            SwitchListTile(
              minTileHeight: 48,
              title: const Text('Ubicación GPS / Ciudad'),
              value: widget.hasLocation && _includeLocation,
              onChanged: widget.hasLocation
                  ? (value) => setState(() => _includeLocation = value)
                  : null,
            ),
            const Divider(),
            SegmentedButton<_ShareFormat>(
              segments: const [
                ButtonSegment(
                  value: _ShareFormat.text,
                  label: Text('Texto plano'),
                ),
                ButtonSegment(
                  value: _ShareFormat.image,
                  label: Text('Tarjeta de imagen'),
                ),
              ],
              selected: {_format},
              onSelectionChanged: (selection) =>
                  setState(() => _format = selection.first),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () => Navigator.pop(
                context,
                _ShareOptions(
                  includeName: _includeName,
                  includeBakery: _includeBakery && widget.hasBakeryName,
                  includePhone: _includePhone,
                  includeLocation: _includeLocation && widget.hasLocation,
                  asImage: _format == _ShareFormat.image,
                ),
              ),
              icon: const Icon(Icons.share_outlined),
              label: const Text('Continuar'),
            ),
          ],
        ),
      ),
    ),
  );
}

class _RecipeShareCard extends StatelessWidget {
  const _RecipeShareCard({
    required this.recipe,
    required this.flourGrams,
    required this.credits,
  });

  final Recipe recipe;
  final double flourGrams;
  final List<String> credits;

  @override
  Widget build(BuildContext context) => Container(
    width: 340,
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF8E9),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0xFF8A5A32), width: 2),
    ),
    child: DefaultTextStyle(
      style: const TextStyle(color: Color(0xFF2E2117)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'RECETA DE PANADERÍA',
            style: TextStyle(
              color: Color(0xFF70451F),
              fontWeight: FontWeight.bold,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            recipe.title,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const Divider(height: 28, color: Color(0xFF8A5A32)),
          for (final ingredient in recipe.ingredientsList)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(child: Text(ingredient.name)),
                  Text('${ingredient.grams.toStringAsFixed(1)} g'),
                  if (flourGrams > 0)
                    SizedBox(
                      width: 58,
                      child: Text(
                        '${(ingredient.grams / flourGrams * 100).toStringAsFixed(1)}%',
                        textAlign: TextAlign.end,
                      ),
                    ),
                ],
              ),
            ),
          const Divider(height: 28, color: Color(0xFF8A5A32)),
          Text('Masa total: ${recipe.totalMassGrams.toStringAsFixed(1)} g'),
          if (recipe.notes != null && recipe.notes!.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(recipe.notes!.trim()),
          ],
          if (credits.isNotEmpty) ...[
            const SizedBox(height: 16),
            for (final credit in credits)
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Text(credit, style: const TextStyle(fontSize: 12)),
              ),
          ],
        ],
      ),
    ),
  );
}
