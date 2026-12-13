import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../domain/calculation_cache_item.dart';

class CalculatorPage extends ConsumerStatefulWidget {
  const CalculatorPage({super.key});

  @override
  ConsumerState<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends ConsumerState<CalculatorPage> {
  static const _ingredientNames = ['Harina', 'Agua', 'Sal', 'Levadura'];
  final _formKey = GlobalKey<FormState>();
  late final List<TextEditingController> _controllers;
  double? _totalMass;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(4, (_) => TextEditingController());
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _calculate() async {
    if (!_formKey.currentState!.validate()) return;

    final grams = _controllers
        .map(
          (controller) =>
              double.parse(controller.text.trim().replaceAll(',', '.')),
        )
        .toList();
    if (grams.first <= 0) {
      _showMessage('La harina debe ser mayor que 0 g.');
      return;
    }

    final total = grams.fold<double>(0, (sum, value) => sum + value);
    final item = CalculationCacheItem(
      mode: 'fromScratch',
      inputSnapshotJson: jsonEncode({
        for (var index = 0; index < grams.length; index++)
          _ingredientNames[index].toLowerCase(): grams[index],
      }),
      resultSnapshotJson: jsonEncode({'totalMassGrams': total}),
    );

    try {
      await ref.read(appDatabaseProvider).saveCalculation(item);
      if (mounted) setState(() => _totalMass = total);
    } on Exception catch (error) {
      _showMessage('No se pudo guardar el cálculo: $error');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(recentCalculationsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Calculadora')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Masa de pan', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          const Text(
            'Ingresa cada ingrediente en gramos. El cálculo se guarda en este dispositivo.',
          ),
          const SizedBox(height: 20),
          Form(
            key: _formKey,
            child: Column(
              children: [
                for (var index = 0; index < _ingredientNames.length; index++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TextFormField(
                      controller: _controllers[index],
                      decoration: InputDecoration(
                        labelText: '${_ingredientNames[index]} (g)',
                        suffixText: 'g',
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                      ],
                      validator: (value) {
                        final parsed = double.tryParse(
                          (value ?? '').trim().replaceAll(',', '.'),
                        );
                        return parsed == null || parsed < 0
                            ? 'Ingresa un peso válido.'
                            : null;
                      },
                    ),
                  ),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _calculate,
                    icon: const Icon(Icons.calculate_outlined),
                    label: const Text('Calcular y guardar'),
                  ),
                ),
              ],
            ),
          ),
          if (_totalMass != null) ...[
            const SizedBox(height: 20),
            Card(
              child: ListTile(
                leading: const Icon(Icons.scale_outlined),
                title: const Text('Masa total'),
                trailing: Text(
                  '${_totalMass!.toStringAsFixed(1)} g',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          Text(
            'Cálculos recientes',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          history.when(
            data: (items) => items.isEmpty
                ? const Text('Tus últimos 15 cálculos aparecerán aquí.')
                : Column(
                    children: [
                      for (final item in items)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.history),
                          title: Text(
                            '${(jsonDecode(item.resultSnapshotJson) as Map<String, dynamic>)['totalMassGrams']} g',
                          ),
                          subtitle: Text(
                            MaterialLocalizations.of(context)
                                .formatShortDate(item.timestamp.toLocal()),
                          ),
                        ),
                    ],
                  ),
            error: (error, _) => Text('No se pudo cargar el historial: $error'),
            loading: () => const Center(child: CircularProgressIndicator()),
          ),
        ],
      ),
    );
  }
}
