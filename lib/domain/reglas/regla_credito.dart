import 'dart:math';
import '../models/credito.dart';

class ReglaCredito {
  /// Fecha del primer pago del crédito (fija para la demo).
  static final DateTime fechaPrimerPago = DateTime(2026, 12, 15);

  /// Regla 1: Cuota mensual (sistema francés).
  static double calcularCuota(Credito credito) {
    final i = credito.tasaInteresAnual / 100 / 12;
    final n = credito.plazoMeses;
    final p = credito.montoTotal;
    if (i == 0) return p / n;
    return p * (i * pow(1 + i, n)) / (pow(1 + i, n) - 1);
  }

  /// Regla 2: Costo fijo diario a cubrir (cuota + costos fijos / 30).
  static double costoFijoDiario(Credito credito, double costosFijosMensuales) {
    return (calcularCuota(credito) + costosFijosMensuales) / 30;
  }

  /// Regla 6: Saldo pendiente del crédito.
  static double saldoPendiente(Credito credito) {
    final cuota = calcularCuota(credito);
    return credito.montoTotal - (cuota * credito.cuotasPagadas);
  }

  /// Regla 6 (ajustada): Próximo pago, siempre el día 15.
  /// - Si hoy es antes del 15 dic 2026 → devuelve el 15 dic 2026.
  /// - Si hoy es después → devuelve el próximo día 15 del mes siguiente.
  static DateTime proximoPago(Credito credito) {
    final ahora = DateTime.now();

    // Si aún no llega el primer pago, apuntamos a esa fecha.
    if (ahora.isBefore(fechaPrimerPago)) {
      return fechaPrimerPago;
    }

    // Si ya pasó el primer pago, calculamos el próximo 15.
    const diaPago = 15;
    DateTime candidato = DateTime(ahora.year, ahora.month, diaPago);
    if (!candidato.isAfter(ahora)) {
      candidato = DateTime(ahora.year, ahora.month + 1, diaPago);
    }
    return candidato;
  }

  /// Regla 6: Días para el próximo pago.
  static int diasParaPago(Credito credito) {
    return proximoPago(credito).difference(DateTime.now()).inDays;
  }
}