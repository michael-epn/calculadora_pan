import 'package:calculadora_pan/core/database/app_database.dart';
import 'package:calculadora_pan/core/providers.dart';
import 'package:calculadora_pan/features/calculator/domain/calculator_engine.dart';
import 'package:calculadora_pan/features/calculator/presentation/calculator_page.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget buildSubject() =>
      const ProviderScope(child: MaterialApp(home: CalculatorPage()));

  testWidgets('shows total flour input and the selected blend percentages', (
    tester,
  ) async {
    await tester.pumpWidget(buildSubject());

    final blendDropdown = find.byType(DropdownButtonFormField<String>).first;
    await tester.ensureVisible(blendDropdown);
    await tester.tap(blendDropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dos harinas (70/30)').last);
    await tester.pumpAndSettle();

    expect(find.text('Total de harina (g)'), findsOneWidget);
    expect(find.text('Harina principal (70%)'), findsOneWidget);
    expect(find.text('Harina secundaria (30%)'), findsOneWidget);
    expect(find.text('700.0 g'), findsOneWidget);
    expect(find.text('300.0 g'), findsOneWidget);

    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dos harinas (60/40)').last);
    await tester.pumpAndSettle();

    expect(find.text('Harina principal (60%)'), findsOneWidget);
    expect(find.text('Harina secundaria (40%)'), findsOneWidget);
    expect(find.text('600.0 g'), findsOneWidget);
    expect(find.text('400.0 g'), findsOneWidget);
  });

  testWidgets('shows and scales the creation result from a ×1 base', (
    tester,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
        child: const MaterialApp(home: CalculatorPage()),
      ),
    );

    final calculateButton = find.text('Calcular');
    await tester.dragUntilVisible(
      calculateButton,
      find.byType(ListView).first,
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();
    await tester.tap(calculateButton);
    await tester.pumpAndSettle();

    expect(find.text('Escalar lote'), findsOneWidget);
    expect(find.text('Tabla resumen'), findsOneWidget);
    expect(find.text('Cantidad (g)'), findsOneWidget);
    expect(find.text('Equivalencia (g)'), findsNothing);
    expect(find.text('Diagnóstico de hidratación'), findsOneWidget);
    final scaleChips = find.byType(ChoiceChip);
    expect(scaleChips, findsNWidgets(4));
    expect(find.textContaining('Mostrando lote ×1'), findsOneWidget);
    tester.widget<ChoiceChip>(scaleChips.at(2)).onSelected!(true);
    await tester.pumpAndSettle();
    expect(find.textContaining('Mostrando lote ×2'), findsOneWidget);
  });

  testWidgets('existing recipe form defers scaling and previews unit weights', (
    tester,
  ) async {
    await tester.pumpWidget(buildSubject());

    await tester.tap(find.text('Agregar receta'));
    await tester.pumpAndSettle();

    expect(find.text('Categoría de densidad'), findsNothing);
    expect(find.text('Escalar lote'), findsNothing);
    expect(find.text('Harina total deseada (g)'), findsNothing);

    final nameField = find.byWidgetPredicate(
      (widget) =>
          widget is TextField && widget.decoration?.labelText == 'Nombre',
    );
    await tester.enterText(nameField, 'Huevo');
    await tester.pump();
    expect(find.text('Marcar como harina'), findsNothing);

    final unitDropdown = find.byWidgetPredicate(
      (widget) => widget is DropdownButtonFormField<MeasurementUnit>,
    );
    await tester.tap(unitDropdown);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('unidad').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('unidad').last);
    await tester.pumpAndSettle();

    final unitWeightField = find.byWidgetPredicate(
      (widget) =>
          widget is TextField &&
          widget.decoration?.labelText == 'Peso por unidad (g)',
    );
    expect(tester.widget<TextField>(unitWeightField).controller?.text, '50.0');

    final amountField = find.byWidgetPredicate(
      (widget) =>
          widget is TextField && widget.decoration?.labelText == 'Cantidad',
    );
    await tester.enterText(amountField, '2');
    await tester.pump();
    expect(find.text('≈ 100.0 g'), findsOneWidget);

    await tester.ensureVisible(nameField);
    await tester.enterText(nameField, 'Agua');
    await tester.pump();
    await tester.ensureVisible(unitDropdown);
    await tester.tap(unitDropdown);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('ml').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('ml').last);
    await tester.pumpAndSettle();

    expect(find.text('Líquido (240 g/taza)'), findsOneWidget);
    expect(find.text('≈ 2.0 g'), findsOneWidget);
  });

  testWidgets(
    'caps combined fat percentage at 25% when two or three fats are selected',
    (tester) async {
      await tester.pumpWidget(buildSubject());

      // Default butter is 10%. Set butter to 15%.
      final butterField = find.widgetWithText(TextField, 'Mantequilla');
      await tester.ensureVisible(butterField);
      await tester.enterText(butterField, '15');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(find.textContaining('Grasa total: 15%'), findsOneWidget);

      // Select margarine (2nd fat): max available should be 10%.
      final margarineChip = find.widgetWithText(FilterChip, 'Margarina');
      await tester.ensureVisible(margarineChip);
      await tester.pumpAndSettle();
      await tester.tap(margarineChip);
      await tester.pump();

      expect(
        find.textContaining('Máximo disponible: 10% (límite combinado: 25%)'),
        findsOneWidget,
      );

      // Trying to type 12% in margarine must be rejected and keep total <= 25%.
      final margarineField = find.widgetWithText(TextField, 'Margarina');
      await tester.ensureVisible(margarineField);
      await tester.enterText(margarineField, '12');
      await tester.pump();

      expect(find.textContaining('Máximo disponible: 10.0%'), findsOneWidget);
      expect(find.textContaining('Grasa total: 15%'), findsOneWidget);

      // Typing 7% in margarine succeeds (total 22%).
      await tester.enterText(margarineField, '7');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(find.textContaining('Grasa total: 22%'), findsOneWidget);

      // Select shortening (3rd fat): max available should be 3%.
      final shorteningChip = find.widgetWithText(FilterChip, 'Manteca');
      await tester.ensureVisible(shorteningChip);
      await tester.pumpAndSettle();
      await tester.tap(shorteningChip);
      await tester.pump();

      expect(
        find.textContaining('Máximo disponible: 3% (límite combinado: 25%)'),
        findsOneWidget,
      );

      // Dragging shortening slider to the right end must clamp at 3% (total 25%).
      final shorteningSlider = find.byType(Slider).at(4);
      await tester.ensureVisible(shorteningSlider);
      await tester.drag(shorteningSlider, const Offset(400, 0));
      await tester.pump();

      expect(find.textContaining('Grasa total: 25%'), findsOneWidget);
    },
  );

  testWidgets('shows warning when total fat is below 10%', (tester) async {
    await tester.pumpWidget(buildSubject());

    final butterField = find.widgetWithText(TextField, 'Mantequilla');
    await tester.ensureVisible(butterField);
    await tester.enterText(butterField, '6');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(
      find.text('Falta 4% para alcanzar el mínimo de 10%.'),
      findsOneWidget,
    );
  });
}
