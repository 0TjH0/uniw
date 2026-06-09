import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/gasto.dart';

class DatabaseHelper {
  // Patrón Singleton: Asegura que solo exista una instancia de la base de datos abierta.
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'uniw_database.db');

    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  // Se ejecuta la primera vez que se crea la base de datos
  Future<void> _onCreate(Database db, int version) async {
    // Crear tabla Gastos
    await db.execute('''
      CREATE TABLE gastos(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        monto REAL,
        categoria TEXT,
        descripcion TEXT,
        fecha TEXT
      )
    ''');

    // Crear tabla Presupuesto
    await db.execute('''
      CREATE TABLE presupuesto(
        id INTEGER PRIMARY KEY,
        monto_maximo REAL
      )
    ''');
  }

  // --- MÉTODOS DE PRUEBA (CRUD Básico) ---

  // Insertar un Gasto
  Future<int> insertarGasto(Gasto gasto) async {
    final db = await database;
    return await db.insert('gastos', gasto.toMap());
  }

  // Leer todos los Gastos
  Future<List<Gasto>> obtenerGastos() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('gastos');
    return List.generate(maps.length, (i) {
      return Gasto.fromMap(maps[i]);
    });
  }

  // --- MÉTODOS AÑADIDOS EN EL DÍA 5 ---

  // Actualizar un Gasto existente
  Future<int> actualizarGasto(Gasto gasto) async {
    final db = await database;
    // Buscamos el registro que coincida con el ID y lo reemplazamos con los nuevos datos
    return await db.update(
      'gastos',
      gasto.toMap(),
      where: 'id = ?',
      whereArgs: [gasto.id],
    );
  }

  // Eliminar un Gasto por su ID
  Future<int> eliminarGasto(int id) async {
    final db = await database;
    // Borramos el registro cuyo ID coincida con el entregado
    return await db.delete('gastos', where: 'id = ?', whereArgs: [id]);
  }

  // --- MÉTODOS PARA EL PRESUPUESTO (DÍA 6) ---

  // Guardar o actualizar el presupuesto mensual
  Future<void> guardarPresupuesto(double monto) async {
    final db = await database;

    // Usamos el ID 1 fijo siempre. Si ya existe, 'replace' lo sobreescribe.
    await db.insert('presupuesto', {
      'id': 1,
      'monto_maximo': monto,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // Obtener el presupuesto guardado
  Future<double> obtenerPresupuesto() async {
    final db = await database;

    final List<Map<String, dynamic>> maps = await db.query(
      'presupuesto',
      where: 'id = ?',
      whereArgs: [1],
    );

    // Si hay un registro, devolvemos el monto. Si la tabla está vacía, devolvemos 0.0.
    if (maps.isNotEmpty) {
      return maps.first['monto_maximo'] as double;
    }
    return 0.0;
  }
}
