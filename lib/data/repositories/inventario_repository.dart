import '../../domain/models/producto.dart';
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

  Producto? buscarPorCodigo(String codigo) {
    for (final p in obtenerTodos()) {
      if (p.codigoBarras == codigo) return p;
    }
    return null;
  }
}