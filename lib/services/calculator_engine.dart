import 'dart:math';

import '../domain/enums/math_operator.dart';

class CalculatorEngine {
  double evaluate({
    required double firstOperand,
    required MathOperator operator,
    required double secondOperand,
  }) {
    final double result;

    switch (operator) {
      case MathOperator.add:
        result = firstOperand + secondOperand;
      case MathOperator.subtract:
        result = firstOperand - secondOperand;
      case MathOperator.multiply:
        result = firstOperand * secondOperand;
      case MathOperator.divide:
        if (secondOperand == 0) {
          throw ArgumentError('No se puede dividir entre cero');
        }
        result = firstOperand / secondOperand;
      case MathOperator.power:
        result = pow(firstOperand, secondOperand).toDouble();
    }

    // Ejemplos: raíz de un negativo (NaN) o un número gigante (infinito)
    if (result.isNaN || result.isInfinite) {
      throw ArgumentError('Resultado no válido');
    }
    return result;
  }

  String formatNumber(double value) {
    if (value.isNaN || value.isInfinite) return 'Error';
    if (value == 0) return '0'; // evita mostrar "-0"

    // Redondea decimales para que 0.1 + 0.2 muestre 0.3
    final isInteger = value == value.truncateToDouble();
    final clean =
        isInteger ? value : double.parse(value.toStringAsPrecision(12));

    final text = clean.toString();
    return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
  }
}