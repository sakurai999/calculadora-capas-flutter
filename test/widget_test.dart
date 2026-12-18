import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:calculadora_capas/domain/enums/math_operator.dart';
import 'package:calculadora_capas/main.dart';
import 'package:calculadora_capas/presentation/screens/calculator_screen.dart';
import 'package:calculadora_capas/presentation/state/calculator_controller.dart';

void main() {
  Future<void> tocar(WidgetTester tester, String tecla) async {
    await tester.tap(find.byKey(ValueKey('tecla_$tecla')));
    await tester.pump();
  }

  // Hace 30 sumas (1 + 1, 2 + 1, ... 30 + 1) directamente con el controlador
  CalculatorController controladorCon30Operaciones() {
    final controller = CalculatorController();
    for (var i = 1; i <= 30; i++) {
      controller.onDigitPressed('$i');
      controller.onOperatorPressed(MathOperator.add);
      controller.onDigitPressed('1');
      controller.onEqualsPressed();
      controller.onClearAll();
    }
    return controller;
  }

  Future<void> abrirHistorial(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Historial'));
    await tester.pumpAndSettle();
  }

  testWidgets('resuelve 2 ^ 8 tocando los botones', (tester) async {
    await tester.pumpWidget(const CalculadoraApp());

    await tocar(tester, '2');
    await tocar(tester, 'power');
    await tocar(tester, '8');
    await tocar(tester, 'igual');

    expect(find.text('256'), findsOneWidget);
    expect(find.text('2 ^ 8 ='), findsOneWidget);
  });

  testWidgets('encadena operaciones: 2 + 3 + 4 = da 9', (tester) async {
    await tester.pumpWidget(const CalculadoraApp());

    await tocar(tester, '2');
    await tocar(tester, 'add');
    await tocar(tester, '3');
    await tocar(tester, 'add');
    await tocar(tester, '4');
    await tocar(tester, 'igual');

    expect(find.text('9'), findsNWidgets(2)); // el resultado y la tecla 9
    expect(find.text('5 + 4 ='), findsOneWidget);
  });

  testWidgets('muestra el error al dividir entre cero', (tester) async {
    await tester.pumpWidget(const CalculadoraApp());

    await tocar(tester, '5');
    await tocar(tester, 'divide');
    await tocar(tester, '0');
    await tocar(tester, 'igual');

    expect(find.text('No se puede dividir entre cero'), findsOneWidget);
  });

  testWidgets('el historial muestra las 30 operaciones', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: CalculatorScreen(controller: controladorCon30Operaciones())),
    );
    await abrirHistorial(tester);

    expect(find.text('Historial (30 operaciones)'), findsOneWidget);

    // La más antigua queda al final: se baja por la lista hasta encontrarla
    await tester.scrollUntilVisible(
      find.text('1 + 1'),
      300,
      scrollable: find.descendant(
        of: find.byType(Drawer),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text('1 + 1'), findsOneWidget);
  });

  testWidgets('al tocar una operación del historial vuelve a la pantalla', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: CalculatorScreen(controller: controladorCon30Operaciones())),
    );
    await abrirHistorial(tester);

    await tester.tap(find.text('30 + 1'));
    await tester.pumpAndSettle();

    expect(find.byType(Drawer), findsNothing);
    expect(find.text('31'), findsOneWidget);
  });
}
