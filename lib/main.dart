import 'package:flutter/material.dart';
// Importamos la nueva pantalla de inicio que contiene el resumen financiero
import 'screens/inicio.dart';

void main() {
  // Aseguramos que SQLite y los procesos nativos estén listos antes de arrancar
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const UniWApp());
}

class UniWApp extends StatelessWidget {
  const UniWApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'UniW - Control de Gastos',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      // Definimos la nueva pantalla profesional como el punto de entrada
      home: const PantallaInicio(),
    );
  }
}
