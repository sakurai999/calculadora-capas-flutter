import 'package:material_ui/material_ui.dart';

import 'package:calculadora_capas/presentation/theme/app_colors.dart';

/// Botón en relieve que se repite en toda la botonera.
/// Al tocarlo se "hunde" en el fondo. No hace cuentas: solo avisa con onTap.
class CalcButton extends StatefulWidget {
  const CalcButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.backgroundColor,
    this.textColor,
    this.gradient,
    this.fontSize = 28,
    this.flex = 1,
  });

  final String label;
  final VoidCallback onTap;

  /// Si tiene ícono, se muestra el ícono en vez del texto (lo usa el botón de borrar).
  final IconData? icon;
  final Color? backgroundColor;
  final Color? textColor;

  /// Degradado en vez de color de fondo (lo usa el botón =).
  final Gradient? gradient;

  /// Tamaño de la letra (los operadores van más grandes).
  final double fontSize;

  /// Cuántos espacios ocupa en la fila. El 0 ocupa 2.
  final int flex;

  @override
  State<CalcButton> createState() => _CalcButtonState();
}

class _CalcButtonState extends State<CalcButton> {
  bool _presionado = false;

  void _cambiar(bool presionado) => setState(() => _presionado = presionado);

  @override
  Widget build(BuildContext context) {
    final colorTexto = widget.textColor ?? AppColors.texto;

    // Un degradado suave da la sensación de volumen: más claro arriba, más oscuro abajo.
    // Cuando está presionado se invierte, como si se hundiera.
    // Es semitransparente para que se vea el degradado del fondo.
    const claro = Color(0x38A394FF);
    const oscuro = Color(0x1A7B6FD6);
    final degradado = widget.gradient ??
        LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _presionado
              ? const [Color(0x330B0C24), claro]
              : [widget.backgroundColor ?? claro, oscuro],
        );

    return Expanded(
      flex: widget.flex,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Semantics(
          button: true,
          label: widget.label,
          child: GestureDetector(
            onTapDown: (_) => _cambiar(true),
            onTapUp: (_) => _cambiar(false),
            onTapCancel: () => _cambiar(false),
            onTap: widget.onTap,
            child: AnimatedScale(
              scale: _presionado ? 0.96 : 1,
              duration: const Duration(milliseconds: 90),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 90),
                // Tamaño mínimo cómodo para el dedo en Android
                constraints: const BoxConstraints(minHeight: 56),
                decoration: BoxDecoration(
                  gradient: degradado,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: _presionado
                      ? AppColors.relieve(distancia: 1.5, desenfoque: 4)
                      : AppColors.relieve(),
                ),
                child: Center(
                  child: widget.icon != null
                      ? Icon(widget.icon, color: colorTexto, size: 26)
                      : Text(
                          widget.label,
                          style: TextStyle(
                            fontSize: widget.fontSize,
                            fontWeight: FontWeight.w600,
                            fontVariations: AppColors.seminegrita,
                            color: colorTexto,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
