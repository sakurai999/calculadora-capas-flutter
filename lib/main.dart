import 'package:flutter/material.dart';

// Si ya tienes tu pantalla/widget principal de la calculadora en lib/,
// impórtalo aquí (por ejemplo: import 'package:calculadora_capas/presentation/pages/calculator_page.dart';)
// y pásalo a `home:` en `CalculadoraApp`.

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CalculadoraApp());
}

class CalculadoraApp extends StatelessWidget {
  const CalculadoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculadora por Capas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      // Reemplaza CalculadoraBasicaPage() por el widget principal de tu calculadora en capas
      home: const CalculadoraBasicaPage(),
    );
  }
}

class CalculadoraBasicaPage extends StatefulWidget {
  const CalculadoraBasicaPage({super.key});

  @override
  State<CalculadoraBasicaPage> createState() => _CalculadoraBasicaPageState();
}

class _CalculadoraBasicaPageState extends State<CalculadoraBasicaPage> {
  String _display = '0';
  double? _primerOperando;
  String? _operador;
  bool _limpiarEnSiguienteEntrada = false;

  void _onNumeroPressed(String digito) {
    setState(() {
      if (_display == '0' || _limpiarEnSiguienteEntrada) {
        _display = digito == '.' ? '0.' : digito;
        _limpiarEnSiguienteEntrada = false;
        return;
      }
      if (digito == '.' && _display.contains('.')) {
        return;
      }
      _display += digito;
    });
  }

  void _onOperadorPressed(String op) {
    final valorActual = double.tryParse(_display);
    if (valorActual == null) return;

    setState(() {
      if (_primerOperando != null && _operador != null && !_limpiarEnSiguienteEntrada) {
        _display = _formatearNumero(_calcular(_primerOperando!, valorActual, _operador!));
      }
      _primerOperando = double.tryParse(_display);
      _operador = op;
      _limpiarEnSiguienteEntrada = true;
    });
  }

  void _onIgualPressed() {
    if (_primerOperando == null || _operador == null) return;
    final segundoOperando = double.tryParse(_display);
    if (segundoOperando == null) return;

    setState(() {
      _display = _formatearNumero(_calcular(_primerOperando!, segundoOperando, _operador!));
      _primerOperando = null;
      _operador = null;
      _limpiarEnSiguienteEntrada = true;
    });
  }

  void _onLimpiarPressed() {
    setState(() {
      _display = '0';
      _primerOperando = null;
      _operador = null;
      _limpiarEnSiguienteEntrada = false;
    });
  }

  void _onBorrarPressed() {
    if (_limpiarEnSiguienteEntrada) {
      _onLimpiarPressed();
      return;
    }
    setState(() {
      if (_display.length <= 1 || (_display.length == 2 && _display.startsWith('-'))) {
        _display = '0';
      } else {
        _display = _display.substring(0, _display.length - 1);
      }
    });
  }

  double _calcular(double a, double b, String op) {
    switch (op) {
      case '+':
        return a + b;
      case '-':
        return a - b;
      case '×':
        return a * b;
      case '÷':
        return b == 0 ? double.nan : a / b;
      default:
        return b;
    }
  }

  String _formatearNumero(double valor) {
    if (valor.isNaN || valor.isInfinite) {
      return 'Error';
    }
    if (valor == valor.roundToDouble()) {
      return valor.toInt().toString();
    }
    return valor.toStringAsFixed(6).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  Widget _construirBoton(
      String texto, {
        Color? fondo,
        Color? textoColor,
        required VoidCallback onPressed,
      }) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: FilledButton.tonal(
          style: FilledButton.styleFrom(
            backgroundColor: fondo ?? scheme.surfaceContainerHighest,
            foregroundColor: textoColor ?? scheme.onSurface,
            padding: const EdgeInsets.symmetric(vertical: 20),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          onPressed: onPressed,
          child: Text(
            texto,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculadora por Capas'),
        backgroundColor: scheme.inversePrimary,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                alignment: Alignment.bottomRight,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (_primerOperando != null && _operador != null)
                      Text(
                        '${_formatearNumero(_primerOperando!)} $_operador',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      reverse: true,
                      child: Text(
                        _display,
                        style: Theme.of(context).textTheme.displayMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                children: [
                  Row(
                    children: [
                      _construirBoton('C', fondo: scheme.errorContainer, textoColor: scheme.onErrorContainer, onPressed: _onLimpiarPressed),
                      _construirBoton('⌫', onPressed: _onBorrarPressed),
                      _construirBoton('÷', fondo: scheme.primaryContainer, textoColor: scheme.onPrimaryContainer, onPressed: () => _onOperadorPressed('÷')),
                      _construirBoton('×', fondo: scheme.primaryContainer, textoColor: scheme.onPrimaryContainer, onPressed: () => _onOperadorPressed('×')),
                    ],
                  ),
                  Row(
                    children: [
                      _construirBoton('7', onPressed: () => _onNumeroPressed('7')),
                      _construirBoton('8', onPressed: () => _onNumeroPressed('8')),
                      _construirBoton('9', onPressed: () => _onNumeroPressed('9')),
                      _construirBoton('-', fondo: scheme.primaryContainer, textoColor: scheme.onPrimaryContainer, onPressed: () => _onOperadorPressed('-')),
                    ],
                  ),
                  Row(
                    children: [
                      _construirBoton('4', onPressed: () => _onNumeroPressed('4')),
                      _construirBoton('5', onPressed: () => _onNumeroPressed('5')),
                      _construirBoton('6', onPressed: () => _onNumeroPressed('6')),
                      _construirBoton('+', fondo: scheme.primaryContainer, textoColor: scheme.onPrimaryContainer, onPressed: () => _onOperadorPressed('+')),
                    ],
                  ),
                  Row(
                    children: [
                      _construirBoton('1', onPressed: () => _onNumeroPressed('1')),
                      _construirBoton('2', onPressed: () => _onNumeroPressed('2')),
                      _construirBoton('3', onPressed: () => _onNumeroPressed('3')),
                      _construirBoton('=', fondo: scheme.primary, textoColor: scheme.onPrimary, onPressed: _onIgualPressed),
                    ],
                  ),
                  Row(
                    children: [
                      _construirBoton('0', onPressed: () => _onNumeroPressed('0')),
                      _construirBoton('.', onPressed: () => _onNumeroPressed('.')),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}