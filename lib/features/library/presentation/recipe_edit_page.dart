import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/sync_status.dart';
import '../../../core/providers.dart';
import '../../calculator/data/recipe_photo_compressor.dart';
import '../domain/bread_collection.dart';
import '../domain/recipe.dart';

class RecipeEditPage extends ConsumerStatefulWidget {
  const RecipeEditPage({required this.recipeId, super.key});

  final String recipeId;

  @override
  ConsumerState<RecipeEditPage> createState() => _RecipeEditPageState();
}

class _IngredientDraft {
  _IngredientDraft(RecipeIngredient ingredient)
    : originalName = ingredient.name,
      originalGrams = ingredient.grams,
      originalAmount = ingredient.originalAmount,
      originalUnit = ingredient.originalUnit,
      name = TextEditingController(text: ingredient.name),
      grams = TextEditingController(text: _format(ingredient.grams));

  _IngredientDraft.empty()
    : originalName = '',
      originalGrams = 0,
      originalAmount = null,
      originalUnit = null,
      name = TextEditingController(),
      grams = TextEditingController();

  final String originalName;
  final double originalGrams;
  final double? originalAmount;
  final String? originalUnit;
  final TextEditingController name;
  final TextEditingController grams;

  static String _format(double value) => value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toString();

  void dispose() {
    name.dispose();
    grams.dispose();
  }
}

