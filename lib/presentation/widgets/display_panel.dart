import 'package:material_ui/material_ui.dart';

import 'package:calculadora_capas/presentation/theme/app_colors.dart';

/// Pantalla de arriba de la calculadora, hundida en el fondo.
/// Arriba, en pequeño: la operación que se está armando (por ejemplo "3 ^ 4").
/// Abajo, en grande: el número que se escribe, el resultado o el error.
class DisplayPanel extends StatelessWidget {
  const DisplayPanel({
    super.key,
    required this.expressionPreview,
    required this.currentInput,
    this.errorMessage,
  });

  final String expressionPreview;
  final String currentInput;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final hayError = errorMessage != null;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(18, 8, 18, 16),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        // Más oscuro arriba y más claro abajo: así parece hundida
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0x800B0C24), Color(0x400B0C24)],
        ),
        border: Border.all(color: const Color(0x33000000), width: 1.5),
        // Sombras al revés que en los botones: la oscura arriba y la clara abajo
        boxShadow: const [
          BoxShadow(color: AppColors.sombraOscura, offset: Offset(-3, -3), blurRadius: 8),
          BoxShadow(color: AppColors.sombraClara, offset: Offset(3, 3), blurRadius: 8),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // FittedBox achica el texto si no cabe, así los números largos no se salen
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              // Un espacio para que la línea no desaparezca cuando está vacía
              expressionPreview.isEmpty ? ' ' : expressionPreview,
              style: const TextStyle(fontSize: 22, color: AppColors.textoSuave),
            ),
          ),
          const SizedBox(height: 8),
          // Altura fija: así la botonera no salta cuando aparece un error
          SizedBox(
            height: 78,
            child: Align(
              alignment: Alignment.centerRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  hayError ? errorMessage! : currentInput,
                  style: TextStyle(
                    fontSize: hayError ? 30 : 64,
                    fontWeight: FontWeight.w600,
                    fontVariations: AppColors.seminegrita,
                    color: hayError ? AppColors.error : AppColors.texto,
                    // Brillo suave alrededor del número
                    shadows: [
                      Shadow(
                        color: AppColors.celeste.withValues(alpha: 0.45),
                        blurRadius: 14,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
