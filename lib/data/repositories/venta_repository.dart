import '../../domain/models/venta.dart';
import '../../services/hive_service.dart';

class VentaRepository {
  List<Venta> obtenerTodas() {
    return HiveService.ventas.values
        .map((e) => Venta.fromMap(e))
        .toList()
      ..sort((a, b) => b.fecha.compareTo(a.fecha));
  }

  Future<void> guardar(Venta venta) async {
    await HiveService.ventas.put(venta.id, venta.toMap());
  }

  Future<void> eliminar(String id) async {
    await HiveService.ventas.delete(id);
  }

  List<Venta> delDia(DateTime dia) {
    return obtenerTodas().where((v) {
      return v.fecha.year == dia.year &&
          v.fecha.month == dia.month &&
          v.fecha.day == dia.day;
    }).toList();
  }
}