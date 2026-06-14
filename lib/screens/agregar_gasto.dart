import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // <-- OBLIGATORIO: Para los inputFormatters
import '../database/db_helper.dart';
import '../models/gasto.dart';

class PantallaAgregarGasto extends StatefulWidget {
  // Parámetro opcional. Si es nulo, estamos agregando. Si tiene datos, estamos editando.
  final Gasto? gastoAEditar;

  const PantallaAgregarGasto({super.key, this.gastoAEditar});

  @override
  State<PantallaAgregarGasto> createState() => _PantallaAgregarGastoState();
}

class _PantallaAgregarGastoState extends State<PantallaAgregarGasto> {
  final _formKey = GlobalKey<FormState>();
  final _montoController = TextEditingController();
  final _descController = TextEditingController();

  String _categoriaSeleccionada = 'Comida';
  final List<String> _categorias = [
    'Comida',
    'Transporte',
    'Estudios',
    'Entretenimiento',
    'Otros',
  ];
  DateTime _fechaSeleccionada = DateTime.now();

  @override
  void initState() {
    super.initState();
    // Si recibimos un gasto para editar, rellenamos los campos al abrir la pantalla
    if (widget.gastoAEditar != null) {
      _montoController.text = widget.gastoAEditar!.monto.toString();
      _descController.text = widget.gastoAEditar!.descripcion;
      _categoriaSeleccionada = widget.gastoAEditar!.categoria;
      _fechaSeleccionada = DateTime.parse(widget.gastoAEditar!.fecha);
    }
  }

  void _elegirFecha() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: _fechaSeleccionada,
      firstDate: DateTime(2025),
      lastDate: DateTime.now(),
    );

    if (fecha != null) {
      setState(() {
        _fechaSeleccionada = fecha;
      });
    }
  }

  void _guardarGasto() async {
    if (_formKey.currentState!.validate()) {
      final gastoProcesado = Gasto(
        // Si estamos editando, mantenemos el ID original. Si no, queda en null.
        id: widget.gastoAEditar?.id,
        monto: double.parse(_montoController.text),
        categoria: _categoriaSeleccionada,
        descripcion: _descController.text,
        fecha: _fechaSeleccionada.toIso8601String().split('T')[0],
      );

      if (widget.gastoAEditar != null) {
        // Modo Edición
        await DatabaseHelper().actualizarGasto(gastoProcesado);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('📝 Gasto actualizado correctamente')),
          );
        }
      } else {
        // Modo Creación
        await DatabaseHelper().insertarGasto(gastoProcesado);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('✅ Gasto guardado correctamente')),
          );
        }
      }

      if (mounted) {
        Navigator.pop(
          context,
          true,
        ); // Retornamos "true" para avisar que hubo cambios
      }
    }
  }

  @override
  void dispose() {
    _montoController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.gastoAEditar != null ? 'Editar Gasto' : 'Agregar Gasto',
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // --- TEXTFORMFIELD DEL MONTO CON FILTROS DE SEGURIDAD ---
              TextFormField(
                controller: _montoController,
                keyboardType: TextInputType.number,
                // --- BLINDAJE DE DATOS ACTIVO ---
                inputFormatters: [
                  FilteringTextInputFormatter
                      .digitsOnly, // Impide inyección de letras/puntos/comas
                  LengthLimitingTextInputFormatter(
                    8,
                  ), // Límite para gastos individuales: 99.999.999
                ],
                decoration: const InputDecoration(
                  labelText: 'Monto (\$)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.attach_money),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ingresa un monto';
                  }

                  final numero = double.tryParse(value);
                  if (numero == null) {
                    return 'Ingresa un número válido';
                  }

                  // Validación lógica estricta
                  if (numero <= 0) {
                    return 'El monto debe ser mayor a cero';
                  }

                  return null; // Todo está correcto
                },
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: _categoriaSeleccionada,
                decoration: const InputDecoration(
                  labelText: 'Categoría',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                items: _categorias
                    .map(
                      (String cat) =>
                          DropdownMenuItem(value: cat, child: Text(cat)),
                    )
                    .toList(),
                onChanged: (String? nuevoValor) =>
                    setState(() => _categoriaSeleccionada = nuevoValor!),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description),
                ),
                validator: (value) => (value == null || value.isEmpty)
                    ? 'Ingresa una descripción'
                    : null,
              ),
              const SizedBox(height: 16),

              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Fecha: ${_fechaSeleccionada.toIso8601String().split('T')[0]}',
                ),
                leading: const Icon(Icons.calendar_today, color: Colors.blue),
                trailing: TextButton(
                  onPressed: _elegirFecha,
                  child: const Text('Cambiar'),
                ),
              ),
              const SizedBox(height: 32),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: _guardarGasto,
                child: Text(
                  widget.gastoAEditar != null
                      ? 'Actualizar Gasto'
                      : 'Guardar Gasto',
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
