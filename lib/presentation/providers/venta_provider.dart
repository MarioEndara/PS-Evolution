import 'package:flutter/foundation.dart';
import '../../data/repositories/venta_repository.dart';
import '../../domain/models/venta.dart';

class VentaProvider extends ChangeNotifier {
  final VentaRepository _repo = VentaRepository();
  List<Venta> _ventas = [];

  List<Venta> get ventas => _ventas;

  void cargar() {
    _ventas = _repo.obtenerTodas();
    notifyListeners();
  }

  Future<void> registrar(Venta venta) async {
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