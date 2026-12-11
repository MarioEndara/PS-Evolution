class CostosFijos {
  final double arriendo;
  final double servicios;
  final double transporte;
  final double otros;

  CostosFijos({
    this.arriendo = 0,
    this.servicios = 0,
    this.transporte = 0,
    this.otros = 0,
  });

  double get total => arriendo + servicios + transporte + otros;

  Map<String, dynamic> toMap() => {
        'arriendo': arriendo,
        'servicios': servicios,
        'transporte': transporte,
        'otros': otros,
      };

  factory CostosFijos.fromMap(Map<dynamic, dynamic> map) => CostosFijos(
        arriendo: (map['arriendo'] as num).toDouble(),
        servicios: (map['servicios'] as num).toDouble(),
        transporte: (map['transporte'] as num).toDouble(),
        otros: (map['otros'] as num).toDouble(),
      );
}