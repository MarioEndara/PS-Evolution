import 'dart:math';
import '../models/credito.dart';

class ReglaCredito {
  static double calcularCuota(Credito credito) {
    final i = credito.tasaInteresAnual / 100 / 12;
    final n = credito.plazoMeses;
    final p = credito.montoTotal;
    if (i == 0) return p / n;
    return p * (i * pow(1 + i, n)) / (pow(1 + i, n) - 1);
  }

  static double costoFijoDiario(Credito credito, double costosFijosMensuales) {
    return (calcularCuota(credito) + costosFijosMensuales) / 30;
  }

  static double saldoPendiente(Credito credito) {
    final cuota = calcularCuota(credito);
    return credito.montoTotal - (cuota * credito.cuotasPagadas);
  }

  static DateTime proximoPago(Credito credito) {
    return DateTime(
      credito.fechaInicio.year,
      credito.fechaInicio.month + credito.cuotasPagadas + 1,
      credito.diaPago,
    );
  }

  static int diasParaPago(Credito credito) {
    return proximoPago(credito).difference(DateTime.now()).inDays;
  }
}