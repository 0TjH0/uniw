import 'package:flutter/material.dart';
// Imports de las pantallas
import 'screens/agregar_gasto.dart';
import 'screens/historial_gastos.dart';
import 'screens/configuracion.dart';

void main() {
  // Asegura que el puente de comunicación nativo esté listo antes de arrancar la app.
  // Es estrictamente obligatorio para que SQLite funcione correctamente.
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const UniWApp());
}

class UniWApp extends StatelessWidget {
  const UniWApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Oculta la banda de debug
      title: 'UniW - Control de Gastos',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const PantallaInicioBase(),
    );
  }
}

class PantallaInicioBase extends StatelessWidget {
  const PantallaInicioBase({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('UniW - Inicio'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // --- BOTÓN 1: AGREGAR GASTO ---
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PantallaAgregarGasto(),
                  ),
                );
              },
              child: const Text(
                'Agregar Gasto',
                style: TextStyle(fontSize: 18),
              ),
            ),

            const SizedBox(height: 20), // Espacio entre botones
            // --- BOTÓN 2: VER HISTORIAL ---
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PantallaHistorial(),
                  ),
                );
              },
              child: const Text(
                'Ver Historial',
                style: TextStyle(fontSize: 18),
              ),
            ),

            const SizedBox(height: 20),

            // --- BOTÓN 3: CONFIGURACIÓN (Añadido hoy) ---
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                foregroundColor:
                    Colors.grey[700], // Color más discreto para ajustes
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PantallaConfiguracion(),
                  ),
                );
              },
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.settings, size: 20),
                  SizedBox(width: 8),
                  Text('Configuración', style: TextStyle(fontSize: 18)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
