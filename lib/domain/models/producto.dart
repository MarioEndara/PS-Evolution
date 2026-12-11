import 'categoria.dart';
import 'plataforma.dart';

class Producto {
  final String id;
  final String codigoBarras;
  final String nombre;
  final Plataforma plataforma;
  final Categoria categoria;
  final double precioCompra;
  final double precioVenta;
  int stock;
  final DateTime fechaIngreso;

  Producto({
    required this.id,
    required this.codigoBarras,
    required this.nombre,
    required this.plataforma,
    required this.categoria,
    required this.precioCompra,
    required this.precioVenta,
    required this.stock,
    required this.fechaIngreso,
  });

  int get diasEnInventario => DateTime.now().difference(fechaIngreso).inDays;

  Map<String, dynamic> toMap() => {
        'id': id,
        'codigoBarras': codigoBarras,
        'nombre': nombre,
        'plataforma': plataforma.index,
        'categoria': categoria.index,
        'precioCompra': precioCompra,
        'precioVenta': precioVenta,
        'stock': stock,
        'fechaIngreso': fechaIngreso.toIso8601String(),
      };

  factory Producto.fromMap(Map<dynamic, dynamic> map) => Producto(
        id: map['id'] as String,
        codigoBarras: map['codigoBarras'] as String,
        nombre: map['nombre'] as String,
        plataforma: Plataforma.values[map['plataforma'] as int],
        categoria: Categoria.values[map['categoria'] as int],
        precioCompra: (map['precioCompra'] as num).toDouble(),
        precioVenta: (map['precioVenta'] as num).toDouble(),
        stock: map['stock'] as int,
        fechaIngreso: DateTime.parse(map['fechaIngreso'] as String),
      );
}