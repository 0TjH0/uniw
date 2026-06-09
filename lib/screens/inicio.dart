import 'package:flutter/material.dart';
import '../database/db_helper.dart';

// Importamos todas nuestras pantallas
import 'agregar_gasto.dart';
import 'historial_gastos.dart';
import 'configuracion.dart';

class PantallaInicio extends StatefulWidget {
  const PantallaInicio({super.key});

  @override
  State<PantallaInicio> createState() => _PantallaInicioState();
}

class _PantallaInicioState extends State<PantallaInicio> {
  double _presupuesto = 0.0;
  double _totalGastado = 0.0;
  double _disponible = 0.0;
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarResumenFinanciero();
  }

  // Algoritmo central para calcular los totales
  Future<void> _cargarResumenFinanciero() async {
    setState(() => _cargando = true);

    final db = DatabaseHelper();

    // 1. Obtenemos el presupuesto guardado
    final presupuesto = await db.obtenerPresupuesto();

    // 2. Obtenemos la lista de todos los gastos
    final gastos = await db.obtenerGastos();

    // 3. Sumamos todos los montos iterando la lista
    double sumatoria = 0;
    for (var gasto in gastos) {
      sumatoria += gasto.monto;
    }

    // 4. Actualizamos el estado con los cálculos finales
    setState(() {
      _presupuesto = presupuesto;
      _totalGastado = sumatoria;
      _disponible = _presupuesto - _totalGastado;
      _cargando = false;
    });
  }

  // Función para navegar y actualizar los datos al volver
  void _navegarYActualizar(Widget pantallaDestino) async {
    // Esperamos a que el usuario vuelva de la pantalla destino
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => pantallaDestino),
    );
    // Al volver, recalculamos los números
    _cargarResumenFinanciero();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('UniW - Resumen'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // --- TARJETA DE RESUMEN FINANCIERO ---
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          const Text(
                            'Dinero Disponible',
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                          const SizedBox(height: 8),
                          // Si es negativo, mostramos en rojo
                          Text(
                            '\$${_disponible.toInt()}',
                            style: TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: _disponible < 0 ? Colors.red : Colors.blue,
                            ),
                          ),
                          const Divider(height: 32, thickness: 1),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Presupuesto',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                  Text(
                                    '\$${_presupuesto.toInt()}',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  const Text(
                                    'Gastado',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                  Text(
                                    '\$${_totalGastado.toInt()}',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.orange,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // --- BOTONES DE NAVEGACIÓN PRINCIPALES ---
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    icon: const Icon(Icons.add),
                    label: const Text(
                      'Agregar Gasto',
                      style: TextStyle(fontSize: 18),
                    ),
                    onPressed: () =>
                        _navegarYActualizar(const PantallaAgregarGasto()),
                  ),
                  const SizedBox(height: 16),

                  // --- ACCESOS SECUNDARIOS (Historial y Configuración) ---
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          icon: const Icon(Icons.list_alt),
                          label: const Text('Historial'),
                          onPressed: () =>
                              _navegarYActualizar(const PantallaHistorial()),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          icon: const Icon(Icons.settings),
                          label: const Text('Ajustes'),
                          onPressed: () => _navegarYActualizar(
                            const PantallaConfiguracion(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}
