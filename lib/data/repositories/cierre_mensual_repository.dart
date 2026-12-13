import '../../domain/models/cierre_mensual.dart';
import '../../services/hive_service.dart';

class CierreMensualRepository {
  List<CierreMensual> obtenerTodos() {
    return HiveService.cierres.values
        .map((e) => CierreMensual.fromMap(e))
        .toList()
      ..sort((a, b) => b.mesCredito.compareTo(a.mesCredito));
  }

  Future<void> guardar(CierreMensual c) async {
    await HiveService.cierres.put(c.mesCredito, c.toMap());
  }

  CierreMensual? obtenerPorMes(String mesCredito) {
    final data = HiveService.cierres.get(mesCredito);
    if (data == null) return null;
    return CierreMensual.fromMap(data);
  }
}