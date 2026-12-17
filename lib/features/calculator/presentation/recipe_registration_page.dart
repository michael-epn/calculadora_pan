import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/sync_status.dart';
import '../../../core/providers.dart';
import '../../library/domain/bread_collection.dart';
import '../../library/domain/recipe.dart';
import '../data/recipe_location_service.dart';
import '../data/recipe_photo_compressor.dart';
import '../domain/calculation_cache_item.dart';
import '../domain/calculator_engine.dart';

class RecipeRegistrationPage extends ConsumerStatefulWidget {
  const RecipeRegistrationPage({required this.calculationId, super.key});

  final String calculationId;

  @override
  ConsumerState<RecipeRegistrationPage> createState() =>
      _RecipeRegistrationPageState();
}

class _RecipeRegistrationPageState
    extends ConsumerState<RecipeRegistrationPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  final _imagePicker = ImagePicker();
  final _photoCompressor = RecipePhotoCompressor();
  final _locationService = RecipeLocationService();

  late final Future<(CalculationCacheItem?, BreadCollection)> _loadFuture;
  String _collectionId = AppDatabase.allRecipesCollectionId;
  ProcessedRecipePhoto? _photo;
  RecipeLocation? _location;
  bool _processingPhoto = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadFuture = _loadData();
  }

  Future<(CalculationCacheItem?, BreadCollection)> _loadData() async {
    final database = ref.read(appDatabaseProvider);
    final calculation = await database.getCalculationById(widget.calculationId);
    final defaultCollection = await database.ensureAllRecipesCollection();
    return (calculation, defaultCollection);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickAndCompress(ImageSource source) async {
    setState(() => _processingPhoto = true);
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        requestFullMetadata: false,
      );
      if (picked == null || !mounted) return;
      final photo = await _photoCompressor.compress(picked.path);
      if (mounted) setState(() => _photo = photo);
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

  Future<void> _requestLocation() async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Agregar ubicación'),
        content: const Text(
          'Usaremos tu ubicación actual para guardar las coordenadas y, si hay '
          'conexión, el sector aproximado de esta receta. Es opcional; puedes '
          'guardar la receta sin ubicación.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Ahora no'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Continuar'),
          ),
        ],
      ),
    );
    if (accepted != true || !mounted) return;

    final location = await _locationService.capture();
    if (!mounted) return;
    setState(() => _location = location);
    if (location?.warning case final warning?) _showMessage(warning);
  }

  Future<void> _save(CalculationCacheItem calculation) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final input = Map<String, Object?>.from(
        jsonDecode(calculation.inputSnapshotJson) as Map,
      );
      final result = Map<String, Object?>.from(
        jsonDecode(calculation.resultSnapshotJson) as Map,
      );
      final yieldData = Map<String, Object?>.from(input['yield']! as Map);
      final prefermentJson = result['preferment'] as Map?;
      final recipe = Recipe(
        userId: ref.read(firebaseAuthProvider).currentUser?.uid,
        collectionId: _collectionId == AppDatabase.allRecipesCollectionId
            ? null
            : _collectionId,
        title: _titleController.text.trim(),
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        mode: RecipeMode.values.byName(calculation.mode),
        ingredientsList: _decodeIngredients(result['ingredients']),
        prefermentData: prefermentJson == null
            ? null
            : PrefermentData.fromJson(
                Map<String, Object?>.from(prefermentJson),
              ),
        yieldConfig: YieldConfig(
          type: yieldData['mode'] == 'byUnit'
              ? YieldType.byUnit
              : YieldType.byWeight,
          targetValue: (yieldData['value']! as num).toDouble(),
          unit: yieldData['unit']! as String,
        ),
        summaryRows: (result['summaryRows'] as List<Object?>?)
            ?.map(
              (row) => RecipeSummaryRow.fromJson(
                Map<String, Object?>.from(row! as Map),
              ),
            )
            .toList(growable: false),
        summaryMode: result['summaryMode'] == null
            ? null
            : RecipeSummaryMode.values.byName(
                result['summaryMode']! as String,
              ),
        scaleFactor: (result['scaleFactor'] as num?)?.toDouble() ?? 1,
        hydrationPercent: (result['hydrationPercent'] as num?)?.toDouble(),
        hydrationDiagnostic: result['hydrationDiagnostic'] == null
            ? null
            : HydrationDiagnostic.values.byName(
                result['hydrationDiagnostic']! as String,
              ),
        bakedMassGrams: (result['bakedMassGrams'] as num?)?.toDouble(),
        totalMassGrams: (result['totalMassGrams']! as num).toDouble(),
        latitude: _location?.latitude,
        longitude: _location?.longitude,
        locationName: _location?.locationName,
        localPhotoPath: _photo?.imagePath,
        localPhotoThumbnailPath: _photo?.thumbnailPath,
        syncStatus: SyncStatus.pendingCreate,
      );

      await ref
          .read(appDatabaseProvider)
          .saveRecipeAndDeleteCalculation(recipe, calculation.id);
      ref.read(requestSynchronizationProvider)();
      if (mounted) {
        context.go(
          '/collection/${_collectionId == AppDatabase.allRecipesCollectionId ? AppDatabase.allRecipesCollectionId : _collectionId}',
        );
      }
    } on Exception catch (error) {
      _showMessage('No se pudo guardar la receta localmente: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  List<RecipeIngredient> _decodeIngredients(Object? raw) {
    if (raw is! List) {
      throw const FormatException('El cálculo no contiene ingredientes.');
    }
    return raw
        .map(
          (item) =>
              RecipeIngredient.fromJson(Map<String, Object?>.from(item as Map)),
        )
        .toList();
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
    return FutureBuilder<(CalculationCacheItem?, BreadCollection)>(
      future: _loadFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Guardar receta')),
            body: Center(
              child: Text('No se pudo cargar el cálculo: ${snapshot.error}'),
            ),
          );
        }
        final calculation = snapshot.data!.$1;
        final defaultCollection = snapshot.data!.$2;
        if (calculation == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Guardar receta')),
            body: const Center(
              child: Text('El cálculo ya no está disponible en el historial.'),
            ),
          );
        }

        final collections = <String, BreadCollection>{
          defaultCollection.id: defaultCollection,
          for (final collection in collectionsState.value ?? [])
            collection.id: collection,
        }.values.toList();
        if (!collections.any((item) => item.id == _collectionId)) {
          _collectionId = defaultCollection.id;
        }

        return Scaffold(
          appBar: AppBar(title: const Text('Guardar receta')),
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
                          'Detalles del pan',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _titleController,
                          decoration: const InputDecoration(
                            labelText: 'Título del pan *',
                            hintText: 'Ej. Pan de masa madre',
                          ),
                          textCapitalization: TextCapitalization.sentences,
                          validator: (value) => (value ?? '').trim().isEmpty
                              ? 'El título es obligatorio.'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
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
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _notesController,
                          decoration: const InputDecoration(
                            labelText: 'Observaciones de horneado (opcional)',
                            alignLabelWithHint: true,
                          ),
                          minLines: 3,
                          maxLines: 6,
                          textCapitalization: TextCapitalization.sentences,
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
                          'Fotografía (opcional)',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        if (_photo != null) ...[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(
                              File(_photo!.thumbnailPath),
                              height: 180,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const SizedBox(
                                    height: 100,
                                    child: Center(
                                      child: Icon(Icons.broken_image_outlined),
                                    ),
                                  ),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            OutlinedButton.icon(
                              onPressed: _processingPhoto || _saving
                                  ? null
                                  : () => _pickAndCompress(ImageSource.camera),
                              icon: const Icon(Icons.camera_alt_outlined),
                              label: const Text('Cámara'),
                            ),
                            OutlinedButton.icon(
                              onPressed: _processingPhoto || _saving
                                  ? null
                                  : () => _pickAndCompress(ImageSource.gallery),
                              icon: const Icon(Icons.photo_library_outlined),
                              label: const Text('Galería'),
                            ),
                            if (_photo != null)
                              TextButton.icon(
                                onPressed: _saving
                                    ? null
                                    : () => setState(() => _photo = null),
                                icon: const Icon(Icons.delete_outline),
                                label: const Text('Quitar'),
                              ),
                          ],
                        ),
                        if (_processingPhoto) ...[
                          const SizedBox(height: 12),
                          const LinearProgressIndicator(),
                          const SizedBox(height: 6),
                          Text(
                            'Comprimiendo a máximo 1080p y 1 MB…',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                        const Divider(),
                        Text(
                          'Ubicación (opcional)',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _saving ? null : _requestLocation,
                          icon: Icon(
                            _location?.latitude == null
                                ? Icons.location_on_outlined
                                : Icons.location_on,
                          ),
                          label: Text(
                            _location?.locationName ??
                                (_location?.latitude == null
                                    ? 'Agregar ubicación'
                                    : '${_location!.latitude}, ${_location!.longitude}'),
                          ),
                        ),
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
                        : () => _save(calculation),
                    child: Text(_saving ? 'Guardando…' : 'Guardar en Librería'),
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
