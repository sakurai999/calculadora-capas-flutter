import 'package:material_ui/material_ui.dart';

import 'package:calculadora_capas/presentation/state/calculator_controller.dart';
import 'package:calculadora_capas/presentation/theme/app_colors.dart';
import 'package:calculadora_capas/presentation/widgets/display_panel.dart';
import 'package:calculadora_capas/presentation/widgets/history_drawer.dart';
import 'package:calculadora_capas/presentation/widgets/keypad_grid.dart';

/// Pantalla principal: junta la pantalla de números, la botonera y el historial.
class CalculatorScreen extends StatefulWidget {
  /// Se puede pasar un controlador ya creado (lo usan las pruebas).
  const CalculatorScreen({super.key, this.controller});

  final CalculatorController? controller;

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  late final CalculatorController _controller =
      widget.controller ?? CalculatorController();

  @override
  void dispose() {
    // Solo se libera si lo creó esta pantalla
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.fondoArriba,
            AppColors.fondo,
            AppColors.fondoAbajo,
          ],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
          centerTitle: true,
          title: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.auto_awesome, color: AppColors.lavanda, size: 22),
              SizedBox(width: 8),
              Text(
                'Calculadora',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  fontVariations: AppColors.seminegrita,
                  letterSpacing: 0.5,
                  color: AppColors.texto,
                ),
              ),
            ],
          ),
          actions: [
            // Builder da un context que está dentro del Scaffold para poder abrir el panel
            Builder(
              builder: (context) => IconButton(
                icon: const Icon(Icons.history_rounded, color: AppColors.texto),
                tooltip: 'Historial',
                onPressed: () => Scaffold.of(context).openEndDrawer(),
              ),
            ),
          ],
        ),
        endDrawer: HistoryDrawer(controller: _controller),
        body: SafeArea(
          child: Column(
            children: [
              // El espacio que sobra se reparte: un poco arriba y el resto para la botonera
              const Spacer(),
              // Solo la pantalla de números se vuelve a dibujar con cada botón;
              // la botonera no cambia, así la app se mantiene fluida
              ListenableBuilder(
                listenable: _controller,
                builder: (context, _) => DisplayPanel(
                  expressionPreview: _controller.expressionPreview,
                  currentInput: _controller.currentInput,
                  errorMessage: _controller.errorMessage,
                ),
              ),
              Expanded(flex: 3, child: KeypadGrid(controller: _controller)),
            ],
          ),
        ),
      ),
    );
  }
}
