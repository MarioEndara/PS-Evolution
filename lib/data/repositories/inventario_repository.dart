import '../../domain/models/producto.dart';
import '../../domain/models/venta.dart';
import '../../services/hive_service.dart';

class InventarioRepository {
  List<Producto> obtenerTodos() {
    return HiveService.productos.values
        .map((e) => Producto.fromMap(e))
        .toList();
  }

  Future<void> guardar(Producto producto) async {
    await HiveService.productos.put(producto.id, producto.toMap());
  }

  Future<void> eliminar(String id) async {
    await HiveService.productos.delete(id);
  }
    Future<void> eliminarProductoYVentas(String productoId) async {
    await HiveService.productos.delete(productoId);
    // Borrar ventas asociadas
    final keysToDelete = <dynamic>[];
    HiveService.ventas.toMap().forEach((key, value) {
      final venta = Venta.fromMap(value);
      if (venta.productoId == productoId) {
        keysToDelete.add(key);
      }
    });
    for (final k in keysToDelete) {
      await HiveService.ventas.delete(k);
    }
  }

  Producto? buscarPorCodigo(String codigo) {
    for (final p in obtenerTodos()) {
      if (p.codigoBarras == codigo) return p;
    }
    return null;
  }
}