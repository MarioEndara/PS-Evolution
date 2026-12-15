import 'package:flutter/foundation.dart';
import '../../data/repositories/inventario_repository.dart';
import '../../domain/models/plataforma.dart';
import '../../domain/models/producto.dart';

class InventarioProvider extends ChangeNotifier {
  final InventarioRepository _repo = InventarioRepository();

  List<Producto> _productos = [];
  bool _cargando = false;
  String? _error;

  List<Producto> get productos => _productos;
  bool get cargando => _cargando;
  String? get error => _error;

  Future<void> cargar() async {
    _cargando = true;
    _error = null;
    notifyListeners();
    try {
      _productos = _repo.obtenerTodos();
    } catch (e) {
      _error = 'No se pudo cargar el inventario';
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  Future<void> agregar(Producto producto) async {
    try {
      await _repo.guardar(producto);
      _productos = _repo.obtenerTodos();
      notifyListeners();
    } catch (e) {
      _error = 'No se pudo guardar el producto';
      notifyListeners();
    }
  }

  Future<void> eliminar(String id) async {
    await _repo.eliminar(id);
    _productos = _repo.obtenerTodos();
    notifyListeners();
  }
    Future<void> eliminarConVentas(String id) async {
    await _repo.eliminarProductoYVentas(id);
    _productos = _repo.obtenerTodos();
    notifyListeners();
  }

  List<Producto> porPlataforma(String plataforma) {
    return _productos
        .where((p) => p.plataforma.nombre == plataforma)
        .toList();
  }
}