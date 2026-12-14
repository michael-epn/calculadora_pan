import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/sync_status.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../domain/bread_collection.dart';
import '../domain/recipe.dart';

class LibraryBrowserPage extends ConsumerStatefulWidget {
  const LibraryBrowserPage({this.initialCollectionId, super.key});

  final String? initialCollectionId;

  @override
  ConsumerState<LibraryBrowserPage> createState() => _LibraryBrowserPageState();
}

class _LibraryBrowserPageState extends ConsumerState<LibraryBrowserPage> {
  final _searchController = TextEditingController();
  late String _selectedCollectionId;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _selectedCollectionId =
        widget.initialCollectionId ?? AppDatabase.allRecipesCollectionId;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _createCollection() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nueva colección'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Nombre'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Crear'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (!mounted || name == null) return;
    if (name.isEmpty) {
      _showMessage('Escribe un nombre para la colección.');
      return;
    }

    try {
      final collection = BreadCollection(
        userId: ref.read(firebaseAuthProvider).currentUser?.uid,
        name: name,
        syncStatus: SyncStatus.pendingCreate,
      );
      await ref.read(appDatabaseProvider).saveCollection(collection);
      ref.read(requestSynchronizationProvider)();
      if (mounted) setState(() => _selectedCollectionId = collection.id);
    } on Exception catch (error) {
      _showMessage('No se pudo crear la colección: $error');
    }
  }

  Future<void> _renameCollection(BreadCollection collection) async {
    final controller = TextEditingController(text: collection.name);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Renombrar colección'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Nombre'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (!mounted || name == null) return;
    if (name.isEmpty) {
      _showMessage('El nombre de la colección no puede estar vacío.');
      return;
    }

    try {
      await ref
          .read(appDatabaseProvider)
          .saveCollection(
            BreadCollection(
              id: collection.id,
              userId: collection.userId,
              name: name,
              recipeCount: collection.recipeCount,
              syncStatus: collection.syncStatus == SyncStatus.pendingCreate
                  ? SyncStatus.pendingCreate
                  : SyncStatus.pendingUpdate,
              createdAt: collection.createdAt,
              updatedAt: DateTime.now().toUtc(),
            ),
          );
      ref.read(requestSynchronizationProvider)();
    } on Exception catch (error) {
      _showMessage('No se pudo renombrar la colección: $error');
    }
  }

  Future<void> _deleteCollection(BreadCollection collection) async {
    final deleteRecipes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Eliminar “${collection.name}”?'),
        content: Text(
          collection.recipeCount == 0
              ? 'La colección se eliminará. No contiene recetas.'
              : 'La colección contiene ${collection.recipeCount} recetas. '
                    'Elige qué hacer con ellas.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          if (collection.recipeCount > 0)
            OutlinedButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Conservar recetas en Todas las recetas'),
            ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              collection.recipeCount > 0
                  ? 'Eliminar recetas definitivamente'
                  : 'Eliminar colección',
            ),
          ),
        ],
      ),
    );
    if (!mounted || deleteRecipes == null) return;

    try {
      await ref
          .read(appDatabaseProvider)
          .deleteCollection(collection.id, deleteRecipes: deleteRecipes);
      ref.read(requestSynchronizationProvider)();
      if (mounted && _selectedCollectionId == collection.id) {
        setState(
          () => _selectedCollectionId = AppDatabase.allRecipesCollectionId,
        );
      }
      _showMessage(
        deleteRecipes
            ? 'La colección y sus recetas se eliminaron.'
            : 'Las recetas se conservaron en Todas las recetas.',
      );
    } on Exception catch (error) {
      _showMessage('No se pudo eliminar la colección: $error');
    }
  }

  Future<void> _showCollectionManager() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _CollectionManagerSheet(
        onCreate: _createCollection,
        onRename: _renameCollection,
        onDelete: _deleteCollection,
      ),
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
    final recipesState = ref.watch(
      libraryRecipesProvider((_selectedCollectionId, _search)),
    );
    final collections =
        collectionsState.value
            ?.where((item) => item.id != AppDatabase.allRecipesCollectionId)
            .toList() ??
        const <BreadCollection>[];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Librería'),
        actions: [
          IconButton(
            tooltip: 'Gestionar colecciones',
            onPressed: _showCollectionManager,
            icon: const Icon(Icons.folder_open_outlined),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _search = value),
                decoration: InputDecoration(
                  labelText: 'Buscar recetas',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _search.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Limpiar búsqueda',
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _search = '');
                          },
                          icon: const Icon(Icons.clear),
                        ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 62,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: const Text('Todas las recetas'),
                      selected:
                          _selectedCollectionId ==
                          AppDatabase.allRecipesCollectionId,
                      onSelected: (_) => setState(
                        () => _selectedCollectionId =
                            AppDatabase.allRecipesCollectionId,
                      ),
                    ),
                  ),
                  for (final collection in collections)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: Text(collection.name),
                        selected: _selectedCollectionId == collection.id,
                        onSelected: (_) => setState(
                          () => _selectedCollectionId = collection.id,
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ActionChip(
                      avatar: const Icon(Icons.add, size: 18),
                      label: const Text('Nueva colección'),
                      onPressed: _createCollection,
                    ),
                  ),
                ],
              ),
            ),
          ),
          recipesState.when(
            data: (recipes) => recipes.isEmpty
                ? const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: Text('No hay recetas que coincidan.')),
                  )
                : SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                    sliver: SliverGrid(
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 360,
                            mainAxisExtent: 260,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                          ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => _RecipeCard(
                          recipe: recipes[index],
                          onTap: () =>
                              context.push('/recipe/${recipes[index].id}'),
                        ),
                        childCount: recipes.length,
                      ),
                    ),
                  ),
            error: (error, _) => SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Text('No se pudieron cargar las recetas: $error'),
              ),
            ),
            loading: () => const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({required this.recipe, required this.onTap});

  final Recipe recipe;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = AppTheme.colorsOf(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _RecipeImage(recipe: recipe, fit: BoxFit.cover),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${recipe.totalMassGrams.toStringAsFixed(0)} g',
                    style: AppTheme.tabularNumber(
                      textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecipeImage extends StatelessWidget {
  const _RecipeImage({required this.recipe, this.fit = BoxFit.cover});

  final Recipe recipe;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final localPath = recipe.localPhotoThumbnailPath ?? recipe.localPhotoPath;
    if (localPath != null) {
      return Image.file(
        File(localPath),
        fit: fit,
        errorBuilder: (context, error, stackTrace) =>
            _networkOrPlaceholder(context),
      );
    }
    return _networkOrPlaceholder(context);
  }

  Widget _networkOrPlaceholder(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    final url = recipe.photoUrl;
    if (url == null || url.isEmpty) {
      return ColoredBox(
        color: colors.softWash,
        child: Center(
          child: Icon(
            Icons.bakery_dining_outlined,
            size: 42,
            color: colors.primaryCrust,
          ),
        ),
      );
    }
    return CachedNetworkImage(
      imageUrl: url,
      fit: fit,
      placeholder: (context, url) =>
          const Center(child: CircularProgressIndicator()),
      errorWidget: (context, url, error) =>
          const Center(child: Icon(Icons.broken_image_outlined)),
    );
  }
}

class _CollectionManagerSheet extends ConsumerWidget {
  const _CollectionManagerSheet({
    required this.onCreate,
    required this.onRename,
    required this.onDelete,
  });

  final VoidCallback onCreate;
  final ValueChanged<BreadCollection> onRename;
  final ValueChanged<BreadCollection> onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collections =
        ref
            .watch(collectionsProvider)
            .value
            ?.where((item) => item.id != AppDatabase.allRecipesCollectionId)
            .toList() ??
        const <BreadCollection>[];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Gestionar colecciones',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            if (collections.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Text('Aún no has creado colecciones.'),
              )
            else
              SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.6,
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final collection in collections)
                      ListTile(
                        minVerticalPadding: 8,
                        leading: const Icon(Icons.folder_outlined),
                        title: Text(collection.name),
                        subtitle: Text('${collection.recipeCount} recetas'),
                        trailing: PopupMenuButton<String>(
                          tooltip: 'Acciones de colección',
                          onSelected: (action) {
                            if (action == 'rename') onRename(collection);
                            if (action == 'delete') onDelete(collection);
                          },
                          itemBuilder: (context) => const [
                            PopupMenuItem(
                              value: 'rename',
                              child: Text('Renombrar'),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text('Eliminar'),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add),
              label: const Text('Crear colección'),
            ),
          ],
        ),
      ),
    );
  }
}
