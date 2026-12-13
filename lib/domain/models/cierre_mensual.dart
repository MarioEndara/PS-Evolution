class CierreMensual {
  final String mesCredito; // ej. "2026-12" (mes del crédito 15-14)
  final double margenTotal;
  final double metaMensual;
  final double saldoAFavor; // > 0 si hubo excedente
  final double deficitFinal; // > 0 si quedó déficit
  final DateTime fechaCierre;

  CierreMensual({
    required this.mesCredito,
    required this.margenTotal,
    required this.metaMensual,
    required this.saldoAFavor,
    required this.deficitFinal,
    required this.fechaCierre,
  });

  Map<String, dynamic> toMap() => {
        'mesCredito': mesCredito,
        'margenTotal': margenTotal,
        'metaMensual': metaMensual,
        'saldoAFavor': saldoAFavor,
        'deficitFinal': deficitFinal,
        'fechaCierre': fechaCierre.toIso8601String(),
      };

  factory CierreMensual.fromMap(Map<dynamic, dynamic> map) => CierreMensual(
        mesCredito: map['mesCredito'] as String,
        margenTotal: (map['margenTotal'] as num).toDouble(),
        metaMensual: (map['metaMensual'] as num).toDouble(),
        saldoAFavor: (map['saldoAFavor'] as num).toDouble(),
        deficitFinal: (map['deficitFinal'] as num).toDouble(),
        fechaCierre: DateTime.parse(map['fechaCierre'] as String),
      );
}