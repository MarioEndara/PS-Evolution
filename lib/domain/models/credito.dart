class Credito {
  final double montoTotal;
  final double tasaInteresAnual;
  final int plazoMeses;
  final DateTime fechaInicio;
  final int diaPago;
  int cuotasPagadas;

  Credito({
    required this.montoTotal,
    required this.tasaInteresAnual,
    required this.plazoMeses,
    required this.fechaInicio,
    required this.diaPago,
    this.cuotasPagadas = 0,
  });

  Map<String, dynamic> toMap() => {
        'montoTotal': montoTotal,
        'tasaInteresAnual': tasaInteresAnual,
        'plazoMeses': plazoMeses,
        'fechaInicio': fechaInicio.toIso8601String(),
        'diaPago': diaPago,
        'cuotasPagadas': cuotasPagadas,
      };

  factory Credito.fromMap(Map<dynamic, dynamic> map) => Credito(
        montoTotal: (map['montoTotal'] as num).toDouble(),
        tasaInteresAnual: (map['tasaInteresAnual'] as num).toDouble(),
        plazoMeses: map['plazoMeses'] as int,
        fechaInicio: DateTime.parse(map['fechaInicio'] as String),
        diaPago: map['diaPago'] as int,
        cuotasPagadas: map['cuotasPagadas'] as int,
      );
}