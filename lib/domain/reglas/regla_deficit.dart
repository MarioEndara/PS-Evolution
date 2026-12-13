import '../models/venta.dart';

class ReglaDeficit {
  /// Fecha fija de inicio de seguimiento (demo).
  static final DateTime fechaInicioSeguimiento = DateTime(2026, 12, 15);

  /// Devuelve el rango [inicio, fin) del mes del crédito que contiene a `fecha`.
  /// El mes del crédito va del día 15 al 14 del siguiente mes.
  static (DateTime, DateTime) rangoMesCredito(DateTime fecha) {
    DateTime inicio;
    if (fecha.day >= 15) {
      inicio = DateTime(fecha.year, fecha.month, 15);
    } else {
      inicio = DateTime(fecha.year, fecha.month - 1, 15);
    }
    final fin = DateTime(inicio.year, inicio.month + 1, 15);
    return (inicio, fin);
  }

  static String mesCreditoId(DateTime fecha) {
    final (inicio, _) = rangoMesCredito(fecha);
    return '${inicio.year}-${inicio.month.toString().padLeft(2, '0')}';
  }

  /// Texto visual elegante, ej. "Dic - Ene" o "Nov - Dic".
  static String mesCreditoTexto(DateTime fecha) {
    final (inicio, fin) = rangoMesCredito(fecha);
    const nombres = [
      'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
      'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'
    ];
    final mesInicio = nombres[inicio.month - 1];
    final mesFin = nombres[fin.month - 1];
    return '$mesInicio - $mesFin';
  }
  

  /// Margen vendido dentro de un rango [inicio, fin).
  static double margenEnRango(List<Venta> ventas, DateTime inicio, DateTime fin) {
    return ventas
        .where((v) => !v.fecha.isBefore(inicio) && v.fecha.isBefore(fin))
        .fold(0.0, (s, v) => s + v.margen);
  }

  /// Déficit acumulado hasta `hasta` (incluido) para un costoFijoDiario dado.
  /// Solo cuenta días desde fechaInicioSeguimiento hasta `hasta`.
  static double deficitAcumulado({
    required List<Venta> ventas,
    required double costoFijoDiario,
    required DateTime hasta,
  }) {
    if (hasta.isBefore(fechaInicioSeguimiento)) return 0;
    double total = 0;
    var dia = fechaInicioSeguimiento;
    while (!dia.isAfter(hasta)) {
      final margenDia = ventas
          .where((v) =>
              v.fecha.year == dia.year &&
              v.fecha.month == dia.month &&
              v.fecha.day == dia.day)
          .fold(0.0, (s, v) => s + v.margen);
      total += costoFijoDiario - margenDia;
      dia = dia.add(const Duration(days: 1));
    }
    return total;
  }

  /// Cierre de un mes del crédito: calcula margen total, meta, saldo a favor y déficit final.
  /// El saldo a favor NO se arrastra (solo se reporta). El déficit SÍ se arrastra.
  static Map<String, double> cierreMes({
    required List<Venta> ventas,
    required double costoFijoDiario,
    required DateTime fechaReferencia,
    required double deficitMesAnterior,
  }) {
    final (inicio, fin) = rangoMesCredito(fechaReferencia);
    final margenTotal = margenEnRango(ventas, inicio, fin);
    final dias = fin.difference(inicio).inDays;
    final metaMensual = costoFijoDiario * dias;
    final resultado = margenTotal - metaMensual - deficitMesAnterior;

    final saldoAFavor = resultado > 0 ? resultado : 0.0;
    final deficitFinal = resultado < 0 ? -resultado : 0.0;

    return {
      'margenTotal': margenTotal,
      'metaMensual': metaMensual,
      'saldoAFavor': saldoAFavor,
      'deficitFinal': deficitFinal,
    };
  }
}