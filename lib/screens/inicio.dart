import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/db_helper.dart';

// Importamos todas nuestras pantallas
import 'agregar_gasto.dart';
import 'historial_gastos.dart';
import 'configuracion.dart';
import 'estadisticas.dart';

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
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => pantallaDestino),
    );
    // Al volver, recalculamos los números de inmediato
    _cargarResumenFinanciero();
  }

  // Función para formatear números al estilo chileno (Ej: $15.000)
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
        title: const Text('UniW - Resumen'),
        // Colores removidos: ahora se heredan automáticamente desde main.dart
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // --- 1. TARJETA: DINERO DISPONIBLE ---
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 24.0,
                        horizontal: 16.0,
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'Dinero Disponible',
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                          const SizedBox(height: 8),

                          // --- BLINDAJE GEOMÉTRICO CONTRA DESBORDAMIENTOS ---
                          FittedBox(
                            fit: BoxFit
                                .scaleDown, // Escala el texto hacia abajo si no cabe en el ancho
                            child: Text(
                              _formatearMoneda(_disponible),
                              maxLines:
                                  1, // Restringe el comportamiento a una sola línea
                              style: TextStyle(
                                fontSize: 36, // Tamaño base ideal
                                fontWeight: FontWeight.bold,
                                color: _disponible < 0
                                    ? Colors.red
                                    : Colors.blue,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // --- 2. FILA: PRESUPUESTO Y GASTADO ---
                  Row(
                    children: [
                      // Tarjeta Presupuesto
                      Expanded(
                        child: Card(
                          elevation: 3,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              children: [
                                const Icon(
                                  Icons.account_balance_wallet,
                                  color: Colors.grey,
                                  size: 28,
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Presupuesto',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 4),

                                // Amortiguador visual para el monto del presupuesto
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    _formatearMoneda(_presupuesto),
                                    maxLines: 1,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Tarjeta Gastado
                      Expanded(
                        child: Card(
                          elevation: 3,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              children: [
                                const Icon(
                                  Icons.shopping_cart,
                                  color: Colors.orange,
                                  size: 28,
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Gastado',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 4),

                                // Amortiguador visual para el monto total gastado
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    _formatearMoneda(_totalGastado),
                                    maxLines: 1,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.orange,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // --- 3. BOTÓN PRINCIPAL: AGREGAR GASTO ---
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

                  // --- 4. FILA: HISTORIAL Y ESTADÍSTICAS ---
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
                          icon: const Icon(Icons.pie_chart),
                          label: const Text('Estadísticas'),
                          onPressed: () =>
                              _navegarYActualizar(const PantallaEstadisticas()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // --- 5. BOTÓN: CONFIGURACIÓN (Ancho completo) ---
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      foregroundColor: Colors.grey[700],
                    ),
                    icon: const Icon(Icons.settings),
                    label: const Text('Configuración'),
                    onPressed: () =>
                        _navegarYActualizar(const PantallaConfiguracion()),
                  ),
                ],
              ),
            ),
    );
  }
}
