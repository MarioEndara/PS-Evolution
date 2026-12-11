enum SemaforoMensual { verde, amarillo, rojo }

class ReglaSemaforo {
  static SemaforoMensual evaluar({
    required double margenVendidosMes,
    required double cuotaMensual,
    required double costosFijosMensuales,
  }) {
    final utilidad = margenVendidosMes - cuotaMensual - costosFijosMensuales;
    if (utilidad > 0) return SemaforoMensual.verde;
    if (utilidad == 0) return SemaforoMensual.amarillo;
    return SemaforoMensual.rojo;
  }
}