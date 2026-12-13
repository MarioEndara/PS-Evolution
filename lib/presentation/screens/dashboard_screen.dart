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
import '../widgets/grafico_dona_widget.dart';
import '../widgets/semaforo_widget.dart';
import '../widgets/selector_mes_widget.dart';
import '../widgets/tarjeta_dia_widget.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String? _mesSeleccionado;

  @override
  Widget build(BuildContext context) {
    final creditoProv = context.watch<CreditoProvider>();
    final ventaProv = context.watch<VentaProvider>();
    final cierreProv = context.watch<CierreMensualProvider>();

    final credito = creditoProv.credito;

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
                  onPressed: () => context.go('/ajustes'),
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

    // Lista de meses disponibles (desde el inicio del seguimiento hasta hoy)
    final mesesDisponibles = _mesesDisponibles(ahora);
    final mesElegido = _mesSeleccionado ?? mesesDisponibles.last;

    // Cálculo del gráfico dona para el mes elegido
    final (inicioMes, finMes) = ReglaDeficit.rangoMesCredito(
        _fechaDeMesCredito(mesElegido));
    final margenMesElegido = ReglaDeficit.margenEnRango(
        ventaProv.ventas, inicioMes, finMes);
    final diasMes = finMes.difference(inicioMes).inDays;
    final metaMesElegido = costoFijoDiario * diasMes;
    final porcentajeElegido = metaMesElegido > 0
        ? (margenMesElegido / metaMesElegido).clamp(0.0, 2.0)
        : 0.0;

    // Mes anterior para comparar
    final inicioAnterior =
        DateTime(inicioMes.year, inicioMes.month - 1, inicioMes.day);
    final (iniAnt, finAnt) = ReglaDeficit.rangoMesCredito(inicioAnterior);
    final margenAnterior = ReglaDeficit.margenEnRango(
        ventaProv.ventas, iniAnt, finAnt);
    final comparacion = margenAnterior > 0
        ? ((margenMesElegido - margenAnterior) / margenAnterior * 100)
        : null;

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
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Cumplimiento mensual',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    SelectorMesWidget(
                      mesesDisponibles: mesesDisponibles,
                      mesSeleccionado: mesElegido,
                      onChanged: (v) =>
                          setState(() => _mesSeleccionado = v),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: GraficoDonaWidget(
                        porcentaje: porcentajeElegido,
                        color: porcentajeElegido >= 1
                            ? Colors.green
                            : porcentajeElegido >= 0.5
                                ? Colors.orange
                                : Colors.red,
                        centroTexto:
                            '${(porcentajeElegido * 100).toStringAsFixed(0)}%',
                        centroSubtexto: 'de la meta',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: Text(
                        'Recaudado: \$${margenMesElegido.toStringAsFixed(2)} / Meta: \$${metaMesElegido.toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                    if (comparacion != null) ...[
                      const SizedBox(height: 8),
                      Center(
                        child: Text(
                          comparacion >= 0
                              ? '▲ +${comparacion.toStringAsFixed(1)}% vs mes anterior'
                              : '▼ ${comparacion.toStringAsFixed(1)}% vs mes anterior',
                          style: TextStyle(
                            color:
                                comparacion >= 0 ? Colors.green : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ] else
                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Center(
                          child: Text('Sin mes anterior para comparar',
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey)),
                        ),
                      ),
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

  List<String> _mesesDisponibles(DateTime hasta) {
    final meses = <String>[];
    var cursor = ReglaDeficit.fechaInicioSeguimiento;
    while (!cursor.isAfter(hasta)) {
      final id = ReglaDeficit.mesCreditoId(cursor);
      if (!meses.contains(id)) meses.add(id);
      cursor = DateTime(cursor.year, cursor.month + 1, 15);
    }
    if (meses.isEmpty) {
      meses.add(ReglaDeficit.mesCreditoId(hasta));
    }
    return meses;
  }

  DateTime _fechaDeMesCredito(String mesId) {
    final partes = mesId.split('-');
    final year = int.parse(partes[0]);
    final mes = int.parse(partes[1]);
    return DateTime(year, mes, 20); // cualquier día dentro del mes del crédito
  }
}