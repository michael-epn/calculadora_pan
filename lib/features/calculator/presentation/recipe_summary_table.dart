import 'package:material_ui/material_ui.dart';

import '../domain/calculator_engine.dart';

class RecipeSummaryTable extends StatelessWidget {
  const RecipeSummaryTable({
    required this.rows,
    required this.existingRecipe,
    super.key,
  });

  final List<RecipeSummaryRow> rows;
  final bool existingRecipe;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: DataTable(
      columns: [
        const DataColumn(label: Text('Ingrediente')),
        const DataColumn(label: Text('%')),
        if (existingRecipe) const DataColumn(label: Text('Original')),
        DataColumn(
          label: Text(existingRecipe ? 'Equivalencia (g)' : 'Cantidad (g)'),
        ),
      ],
      rows: [
        for (final row in rows)
          DataRow(
            cells: [
              DataCell(Text(row.ingredientName)),
              DataCell(Text('${row.bakerPercent.toStringAsFixed(1)}%')),
              if (existingRecipe)
                DataCell(
                  Text(
                    row.originalAmount == null
                        ? '—'
                        : '${row.originalAmount!.toStringAsFixed(2)} '
                              '${row.originalUnit ?? ''}'.trim(),
                  ),
                ),
              DataCell(Text(row.baseGrams.toStringAsFixed(1))),
            ],
          ),
      ],
    ),
  );
}
