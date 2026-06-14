import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // <-- Unificamos el formato de moneda chilena
import '../database/db_helper.dart';
import '../models/gasto.dart';
import 'agregar_gasto.dart';

class PantallaHistorial extends StatefulWidget {
  const PantallaHistorial({super.key});

  @override
  State<PantallaHistorial> createState() => _PantallaHistorialState();
}

class _PantallaHistorialState extends State<PantallaHistorial> {
  late Future<List<Gasto>> _gastosFuture;

  @override
  void initState() {
    super.initState();
    _cargarGastos();
  }

  void _cargarGastos() {
    setState(() {
      _gastosFuture = DatabaseHelper().obtenerGastos();
    });
  }

  // Función para confirmar y ejecutar la eliminación
  void _confirmarEliminacion(int id) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Eliminar Gasto'),
          content: const Text(
            '¿Estás seguro de que deseas eliminar este gasto? Esta acción no se puede deshacer.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancelar',
                style: TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                final navigator = Navigator.of(context);
                final messenger = ScaffoldMessenger.of(context);

                navigator.pop(); // Cierra el cuadro primero
                await DatabaseHelper().eliminarGasto(id); // Borra de SQLite

                if (!mounted) return;

                _cargarGastos(); // Recarga la lista
                messenger.showSnackBar(
                  const SnackBar(content: Text('🗑️ Gasto eliminado')),
                );
              },
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );
  }

  // Función para ir a la pantalla de edición
  void _navegarAEdicion(Gasto gasto) async {
    final resultado = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PantallaAgregarGasto(gastoAEditar: gasto),
      ),
    );

    if (resultado == true) {
      _cargarGastos(); // Si hubo cambios al editar, refresca la pantalla
    }
  }

  // Formateador de moneda regional
  String _formatearMoneda(double monto) {
    final formato = NumberFormat.currency(
      locale: 'es_CL',
      symbol: '\$',
      decimalDigits: 0,
    );
    return formato.format(monto);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Gastos'),
        // Colores manuales eliminados para usar el ThemeData global de main.dart
      ),
      body: FutureBuilder<List<Gasto>>(
        future: _gastosFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Text('Error al cargar datos: ${snapshot.error}'),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'No hay gastos registrados aún.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          final gastos = snapshot.data!;

          return ListView.builder(
            itemCount: gastos.length,
            itemBuilder: (context, index) {
              final gasto = gastos[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  title: Text(
                    gasto.descripcion,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('${gasto.fecha} • ${gasto.categoria}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize
                        .min, // <-- PROTECCIÓN ACTIVA CONTRA PANTALLA BLANCA
                    children: [
                      Text(
                        _formatearMoneda(gasto.monto),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),

                      // --- BOTONES DE ACCIÓN ---
                      IconButton(
                        icon: const Icon(
                          Icons.edit,
                          color: Colors.blue,
                          size: 20,
                        ),
                        onPressed: () => _navegarAEdicion(gasto),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete,
                          color: Colors.red,
                          size: 20,
                        ),
                        onPressed: () => _confirmarEliminacion(gasto.id!),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
