import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';

class RecipeDetailPage extends ConsumerWidget {
  const RecipeDetailPage({required this.recipeId, super.key});

  final String recipeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipe = ref.watch(recipeProvider(recipeId));
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle de receta')),
      body: recipe.when(
        data: (item) => item == null
            ? const Center(child: Text('No se encontró la receta.'))
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    item.title,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(item.notes ?? 'Sin notas'),
                  const SizedBox(height: 20),
                  Text(
                    'Ingredientes',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  for (final ingredient in item.ingredientsList)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(ingredient.name),
                      trailing: Text(
                        '${ingredient.grams.toStringAsFixed(1)} g',
                      ),
                    ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Masa total'),
                    trailing: Text(
                      '${item.totalMassGrams.toStringAsFixed(1)} g',
                    ),
                  ),
                  if (item.locationName case final location?)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.place_outlined),
                      title: Text(location),
                    ),
                ],
              ),
        error: (error, _) =>
            Center(child: Text('No se pudo cargar la receta: $error')),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
