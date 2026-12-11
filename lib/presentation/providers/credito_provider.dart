import 'package:flutter/foundation.dart';
import '../../data/repositories/credito_repository.dart';
import '../../domain/models/credito.dart';
import '../../domain/models/costos_fijos.dart';
import '../../domain/reglas/regla_credito.dart';

class CreditoProvider extends ChangeNotifier {
  final CreditoRepository _repo = CreditoRepository();

  Credito? _credito;
  CostosFijos _costos = CostosFijos();

  Credito? get credito => _credito;
  CostosFijos get costos => _costos;

  double get cuotaMensual =>
      _credito != null ? ReglaCredito.calcularCuota(_credito!) : 0;

  double get costoFijoDiario => _credito != null
      ? ReglaCredito.costoFijoDiario(_credito!, _costos.total)
      : 0;

  void cargar() {
    _credito = _repo.obtenerCredito();
    _costos = _repo.obtenerCostos();
    notifyListeners();
  }

  Future<void> guardarCredito(Credito c) async {
    await _repo.guardarCredito(c);
    _credito = c;
    notifyListeners();
  }

  Future<void> guardarCostos(CostosFijos c) async {
    await _repo.guardarCostos(c);
    _costos = c;
    notifyListeners();
  }
}