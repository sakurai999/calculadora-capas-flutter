import 'package:material_ui/material_ui.dart';

import 'package:calculadora_capas/presentation/screens/calculator_screen.dart';
import 'package:calculadora_capas/presentation/theme/app_colors.dart';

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
        fontFamily: 'Fredoka',
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.lavanda,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: AppColors.fondo,
      ),
      home: const CalculatorScreen(),
    );
  }
}
