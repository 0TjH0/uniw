import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/gasto.dart';

class DatabaseHelper {
  // Patrón Singleton: esta clase garantiza que solo exista una única instancia
  // abierta de la base de datos durante toda la ejecución de la app.
  // Esto evita errores de conexión repetida y hace el código más estable.
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  // Este getter devuelve la base de datos ya abierta.
  // Si la base de datos ya fue creada antes, la reutiliza.
  // Si no existe todavía, la crea primero llamando a _initDatabase().
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // Este método define dónde se guardará el archivo de la base de datos.
  // En Android e iOS, Flutter usa una carpeta especial para almacenamiento local.
  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'uniw_database.db');

    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  // Este método se ejecuta solo una vez, cuando la base de datos no existe.
  // Aquí se crean las tablas iniciales que necesita la aplicación.
  Future<void> _onCreate(Database db, int version) async {
    // Tabla gastos: guarda cada registro de dinero gastado por el usuario.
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

  // Inserta un nuevo gasto en la tabla gastos.
  // Este método recibe un objeto Gasto y lo convierte en un mapa para SQLite.
  Future<int> insertarGasto(Gasto gasto) async {
    final db = await database;
    return await db.insert('gastos', gasto.toMap());
  }

  // Lee todos los gastos almacenados y los devuelve como una lista de objetos Gasto.
  // Es útil para mostrar el historial en pantalla o para hacer reportes.
  Future<List<Gasto>> obtenerGastos() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('gastos');
    return List.generate(maps.length, (i) {
      return Gasto.fromMap(maps[i]);
    });
  }

  // --- MÉTODOS AÑADIDOS EN EL DÍA 5 ---

  // Actualiza un gasto ya existente en la base de datos.
  // Busca por el id del gasto y reemplaza sus datos con la información nueva.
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

  // Elimina un gasto según su identificador único (id).
  // Sirve para borrar un registro cuando el usuario ya no quiere conservarlo.
  Future<int> eliminarGasto(int id) async {
    final db = await database;
    // Borramos el registro cuyo ID coincida con el entregado
    return await db.delete('gastos', where: 'id = ?', whereArgs: [id]);
  }

  // --- MÉTODOS PARA EL PRESUPUESTO (DÍA 6) ---

  // Guarda o actualiza el presupuesto mensual del usuario.
  // Se usa el id 1 como una sola fila fija para almacenar el monto máximo.
  Future<void> guardarPresupuesto(double monto) async {
    final db = await database;

    // Usamos el ID 1 fijo siempre. Si ya existe, 'replace' lo sobreescribe.
    await db.insert('presupuesto', {
      'id': 1,
      'monto_maximo': monto,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // Recupera el presupuesto guardado anteriormente.
  // Si no existe ninguna cantidad registrada, devuelve 0.0 como valor inicial.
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
