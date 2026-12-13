import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../domain/models/cierre_mensual.dart';
import '../../domain/reglas/regla_credito.dart';
import '../../domain/reglas/regla_deficit.dart';
import '../../domain/reglas/regla_semaforo.dart';
import '../providers/cierre_mensual_provider.dart';
import '../providers/credito_provider.dart';
import '../providers/venta_provider.dart';
import '../widgets/cuenta_regresiva_widget.dart';
import '../widgets/deficit_widget.dart';
import '../widgets/semaforo_widget.dart';
import '../widgets/tarjeta_dia_widget.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final creditoProv = context.watch<CreditoProvider>();
    final ventaProv = context.watch<VentaProvider>();
    final cierreProv = context.watch<CierreMensualProvider>();

    final credito = creditoProv.credito;

    // Sin crédito configurado
    if (credito == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Dashboard')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.settings, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                const Text(
                  'Configura tu crédito en Ajustes para ver tu dashboard financiero.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    context.go('/ajustes');
                  },
                  child: const Text('Ir a Ajustes'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final ahora = DateTime.now();
    final proximoPago = ReglaCredito.proximoPago(credito);
    final costoFijoDiario = creditoProv.costoFijoDiario;
    final margenHoy = ventaProv.margenDelDia(ahora);
    final deficitAcum = ReglaDeficit.deficitAcumulado(
      ventas: ventaProv.ventas,
      costoFijoDiario: costoFijoDiario,
      hasta: ahora,
    );

    final cierreMes = ReglaDeficit.cierreMes(
      ventas: ventaProv.ventas,
      costoFijoDiario: costoFijoDiario,
      fechaReferencia: ahora,
      deficitMesAnterior: _deficitMesAnterior(cierreProv.cierres, ahora),
    );
    final margenMes = cierreMes['margenTotal'] ?? 0;
    final metaMensual = cierreMes['metaMensual'] ?? 0;
    final estadoSemaforo = ReglaSemaforo.evaluar(
      margenVendidosMes: margenMes,
      cuotaMensual: creditoProv.cuotaMensual,
      costosFijosMensuales: creditoProv.costos.total,
    );

    final saldoAFavorHistorico = cierreProv.saldoAFavorHistorico;
    final gananciaBrutaTotal = ventaProv.margenTotal();

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: RefreshIndicator(
        onRefresh: () async {
          ventaProv.cargar();
          cierreProv.cargar();
          creditoProv.cargar();
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            CuentaRegresivaWidget(proximoPago: proximoPago),
            const SizedBox(height: 12),
            TarjetaDiaWidget(
              recaudadoHoy: margenHoy,
              metaDiaria: costoFijoDiario,
            ),
            const SizedBox(height: 12),
            DeficitWidget(deficitAcumulado: deficitAcum),
            const SizedBox(height: 12),
            SemaforoWidget(
              estado: estadoSemaforo,
              margenMes: margenMes,
              metaMensual: metaMensual,
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Resumen financiero',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    _fila('Saldo a favor histórico',
                        '\$${saldoAFavorHistorico.toStringAsFixed(2)}',
                        Colors.green),
                    const SizedBox(height: 8),
                    _fila('Ganancia bruta total',
                        '\$${gananciaBrutaTotal.toStringAsFixed(2)}',
                        Colors.blue),
                    const SizedBox(height: 8),
                    _fila('Cuota mensual del crédito',
                        '\$${creditoProv.cuotaMensual.toStringAsFixed(2)}',
                        Colors.deepPurple),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _fila(String label, String valor, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        Text(valor,
            style: TextStyle(fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }

  double _deficitMesAnterior(
      List<CierreMensual> cierres, DateTime referencia) {
    if (cierres.isEmpty) return 0;
    final (inicioActual, _) = ReglaDeficit.rangoMesCredito(referencia);
    final mesAnterior =
        DateTime(inicioActual.year, inicioActual.month - 1, 15);
    final idAnterior = ReglaDeficit.mesCreditoId(mesAnterior);
    final cierre = cierres.where((c) => c.mesCredito == idAnterior).toList();
    if (cierre.isEmpty) return 0;
    return cierre.first.deficitFinal;
  }
}