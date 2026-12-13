import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/sync_status.dart';
import '../../../core/providers.dart';
import '../domain/recipe.dart';

class CollectionDetailPage extends ConsumerWidget {
  const CollectionDetailPage({required this.collectionId, super.key});

  final String collectionId;

  Future<void> _createRecipe(BuildContext context, WidgetRef ref) async {
    final titleController = TextEditingController();
    final flourController = TextEditingController();
    final waterController = TextEditingController();
    final title = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nueva receta'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Nombre'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: flourController,
                decoration: const InputDecoration(labelText: 'Harina (g)'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: waterController,
                decoration: const InputDecoration(labelText: 'Agua (g)'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(context, titleController.text.trim()),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    final flour = double.tryParse(flourController.text.trim());
    final water = double.tryParse(waterController.text.trim());
    titleController.dispose();
    flourController.dispose();
    waterController.dispose();
    if (!context.mounted || title == null) return;
    if (title.isEmpty ||
        flour == null ||
        flour <= 0 ||
        water == null ||
        water < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Completa el nombre y pesos válidos.')),
      );
      return;
    }

    final total = flour + water;
    try {
      await ref
          .read(appDatabaseProvider)
          .saveRecipe(
            Recipe(
              collectionId: collectionId,
              title: title,
              mode: RecipeMode.fromScratch,
              ingredientsList: [
                RecipeIngredient(name: 'Harina', grams: flour),
                RecipeIngredient(name: 'Agua', grams: water),
              ],
              yieldConfig: YieldConfig(
                type: YieldType.byWeight,
                targetValue: total,
                unit: 'g',
              ),
              totalMassGrams: total,
              syncStatus: SyncStatus.pendingCreate,
            ),
          );
    } on Exception catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo guardar la receta: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipes = ref.watch(recipesProvider(collectionId));
    return Scaffold(
      appBar: AppBar(title: const Text('Recetas')),
      body: recipes.when(
        data: (items) => items.isEmpty
            ? const Center(child: Text('Aún no hay recetas en esta colección.'))
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final recipe in items)
                    Card(
                      child: ListTile(
                        minVerticalPadding: 12,
                        leading: const Icon(Icons.menu_book_outlined),
                        title: Text(recipe.title),
                        subtitle: Text(
                          '${recipe.totalMassGrams.toStringAsFixed(0)} g',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/recipe/${recipe.id}'),
                      ),
                    ),
                ],
              ),
        error: (error, _) =>
            Center(child: Text('No se pudieron cargar las recetas: $error')),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createRecipe(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Receta'),
      ),
    );
  }
}
