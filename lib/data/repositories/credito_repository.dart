import '../../domain/models/credito.dart';
import '../../domain/models/costos_fijos.dart';
import '../../services/hive_service.dart';

class CreditoRepository {
  static const String _kCredito = 'credito';
  static const String _kCostos = 'costos_fijos';

  Future<void> guardarCredito(Credito c) async {
    await HiveService.config.put(_kCredito, c.toMap());
  }

  Credito? obtenerCredito() {
    final data = HiveService.config.get(_kCredito);
    if (data == null) return null;
    return Credito.fromMap(data);
  }

  Future<void> guardarCostos(CostosFijos c) async {
    await HiveService.config.put(_kCostos, c.toMap());
  }

  CostosFijos obtenerCostos() {
    final data = HiveService.config.get(_kCostos);
    if (data == null) return CostosFijos();
    return CostosFijos.fromMap(data);
  }
}