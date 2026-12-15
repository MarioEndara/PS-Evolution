import 'package:flutter/foundation.dart';
import '../../data/repositories/venta_repository.dart';
import '../../domain/models/venta.dart';
import '../../domain/models/producto.dart';

class VentaProvider extends ChangeNotifier {
  final VentaRepository _repo = VentaRepository();
  List<Venta> _ventas = [];

  List<Venta> get ventas => _ventas;

  void cargar() {
    _ventas = _repo.obtenerTodas();
    notifyListeners();
  }

    Future<void> registrar(Producto producto, {required double margen}) async {
    final venta = Venta(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      fecha: DateTime.now(),
      productoId: producto.id,
      montoVenta: producto.precioVenta,
      margen: margen,
    );
    await _repo.guardar(venta);
    _ventas = _repo.obtenerTodas();
    notifyListeners();
  }

  double margenDelDia(DateTime dia) {
    return _repo.delDia(dia).fold(0.0, (s, v) => s + v.margen);
  }

  double margenTotal() {
    return _ventas.fold(0.0, (s, v) => s + v.margen);
  }
}