import 'package:flutter/foundation.dart';
import '../../data/repositories/cierre_mensual_repository.dart';
import '../../domain/models/cierre_mensual.dart';

class CierreMensualProvider extends ChangeNotifier {
  final CierreMensualRepository _repo = CierreMensualRepository();
  List<CierreMensual> _cierres = [];

  List<CierreMensual> get cierres => _cierres;

  void cargar() {
    _cierres = _repo.obtenerTodos();
    notifyListeners();
  }

  Future<void> guardar(CierreMensual c) async {
    await _repo.guardar(c);
    _cierres = _repo.obtenerTodos();
    notifyListeners();
  }

  double get saldoAFavorHistorico =>
      _cierres.fold(0.0, (s, c) => s + c.saldoAFavor);
}