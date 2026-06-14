import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // 1. Importación obligatoria para SystemChrome
// Importamos la pantalla de inicio que contiene el resumen financiero
import 'screens/inicio.dart';

void main() {
  // 2. Aseguramos que los procesos nativos estén listos antes de arrancar
  WidgetsFlutterBinding.ensureInitialized();

  // 3. Bloqueamos la orientación exclusivamente en vertical
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]).then((_) {
    // 4. Lanzamos la aplicación SOLO cuando la orientación ya está fijada
    runApp(const UniWApp());
  });
}

class UniWApp extends StatelessWidget {
  const UniWApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'UniW - Control de Gastos',

      // --- TEMA GLOBAL CENTRALIZADO ---
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,

        // Estandariza todas las barras superiores de la app
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          centerTitle:
              true, // Centra el título para un look más simétrico y limpio
          elevation: 2,
        ),

        // Estandariza la forma geométrica de todos los botones principales
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),

        // Estandariza el diseño, bordes y sombras de todas las tarjetas (Cards)
        cardTheme: CardThemeData(
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),

      // Definimos la nueva pantalla profesional como el punto de entrada de la app
      home: const PantallaInicio(),
    );
  }
}
