import 'package:material_ui/material_ui.dart';

/// Colores del estilo "relieve suave" que comparten todos los widgets.
/// El relieve se logra con dos sombras: una clara arriba a la izquierda y una
/// oscura abajo a la derecha. Son semitransparentes para que sirvan sobre el degradado.
class AppColors {
  AppColors._();

  // Fondo en degradado, de arriba hacia abajo
  static const fondoArriba = Color(0xFF151936);
  static const fondo = Color(0xFF2A2858);
  static const fondoAbajo = Color(0xFF4B3D72);

  static const sombraClara = Color(0x1AFFFFFF);
  static const sombraOscura = Color(0x4D0B0C24);

  static const texto = Color(0xFFEDEBFF);
  static const textoSuave = Color(0xFFA9ABD9);
  static const celeste = Color(0xFF7FD3F7);
  static const lavanda = Color(0xFFA394FF);
  static const ambar = Color(0xFFFFE7A3);
  static const error = Color(0xFFFFB86B);

  static const degradadoIgual = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [lavanda, Color(0xFF6EC8FF)],
  );

  /// Sombras de algo que sale del fondo (botones y tarjetas)
  static List<BoxShadow> relieve({double distancia = 5, double desenfoque = 12}) => [
        BoxShadow(
          color: sombraClara,
          offset: Offset(-distancia, -distancia),
          blurRadius: desenfoque,
        ),
        BoxShadow(
          color: sombraOscura,
          offset: Offset(distancia, distancia),
          blurRadius: desenfoque,
        ),
      ];

  /// Grosor de letra seminegrita para la letra Fredoka
  static const seminegrita = [FontVariation('wght', 600)];
}
