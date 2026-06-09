class Gasto {
  final int? id;
  final double monto;
  final String categoria;
  final String descripcion;
  final String fecha;

  Gasto({
    this.id,
    required this.monto,
    required this.categoria,
    required this.descripcion,
    required this.fecha,
  });

  // Convierte un objeto Gasto en un Mapa para guardarlo en SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'monto': monto,
      'categoria': categoria,
      'descripcion': descripcion,
      'fecha': fecha,
    };
  }

  // Convierte un Mapa de SQLite en un objeto Gasto
  factory Gasto.fromMap(Map<String, dynamic> map) {
    return Gasto(
      id: map['id'],
      monto: map['monto'],
      categoria: map['categoria'],
      descripcion: map['descripcion'],
      fecha: map['fecha'],
    );
  }
}
