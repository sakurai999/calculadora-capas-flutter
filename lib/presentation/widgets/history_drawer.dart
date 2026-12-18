import 'package:material_ui/material_ui.dart';

import 'package:calculadora_capas/presentation/state/calculator_controller.dart';
import 'package:calculadora_capas/presentation/theme/app_colors.dart';

/// Panel lateral con el historial de operaciones (guarda al menos 30).
class HistoryDrawer extends StatelessWidget {
  const HistoryDrawer({super.key, required this.controller});

  final CalculatorController controller;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.fondo,
      child: SafeArea(
        // Se vuelve a dibujar cuando cambia el historial (por ejemplo, al borrarlo)
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final registros = controller.history;
            final total = registros.length;
            final titulo = total == 1
                ? 'Historial (1 operación)'
                : 'Historial ($total operaciones)';

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 12, 12),
                  child: Row(
                    children: [
                      const Icon(Icons.history_rounded, color: AppColors.lavanda),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          titulo,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            fontVariations: AppColors.seminegrita,
                            color: AppColors.texto,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: total == 0
                      ? const _HistorialVacio()
                      // ListView.builder solo dibuja las filas que se ven,
                      // por eso la lista se mueve fluida aunque haya 30 o 50
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                          itemCount: total,
                          itemBuilder: (context, i) {
                            final registro = registros[i];
                            return Container(
                              margin: const EdgeInsets.symmetric(vertical: 7),
                              decoration: BoxDecoration(
                                color: const Color(0x2EA394FF),
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: AppColors.relieve(distancia: 3, desenfoque: 7),
                              ),
                              child: Material(
                                type: MaterialType.transparency,
                                child: ListTile(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  title: Text(
                                    registro.expression,
                                    style: const TextStyle(color: AppColors.textoSuave),
                                  ),
                                  subtitle: Text(
                                    '= ${registro.result}',
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w600,
                                      fontVariations: AppColors.seminegrita,
                                      color: AppColors.texto,
                                    ),
                                  ),
                                  // Al tocarla, el resultado vuelve a la pantalla
                                  onTap: () {
                                    controller.onHistoryItemSelected(registro);
                                    Scaffold.of(context).closeEndDrawer();
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.celeste,
                      disabledForegroundColor: Colors.white38,
                    ),
                    onPressed: total == 0 ? null : controller.onClearHistory,
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: const Text('Borrar historial'),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HistorialVacio extends StatelessWidget {
  const _HistorialVacio();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.calculate_outlined, size: 48, color: AppColors.textoSuave),
          SizedBox(height: 10),
          Text(
            'Aún no hay operaciones',
            style: TextStyle(fontSize: 16, color: AppColors.textoSuave),
          ),
        ],
      ),
    );
  }
}
