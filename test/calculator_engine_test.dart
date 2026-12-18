import 'package:calculadora_capas/domain/enums/math_operator.dart';
import 'package:calculadora_capas/domain/models/calculation_record.dart';
import 'package:calculadora_capas/services/calculator_engine.dart';
import 'package:calculadora_capas/services/history_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final engine = CalculatorEngine();

  double calc(double a, MathOperator op, double b) =>
      engine.evaluate(firstOperand: a, operator: op, secondOperand: b);

  HistoryService historyWith(int count) {
    final history = HistoryService();
    for (var i = 1; i <= count; i++) {
      history.addRecord(CalculationRecord(
        id: '$i',
        expression: '$i + 0',
        result: '$i',
        timestamp: DateTime.now(),
      ));
    }
    return history;
  }

  test('resuelve las 5 operaciones', () {
    expect(calc(5, MathOperator.add, 3), 8);
    expect(calc(5, MathOperator.subtract, 3), 2);
    expect(calc(5, MathOperator.multiply, 3), 15);
    expect(calc(10, MathOperator.divide, 4), 2.5);
    expect(calc(2, MathOperator.power, 3), 8);
  });

  test('controla la división entre cero', () {
    expect(() => calc(5, MathOperator.divide, 0), throwsArgumentError);
  });

  test('controla potencias no válidas', () {
    expect(() => calc(-4, MathOperator.power, 0.5), throwsArgumentError);
    expect(() => calc(10, MathOperator.power, 999), throwsArgumentError);
  });

  test('formatea los números', () {
    expect(engine.formatNumber(8.0), '8');
    expect(engine.formatNumber(8.5), '8.5');
    expect(engine.formatNumber(0.1 + 0.2), '0.3');
  });

  test('conserva al menos 30 de 35 operaciones', () {
    final history = historyWith(35);
    expect(history.allRecords.length,
        greaterThanOrEqualTo(HistoryService.minGuaranteedCapacity));
    expect(history.allRecords.first.result, '35');
  });

  test('no pasa de 50 operaciones y se puede limpiar', () {
    final history = historyWith(60);
    expect(history.allRecords.length, HistoryService.maxCapacity);
    history.clearHistory();
    expect(history.allRecords, isEmpty);
  });
}