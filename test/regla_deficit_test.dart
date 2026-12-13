import 'package:flutter_test/flutter_test.dart';
import 'package:ps_evolution/domain/models/venta.dart';
import 'package:ps_evolution/domain/reglas/regla_deficit.dart';

void main() {
  final baseVenta = Venta(
    id: 'v1',
    fecha: DateTime(2026, 12, 15),
    productoId: 'p1',
    montoVenta: 100,
    margen: 50,
  );

  test('Rango mes crédito: 15 dic → 15 ene', () {
    final (ini, fin) = ReglaDeficit.rangoMesCredito(DateTime(2026, 12, 20));
    expect(ini, DateTime(2026, 12, 15));
    expect(fin, DateTime(2027, 1, 15));
  });

  test('Mes crédito id correcto', () {
    expect(ReglaDeficit.mesCreditoId(DateTime(2026, 12, 20)), '2026-12');
    expect(ReglaDeficit.mesCreditoId(DateTime(2027, 1, 10)), '2026-12');
  });

  test('Déficit diario acumulado simple', () {
    final ventas = [baseVenta];
    final deficit = ReglaDeficit.deficitAcumulado(
      ventas: ventas,
      costoFijoDiario: 30,
      hasta: DateTime(2026, 12, 16),
    );
    // Día 15: 30 - 50 = -20; Día 16: 30 - 0 = 30 → total 10
    expect(deficit, closeTo(10, 0.001));
  });

  test('Cierre mes con saldo a favor', () {
    final ventas = [
      Venta(
        id: 'v2',
        fecha: DateTime(2026, 12, 20),
        productoId: 'p1',
        montoVenta: 2000,
        margen: 2000,
      ),
    ];
    final cierre = ReglaDeficit.cierreMes(
      ventas: ventas,
      costoFijoDiario: 30,
      fechaReferencia: DateTime(2026, 12, 20),
      deficitMesAnterior: 0,
    );
    expect(cierre['saldoAFavor']! > 0, true);
    expect(cierre['deficitFinal'], 0);
  });

  test('Cierre mes con déficit arrastrado', () {
    final ventas = <Venta>[];
    final cierre = ReglaDeficit.cierreMes(
      ventas: ventas,
      costoFijoDiario: 30,
      fechaReferencia: DateTime(2026, 12, 20),
      deficitMesAnterior: 100,
    );
    expect(cierre['deficitFinal']! > 0, true);
    expect(cierre['saldoAFavor'], 0);
  });
}