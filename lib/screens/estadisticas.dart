import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../database/db_helper.dart';

class PantallaEstadisticas extends StatefulWidget {
  const PantallaEstadisticas({super.key});

  @override
  State<PantallaEstadisticas> createState() => _PantallaEstadisticasState();
}

class _PantallaEstadisticasState extends State<PantallaEstadisticas> {
  bool _cargando = true;
  double _totalGastado = 0.0;
  String _categoriaMayor = 'N/A';
  Map<String, double> _gastosPorCategoria = {};

  @override
  void initState() {
    super.initState();
    _procesarDatos();
  }

  Future<void> _procesarDatos() async {
    final gastos = await DatabaseHelper().obtenerGastos();

    double total = 0;
    Map<String, double> agrupacion = {};

    for (var gasto in gastos) {
      total += gasto.monto;
      if (agrupacion.containsKey(gasto.categoria)) {
        agrupacion[gasto.categoria] =
            agrupacion[gasto.categoria]! + gasto.monto;
      } else {
        agrupacion[gasto.categoria] = gasto.monto;
      }
    }

    String catMayor = 'Sin gastos';
    double montoMayor = 0;

    agrupacion.forEach((categoria, monto) {
      if (monto > montoMayor) {
        montoMayor = monto;
        catMayor = categoria;
      }
    });

    setState(() {
      _totalGastado = total;
      _gastosPorCategoria = agrupacion;
      _categoriaMayor = catMayor;
      _cargando = false;
    });
  }

  // Corrección 2: Aseguramos el formato chileno exacto ($ pegado al número y puntos)
  String _formatearMoneda(double monto) {
    // Definimos explícitamente el patrón para evitar variaciones automáticas del sistema
    final formato = NumberFormat.currency(
      locale: 'es_CL',
      symbol: '\$',
      decimalDigits: 0,
      customPattern: '\$#,##0',
    );
    return formato.format(monto);
  }

  Color _obtenerColorCategoria(String categoria) {
    switch (categoria) {
      case 'Comida':
        return Colors.orange;
      case 'Transporte':
        return Colors.blue;
      case 'Estudios':
        return Colors.green;
      case 'Entretenimiento':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Estadísticas'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      // Corrección 1: SafeArea y SingleChildScrollView para evitar colisiones
      body: SafeArea(
        child: _cargando
            ? const Center(child: CircularProgressIndicator())
            : _gastosPorCategoria.isEmpty
            ? const Center(
                child: Text(
                  'No hay datos para mostrar',
                  style: TextStyle(color: Colors.grey),
                ),
              )
            : SingleChildScrollView(
                physics:
                    const BouncingScrollPhysics(), // Efecto de rebote agradable al hacer scroll
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Card(
                        elevation: 3,
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            children: [
                              const Text(
                                'Total Gastado',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 16,
                                ),
                              ),
                              // Aplicación del formato corregido
                              Text(
                                _formatearMoneda(_totalGastado),
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Divider(height: 32),
                              const Text(
                                'Categoría con Mayor Gasto',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                _categoriaMayor,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),

                      const Text(
                        'Distribución de Gastos',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Corrección clave: Cambiamos Expanded por SizedBox con altura fija
                      // Esto permite que el SingleChildScrollView funcione correctamente
                      SizedBox(
                        height: 250,
                        child: PieChart(
                          PieChartData(
                            sectionsSpace: 2,
                            centerSpaceRadius: 40,
                            sections: _gastosPorCategoria.entries.map((
                              entrada,
                            ) {
                              final categoria = entrada.key;
                              final monto = entrada.value;
                              final porcentaje = (monto / _totalGastado * 100)
                                  .toStringAsFixed(1);

                              return PieChartSectionData(
                                color: _obtenerColorCategoria(categoria),
                                value: monto,
                                title: '$porcentaje%',
                                radius: 60,
                                titleStyle: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Corrección 3: Wrap para la leyenda con espaciado correcto
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 16.0,
                        runSpacing: 12.0,
                        children: _gastosPorCategoria.keys.map((categoria) {
                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 16,
                                height: 16,
                                decoration: BoxDecoration(
                                  color: _obtenerColorCategoria(categoria),
                                  shape: BoxShape
                                      .circle, // Círculos se ven más limpios que los cuadrados
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                categoria,
                                style: const TextStyle(fontSize: 14),
                              ),
                            ],
                          );
                        }).toList(),
                      ),

                      // Colchón de espacio inferior para que no quede pegado al final
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
