import 'package:flutter/material.dart';

void main() {
  runApp(const UniWApp());
}

class UniWApp extends StatelessWidget {
  const UniWApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Oculta la etiqueta de "DEBUG"
      title: 'UniW - Control de Gastos',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
        ), // Colores principales: azul y blanco
        useMaterial3: true,
      ),
      home: const PantallaInicioBase(),
    );
  }
}

// Pantalla temporal solo para verificar que funciona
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
      body: const Center(
        child: Text(
          'Proyecto UniW configurado correctamente',
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
