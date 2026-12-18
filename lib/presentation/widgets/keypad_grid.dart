import 'package:material_ui/material_ui.dart';

import 'package:calculadora_capas/domain/enums/math_operator.dart';
import 'package:calculadora_capas/presentation/state/calculator_controller.dart';
import 'package:calculadora_capas/presentation/theme/app_colors.dart';
import 'package:calculadora_capas/presentation/widgets/calc_button.dart';

/// Botonera completa con las 5 operaciones.
/// Cada botón solo le avisa al controlador; las cuentas se hacen en la capa de servicios.
class KeypadGrid extends StatelessWidget {
  const KeypadGrid({super.key, required this.controller});

  final CalculatorController controller;

  Widget _numero(String digito) {
    return CalcButton(
      key: ValueKey('tecla_$digito'),
      label: digito,
      onTap: () => controller.onDigitPressed(digito),
    );
  }

  Widget _operador(MathOperator operador) {
    return CalcButton(
      key: ValueKey('tecla_${operador.name}'),
      label: operador.symbol,
      textColor: AppColors.celeste,
      fontSize: 36,
      onTap: () => controller.onOperatorPressed(operador),
    );
  }

  Widget _fila(List<Widget> botones) {
    return Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: botones,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      child: Column(
        children: [
          _fila([
            CalcButton(
              key: const ValueKey('tecla_limpiar'),
              label: 'C',
              textColor: AppColors.ambar,
              onTap: controller.onClearAll,
            ),
            CalcButton(
              key: const ValueKey('tecla_borrar'),
              label: 'Borrar',
              icon: Icons.backspace_outlined,
              textColor: AppColors.ambar,
              onTap: controller.onBackspace,
            ),
            _operador(MathOperator.power),
            _operador(MathOperator.divide),
          ]),
          _fila([_numero('7'), _numero('8'), _numero('9'), _operador(MathOperator.multiply)]),
          _fila([_numero('4'), _numero('5'), _numero('6'), _operador(MathOperator.subtract)]),
          _fila([_numero('1'), _numero('2'), _numero('3'), _operador(MathOperator.add)]),
          _fila([
            CalcButton(
              key: const ValueKey('tecla_0'),
              label: '0',
              flex: 2,
              onTap: () => controller.onDigitPressed('0'),
            ),
            CalcButton(
              key: const ValueKey('tecla_punto'),
              label: '.',
              onTap: controller.onDecimalPressed,
            ),
            CalcButton(
              key: const ValueKey('tecla_igual'),
              label: '=',
              gradient: AppColors.degradadoIgual,
              textColor: Colors.white,
              fontSize: 36,
              onTap: controller.onEqualsPressed,
            ),
          ]),
        ],
      ),
    );
  }
}
