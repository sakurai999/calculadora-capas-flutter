enum MathOperator {
  add('+', 'Suma', 1),
  subtract('-', 'Resta', 1),
  multiply('×', 'Multiplicación', 2),
  divide('÷', 'División', 2),
  power('^', 'Potencia', 3);

  final String symbol;
  final String label;
  final int precedence;

  const MathOperator(this.symbol, this.label, this.precedence);

  static MathOperator fromSymbol(String symbol) {
    for (final operator in MathOperator.values) {
      if (operator.symbol == symbol) {
        return operator;
      }
    }
    throw ArgumentError('Operador matemático no soportado: $symbol');
  }
}