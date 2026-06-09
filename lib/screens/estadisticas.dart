import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../database/db_helper.dart';
import '../models/gasto.dart';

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

    // 1. Algoritmo de Agrupación (Transformar datos a información)
    for (var gasto in gastos) {
      total += gasto.monto;

      // Si la categoría ya existe en el mapa, le sumamos el monto.
      // Si no existe, la creamos con el monto inicial.
      if (agrupacion.containsKey(gasto.categoria)) {
        agrupacion[gasto.categoria] =
            agrupacion[gasto.categoria]! + gasto.monto;
      } else {
        agrupacion[gasto.categoria] = gasto.monto;
      }
    }

    // 2. Algoritmo para encontrar el valor máximo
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

  // Función para formatear el dinero igual que en el Inicio
  String _formatearMoneda(double monto) {
    final formato = NumberFormat.currency(
      locale: 'es_CL',
      symbol: '\$',
      decimalDigits: 0,
    );
    return formato.format(monto);
  }

  // Función para asignar colores fijos a cada categoría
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
        return Colors.grey; // Para 'Otros' o categorías nuevas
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
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _gastosPorCategoria.isEmpty
          ? const Center(
              child: Text(
                'No hay datos para mostrar',
                style: TextStyle(color: Colors.grey),
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // --- RESUMEN DE TEXTO ---
                  Card(
                    elevation: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          const Text(
                            'Total Gastado',
                            style: TextStyle(color: Colors.grey, fontSize: 16),
                          ),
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
                            style: TextStyle(color: Colors.grey, fontSize: 16),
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

                  // --- GRÁFICO CIRCULAR (fl_chart) ---
                  const Text(
                    'Distribución de Gastos',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 2, // Espacio entre las rebanadas
                        centerSpaceRadius:
                            40, // Hueco en el centro del gráfico (Estilo Donut)
                        sections: _gastosPorCategoria.entries.map((entrada) {
                          final categoria = entrada.key;
                          final monto = entrada.value;
                          // Calculamos el porcentaje para mostrarlo en el gráfico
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

                  // --- LEYENDA DEL GRÁFICO ---
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 16,
                    children: _gastosPorCategoria.keys.map((categoria) {
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            color: _obtenerColorCategoria(categoria),
                          ),
                          const SizedBox(width: 4),
                          Text(categoria),
                        ],
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
    );
  }
}
