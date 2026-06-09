import 'package:flutter/material.dart';
import '../database/db_helper.dart';

class PantallaConfiguracion extends StatefulWidget {
  const PantallaConfiguracion({super.key});

  @override
  State<PantallaConfiguracion> createState() => _PantallaConfiguracionState();
}

class _PantallaConfiguracionState extends State<PantallaConfiguracion> {
  final _formKey = GlobalKey<FormState>();
  final _presupuestoController = TextEditingController();
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarPresupuestoActual();
  }

  // Busca el presupuesto en SQLite y lo pone en el controlador de texto
  void _cargarPresupuestoActual() async {
    final montoActual = await DatabaseHelper().obtenerPresupuesto();
    setState(() {
      // Si el monto es mayor a 0, lo mostramos (sin decimales para que se vea más limpio).
      // Si es 0 (no hay presupuesto aún), dejamos la caja vacía.
      if (montoActual > 0) {
        _presupuestoController.text = montoActual.toInt().toString();
      }
      _cargando = false; // Terminó de cargar
    });
  }

  void _guardarPresupuesto() async {
    if (_formKey.currentState!.validate()) {
      final monto = double.parse(_presupuestoController.text);

      await DatabaseHelper().guardarPresupuesto(monto);

      if (mounted) {
        // Quitamos el foco del teclado para que se esconda
        FocusScope.of(context).unfocus();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('⚙️ Presupuesto guardado correctamente'),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _presupuestoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: _cargando
          ? const Center(
              child: CircularProgressIndicator(),
            ) // Muestra carga mientras lee SQLite
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Define tu límite mensual para llevar un mejor control de tus finanzas.',
                      style: TextStyle(fontSize: 16, color: Colors.black87),
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _presupuestoController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Presupuesto Mensual (\$)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.account_balance_wallet),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Ingresa un monto válido';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Solo se permiten números';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: _guardarPresupuesto,
                      child: const Text(
                        'Guardar Presupuesto',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
