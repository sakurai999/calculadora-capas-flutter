import 'package:flutter/foundation.dart';

import '../../domain/enums/math_operator.dart';
import '../../domain/models/calculation_record.dart';
import '../../services/calculator_engine.dart';
import '../../services/history_service.dart';

class CalculatorController extends ChangeNotifier {
  final CalculatorEngine _engine;
  final HistoryService _historyService;

  CalculatorController({
    CalculatorEngine? engine,
    HistoryService? historyService,
  })  : _engine = engine ?? CalculatorEngine(),
        _historyService = historyService ?? HistoryService();

  // --- Variables de estado expuestas hacia la UI ---
  String _currentInput = '0';
  String _expressionPreview = '';
  String? _errorMessage;
  MathOperator? _selectedOperator;
  double? _firstOperand;

  // Banderas internas para controlar el flujo de escritura
  bool _shouldResetInput = false;
  bool _justCalculated = false;

  // Getters públicos
  String get currentInput => _currentInput;
  String get expressionPreview => _expressionPreview;
  String? get errorMessage => _errorMessage;
  MathOperator? get selectedOperator => _selectedOperator;
  double? get firstOperand => _firstOperand;
  List<CalculationRecord> get history => _historyService.allRecords;

  // --- Métodos de eventos para los botones de la UI ---

  /// 1. Concatena dígitos (0-9) evitando ceros múltiples a la izquierda.
  void onDigitPressed(String digit) {
    if (_errorMessage != null || _justCalculated || _shouldResetInput) {
      _currentInput = digit;
      _errorMessage = null;
      _justCalculated = false;
      _shouldResetInput = false;
    } else if (_currentInput == '0') {
      _currentInput = digit;
    } else {
      _currentInput += digit;
    }
    notifyListeners();
  }

  /// 2. Agrega punto decimal "." solo si no existe ya en el número actual.
  void onDecimalPressed() {
    if (_errorMessage != null || _justCalculated || _shouldResetInput) {
      _currentInput = '0.';
      _errorMessage = null;
      _justCalculated = false;
      _shouldResetInput = false;
      notifyListeners();
      return;
    }

    if (!_currentInput.contains('.')) {
      _currentInput += '.';
      notifyListeners();
    }
  }

  /// 3. Selecciona el operador (+, -, ×, ÷, ^) y prepara el segundo operando.
  void onOperatorPressed(MathOperator operator) {
    if (_errorMessage != null) {
      _errorMessage = null;
    }

    // Si cambia de operador antes de escribir el segundo número,
    // se actualiza el operador sin perder el primer operando.
    if (_selectedOperator != null && _shouldResetInput && !_justCalculated) {
      _selectedOperator = operator;
      _expressionPreview =
          '${_formatOperand(_firstOperand!)} ${_operatorSymbol(operator)}';
      notifyListeners();
      return;
    }

    // Si ya había una operación pendiente y se escribió el segundo número,
    // primero se resuelve esa operación (2 + 3 + 4 = da 9, no 7).
    if (_selectedOperator != null && _firstOperand != null && !_shouldResetInput) {
      onEqualsPressed();
      if (_errorMessage != null) return;
    }

    final parsed = double.tryParse(_currentInput);
    if (parsed == null) return;

    _firstOperand = parsed;
    _selectedOperator = operator;
    _expressionPreview =
        '${_formatOperand(_firstOperand!)} ${_operatorSymbol(operator)}';
    _shouldResetInput = true;
    _justCalculated = false;
    notifyListeners();
  }

  /// 4. Evalúa la operación, formatea el resultado y guarda en el historial.
  void onEqualsPressed() {
    final secondOperand = double.tryParse(_currentInput);
    if (_firstOperand == null ||
        _selectedOperator == null ||
        secondOperand == null) {
      return;
    }

    final opSymbol = _operatorSymbol(_selectedOperator!);
    final fullExpression =
        '${_formatOperand(_firstOperand!)} $opSymbol ${_formatOperand(secondOperand)}';

    try {
      final result = _engine.evaluate(
        firstOperand: _firstOperand!,
        operator: _selectedOperator!,
        secondOperand: secondOperand,
      );
      final formattedResult = _engine.formatNumber(result);
      final now = DateTime.now();

      _historyService.addRecord(
        CalculationRecord(
          id: now.microsecondsSinceEpoch.toString(),
          expression: fullExpression,
          result: formattedResult,
          timestamp: now,
        ),
      );

      _expressionPreview = '$fullExpression =';
      _currentInput = formattedResult;
      _firstOperand = result;
      _selectedOperator = null;
      _errorMessage = null;
      _shouldResetInput = true;
      _justCalculated = true;
    } catch (e) {
      _errorMessage = e is ArgumentError
          ? e.message.toString()
          : e.toString().replaceFirst('Exception: ', '');
      _expressionPreview = fullExpression;
      _shouldResetInput = true;
      // Después de un error se empieza de cero, sin arrastrar la operación fallida
      _firstOperand = null;
      _selectedOperator = null;
    }

    notifyListeners();
  }

  /// 5. Botón C / AC: Restablece todo el estado.
  void onClearAll() {
    _currentInput = '0';
    _firstOperand = null;
    _selectedOperator = null;
    _expressionPreview = '';
    _errorMessage = null;
    _shouldResetInput = false;
    _justCalculated = false;
    notifyListeners();
  }

  /// 6. Botón ⌫: Elimina el último carácter o vuelve a "0".
  void onBackspace() {
    if (_errorMessage != null) {
      onClearAll();
      return;
    }

    if (_justCalculated || _shouldResetInput) {
      return;
    }

    if (_currentInput.length > 1) {
      _currentInput = _currentInput.substring(0, _currentInput.length - 1);
    } else {
      _currentInput = '0';
    }
    notifyListeners();
  }

  /// 7a. Reutiliza el resultado de un registro previo del historial.
  void onHistoryItemSelected(CalculationRecord record) {
    _currentInput = record.result;
    _expressionPreview = record.expression;
    _errorMessage = null;
    _selectedOperator = null;
    _firstOperand = double.tryParse(record.result);
    _shouldResetInput = false;
    _justCalculated = true;
    notifyListeners();
  }

  /// 7b. Limpia todo el historial de operaciones.
  void onClearHistory() {
    _historyService.clearHistory();
    notifyListeners();
  }

  // --- Helpers internos ---

  String _formatOperand(double value) => _engine.formatNumber(value);

  String _operatorSymbol(MathOperator operator) {
    switch (operator) {
      case MathOperator.add:
        return '+';
      case MathOperator.subtract:
        return '-';
      case MathOperator.multiply:
        return '×';
      case MathOperator.divide:
        return '÷';
      case MathOperator.power:
        return '^';
    }
  }
}