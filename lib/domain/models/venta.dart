class Venta {
  final String id;
  final DateTime fecha;
  final String productoId;
  final double montoVenta;
  final double margen; // precioVenta - precioCompra

  Venta({
    required this.id,
    required this.fecha,
    required this.productoId,
    required this.montoVenta,
    required this.margen,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'fecha': fecha.toIso8601String(),
        'productoId': productoId,
        'montoVenta': montoVenta,
        'margen': margen,
      };

  factory Venta.fromMap(Map<dynamic, dynamic> map) => Venta(
        id: map['id'] as String,
        fecha: DateTime.parse(map['fecha'] as String),
        productoId: map['productoId'] as String,
        montoVenta: (map['montoVenta'] as num).toDouble(),
        margen: (map['margen'] as num).toDouble(),
      );
}