class _RecipeEditPageState extends ConsumerState<RecipeEditPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  final _imagePicker = ImagePicker();
  final _compressor = RecipePhotoCompressor();
  final _ingredientDrafts = <_IngredientDraft>[];
  late final Future<Recipe?> _recipeFuture;
  String _collectionId = AppDatabase.allRecipesCollectionId;
  String? _loadedRecipeId;
  ProcessedRecipePhoto? _newPhoto;
  bool _removePhoto = false;
  bool _processingPhoto = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _recipeFuture = ref
        .read(appDatabaseProvider)
        .watchRecipe(widget.recipeId)
        .first;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    for (final draft in _ingredientDrafts) {
      draft.dispose();
    }
    super.dispose();
  }

  void _initialize(Recipe recipe) {
    if (_loadedRecipeId == recipe.id) return;
    _loadedRecipeId = recipe.id;
    _titleController.text = recipe.title;
    _notesController.text = recipe.notes ?? '';
    _collectionId = recipe.collectionId ?? AppDatabase.allRecipesCollectionId;
    _ingredientDrafts
      ..clear()
      ..addAll(recipe.ingredientsList.map(_IngredientDraft.new));
  }

  Future<void> _pickPhoto(ImageSource source) async {
    setState(() => _processingPhoto = true);
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        requestFullMetadata: false,
      );
      if (picked == null || !mounted) return;
      final photo = await _compressor.compress(picked.path);
      if (!mounted) return;
      setState(() {
        _newPhoto = photo;
        _removePhoto = false;
      });
    } on PlatformException catch (error) {
      _showMessage(
        'No se pudo acceder a la imagen: ${error.message ?? error.code}',
      );
    } on Exception catch (error) {
      _showMessage('No se pudo procesar la fotografía: $error');
    } finally {
      if (mounted) setState(() => _processingPhoto = false);
    }
  }

  Future<void> _save(Recipe original) async {
    if (!_formKey.currentState!.validate()) return;
    final ingredients = <RecipeIngredient>[];
    for (final draft in _ingredientDrafts) {
      final name = draft.name.text.trim();
      final amount = double.tryParse(
        draft.grams.text.trim().replaceAll(',', '.'),
      );
      if (name.isEmpty || amount == null || !amount.isFinite || amount <= 0) {
        _showMessage('Cada ingrediente necesita nombre y un peso mayor que 0.');
        return;
      }
      final unchanged =
          name == draft.originalName && amount == draft.originalGrams;
      ingredients.add(
        RecipeIngredient(
          name: name,
          grams: amount,
          originalAmount: unchanged ? draft.originalAmount : null,
          originalUnit: unchanged ? draft.originalUnit : 'g',
        ),
      );
    }
    if (ingredients.isEmpty) {
      _showMessage('Agrega al menos un ingrediente.');
      return;
    }

    setState(() => _saving = true);
    try {
      final updated = Recipe(
        id: original.id,
        userId: original.userId,
        collectionId: _collectionId == AppDatabase.allRecipesCollectionId
            ? null
            : _collectionId,
        title: _titleController.text.trim(),
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        mode: original.mode,
        ingredientsList: ingredients,
        prefermentData: original.prefermentData,
        yieldConfig: original.yieldConfig,
        portioningConfig: original.portioningConfig,
        summaryRows: null,
        summaryMode: original.summaryMode,
        scaleFactor: original.scaleFactor,
        hydrationPercent: null,
        hydrationDiagnostic: null,
        bakedMassGrams: ingredients.fold<double>(
              0,
              (total, ingredient) => total + ingredient.grams,
            ) *
            0.86,
        totalMassGrams: ingredients.fold<double>(
          0,
          (total, ingredient) => total + ingredient.grams,
        ),
        latitude: original.latitude,
        longitude: original.longitude,
        locationName: original.locationName,
        photoUrl: _newPhoto != null || _removePhoto ? null : original.photoUrl,
        photoPublicId: _newPhoto != null || _removePhoto
            ? null
            : original.photoPublicId,
        localPhotoPath:
            _newPhoto?.imagePath ??
            (_removePhoto ? null : original.localPhotoPath),
        localPhotoThumbnailPath:
            _newPhoto?.thumbnailPath ??
            (_removePhoto ? null : original.localPhotoThumbnailPath),
        syncStatus: original.syncStatus == SyncStatus.pendingCreate
            ? SyncStatus.pendingCreate
            : SyncStatus.pendingUpdate,
        createdAt: original.createdAt,
        updatedAt: DateTime.now().toUtc(),
      );
      await ref.read(appDatabaseProvider).saveRecipe(updated);
      ref.read(requestSynchronizationProvider)();
      if (mounted) context.pop();
    } on Exception catch (error) {
      _showMessage('No se pudo guardar la receta: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _photoPreview(Recipe recipe) {
    if (_removePhoto) {
      return const SizedBox(
        height: 150,
        child: Center(child: Text('La fotografía se eliminará al guardar.')),
      );
    }
    if (_newPhoto != null) {
      return Image.file(
        File(_newPhoto!.thumbnailPath),
        height: 190,
        fit: BoxFit.cover,
      );
    }
    final localPath = recipe.localPhotoThumbnailPath ?? recipe.localPhotoPath;
    if (localPath != null) {
      return Image.file(
        File(localPath),
        height: 190,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            _remotePhoto(recipe.photoUrl),
      );
    }
    return _remotePhoto(recipe.photoUrl);
  }

  Widget _remotePhoto(String? url) {
    if (url == null || url.isEmpty) {
      return const SizedBox(
        height: 120,
        child: Center(child: Text('Sin fotografía')),
      );
    }
    return CachedNetworkImage(
      imageUrl: url,
      height: 190,
      fit: BoxFit.cover,
      placeholder: (context, url) =>
          const Center(child: CircularProgressIndicator()),
      errorWidget: (context, url, error) =>
          const Center(child: Icon(Icons.broken_image_outlined)),
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final collectionsState = ref.watch(collectionsProvider);
    return FutureBuilder<Recipe?>(
      future: _recipeFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Editar receta')),
            body: Center(
              child: Text('No se pudo cargar la receta: ${snapshot.error}'),
            ),
          );
        }
        final recipe = snapshot.data;
        if (recipe == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Editar receta')),
            body: const Center(child: Text('No se encontró la receta.')),
          );
        }
        _initialize(recipe);
        final collections = <String, BreadCollection>{
          for (final collection in collectionsState.value ?? [])
            collection.id: collection,
        }.values.toList();
        if (_collectionId != AppDatabase.allRecipesCollectionId &&
            !collections.any((item) => item.id == _collectionId)) {
          _collectionId = AppDatabase.allRecipesCollectionId;
        }

        return Scaffold(
          appBar: AppBar(title: const Text('Editar receta')),
          body: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Información general',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _titleController,
                          decoration: const InputDecoration(
                            labelText: 'Título *',
                          ),
                          textCapitalization: TextCapitalization.sentences,
                          validator: (value) => (value ?? '').trim().isEmpty
                              ? 'El título es obligatorio.'
                              : null,
                        ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<String>(
                          key: ValueKey(_collectionId),
                          initialValue: _collectionId,
                          decoration: const InputDecoration(
                            labelText: 'Colección',
                          ),
                          items: [
                            const DropdownMenuItem(
                              value: AppDatabase.allRecipesCollectionId,
                              child: Text('Todas las recetas'),
                            ),
                            for (final collection in collections)
                              if (collection.id !=
                                  AppDatabase.allRecipesCollectionId)
                                DropdownMenuItem(
                                  value: collection.id,
                                  child: Text(collection.name),
                                ),
                          ],
                          onChanged: _saving
                              ? null
                              : (value) {
                                  if (value != null) {
                                    setState(() => _collectionId = value);
                                  }
                                },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _notesController,
                          decoration: const InputDecoration(
                            labelText: 'Observaciones / procedimiento',
                            alignLabelWithHint: true,
                          ),
                          minLines: 3,
                          maxLines: 6,
                        ),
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
                        Text(
                          'Ingredientes',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        for (
                          var index = 0;
                          index < _ingredientDrafts.length;
                          index++
                        )
                          Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: TextField(
                                    controller: _ingredientDrafts[index].name,
                                    decoration: const InputDecoration(
                                      labelText: 'Ingrediente',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 2,
                                  child: TextField(
                                    controller: _ingredientDrafts[index].grams,
                                    decoration: const InputDecoration(
                                      labelText: 'Peso',
                                      suffixText: 'g',
                                    ),
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                    inputFormatters: [
                                      FilteringTextInputFormatter.allow(
                                        RegExp(r'[0-9.,]'),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Quitar ingrediente',
                                  onPressed: () => setState(
                                    () => _ingredientDrafts
                                        .removeAt(index)
                                        .dispose(),
                                  ),
                                  icon: const Icon(Icons.remove_circle_outline),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 14),
                        OutlinedButton.icon(
                          onPressed: () => setState(
                            () =>
                                _ingredientDrafts.add(_IngredientDraft.empty()),
                          ),
                          icon: const Icon(Icons.add),
                          label: const Text('Agregar ingrediente'),
                        ),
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
                        Text(
                          'Fotografía',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: _photoPreview(recipe),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            OutlinedButton.icon(
                              onPressed: _processingPhoto || _saving
                                  ? null
                                  : () => _pickPhoto(ImageSource.camera),
                              icon: const Icon(Icons.camera_alt_outlined),
                              label: const Text('Cámara'),
                            ),
                            OutlinedButton.icon(
                              onPressed: _processingPhoto || _saving
                                  ? null
                                  : () => _pickPhoto(ImageSource.gallery),
                              icon: const Icon(Icons.photo_library_outlined),
                              label: const Text('Galería'),
                            ),
                            if (!_removePhoto &&
                                (_newPhoto != null ||
                                    recipe.photoUrl != null ||
                                    recipe.localPhotoPath != null))
                              TextButton.icon(
                                onPressed: _saving
                                    ? null
                                    : () => setState(() {
                                        _newPhoto = null;
                                        _removePhoto = true;
                                      }),
                                icon: const Icon(Icons.delete_outline),
                                label: const Text('Eliminar foto'),
                              ),
                            if (_removePhoto)
                              TextButton(
                                onPressed: () =>
                                    setState(() => _removePhoto = false),
                                child: const Text('Deshacer'),
                              ),
                          ],
                        ),
                        if (_processingPhoto) ...[
                          const SizedBox(height: 12),
                          const LinearProgressIndicator(),
                          const SizedBox(height: 4),
                          Text(
                            'Comprimiendo fotografía…',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 52,
                  child: FilledButton(
                    onPressed: _saving || _processingPhoto
                        ? null
                        : () => _save(recipe),
                    child: Text(_saving ? 'Guardando…' : 'Guardar cambios'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
