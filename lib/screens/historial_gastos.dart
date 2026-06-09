import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/gasto.dart';
import 'agregar_gasto.dart'; // Importamos la pantalla de agregar/editar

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
              onPressed: () => Navigator.pop(context), // Cierra el cuadro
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
                Navigator.pop(context); // Cierra el cuadro primero
                await DatabaseHelper().eliminarGasto(id); // Borra de SQLite
                _cargarGastos(); // Recarga la lista
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('🗑️ Gasto eliminado')),
                  );
                }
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
    // Esperamos a que la pantalla de edición se cierre.
    // Si nos devuelve 'true', significa que se guardaron cambios, así que recargamos la lista.
    final resultado = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PantallaAgregarGasto(gastoAEditar: gasto),
      ),
    );

    if (resultado == true) {
      _cargarGastos();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Gastos'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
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
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '\$${gasto.monto.toInt()}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      // --- BOTONES CONECTADOS ---
                      IconButton(
                        icon: const Icon(
                          Icons.edit,
                          color: Colors.blue,
                          size: 20,
                        ),
                        onPressed: () => _navegarAEdicion(
                          gasto,
                        ), // Enviamos el gasto completo
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete,
                          color: Colors.red,
                          size: 20,
                        ),
                        onPressed: () => _confirmarEliminacion(
                          gasto.id!,
                        ), // Enviamos el ID para borrar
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
