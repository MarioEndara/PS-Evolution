import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/models/credito.dart';
import '../../domain/models/costos_fijos.dart';
import '../providers/credito_provider.dart';

class AjustesScreen extends StatefulWidget {
  const AjustesScreen({super.key});

  @override
  State<AjustesScreen> createState() => _AjustesScreenState();
}

class _AjustesScreenState extends State<AjustesScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _montoCtrl;
  late TextEditingController _tasaCtrl;
  late TextEditingController _plazoCtrl;
  late TextEditingController _diaPagoCtrl;
  late TextEditingController _arriendoCtrl;
  late TextEditingController _serviciosCtrl;
  late TextEditingController _transporteCtrl;
  late TextEditingController _otrosCtrl;

  DateTime _fechaInicio = DateTime.now();

  @override
  void initState() {
    super.initState();
    final provider = context.read<CreditoProvider>();
    final c = provider.credito;
    final cf = provider.costos;

    _montoCtrl = TextEditingController(text: c?.montoTotal.toString() ?? '');
    _tasaCtrl = TextEditingController(text: c?.tasaInteresAnual.toString() ?? '');
    _plazoCtrl = TextEditingController(text: c?.plazoMeses.toString() ?? '');
    _diaPagoCtrl = TextEditingController(text: c?.diaPago.toString() ?? '15');
    _arriendoCtrl = TextEditingController(text: cf.arriendo.toString());
    _serviciosCtrl = TextEditingController(text: cf.servicios.toString());
    _transporteCtrl = TextEditingController(text: cf.transporte.toString());
    _otrosCtrl = TextEditingController(text: cf.otros.toString());
    if (c != null) _fechaInicio = c.fechaInicio;
  }

  @override
  void dispose() {
    _montoCtrl.dispose();
    _tasaCtrl.dispose();
    _plazoCtrl.dispose();
    _diaPagoCtrl.dispose();
    _arriendoCtrl.dispose();
    _serviciosCtrl.dispose();
    _transporteCtrl.dispose();
    _otrosCtrl.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFecha() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _fechaInicio,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) setState(() => _fechaInicio = picked);
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    final credito = Credito(
      montoTotal: double.parse(_montoCtrl.text),
      tasaInteresAnual: double.parse(_tasaCtrl.text),
      plazoMeses: int.parse(_plazoCtrl.text),
      fechaInicio: _fechaInicio,
      diaPago: int.parse(_diaPagoCtrl.text),
      cuotasPagadas: context.read<CreditoProvider>().credito?.cuotasPagadas ?? 0,
    );

    final costos = CostosFijos(
      arriendo: double.tryParse(_arriendoCtrl.text) ?? 0,
      servicios: double.tryParse(_serviciosCtrl.text) ?? 0,
      transporte: double.tryParse(_transporteCtrl.text) ?? 0,
      otros: double.tryParse(_otrosCtrl.text) ?? 0,
    );

    final provider = context.read<CreditoProvider>();
    await provider.guardarCredito(credito);
    await provider.guardarCostos(costos);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Datos guardados correctamente')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CreditoProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes / Crédito')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Crédito emprendedor',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              _campoNumero(_montoCtrl, 'Monto total', decimal: true),
              _campoNumero(_tasaCtrl, 'Tasa interés anual (%)', decimal: true),
              _campoNumero(_plazoCtrl, 'Plazo en meses'),
              _campoNumero(_diaPagoCtrl, 'Día de pago (1-31)'),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Fecha de inicio'),
                subtitle: Text(
                    '${_fechaInicio.day}/${_fechaInicio.month}/${_fechaInicio.year}'),
                trailing: const Icon(Icons.calendar_today),
                onTap: _seleccionarFecha,
              ),
              const Divider(height: 32),
              const Text('Costos fijos mensuales',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              _campoNumero(_arriendoCtrl, 'Arriendo', decimal: true),
              _campoNumero(_serviciosCtrl, 'Servicios', decimal: true),
              _campoNumero(_transporteCtrl, 'Transporte', decimal: true),
              _campoNumero(_otrosCtrl, 'Otros', decimal: true),
              const SizedBox(height: 24),
              if (provider.credito != null)
                Card(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Cuota mensual calculada: \$${provider.cuotaMensual.toStringAsFixed(2)}'),
                        const SizedBox(height: 4),
                        Text('Costo fijo diario: \$${provider.costoFijoDiario.toStringAsFixed(2)}'),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _guardar,
                icon: const Icon(Icons.save),
                label: const Text('Guardar configuración'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _campoNumero(TextEditingController ctrl, String label,
      {bool decimal = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: ctrl,
        keyboardType: TextInputType.numberWithOptions(decimal: decimal),
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (v) {
          if (v == null || v.trim().isEmpty) return 'Requerido';
          final n = double.tryParse(v);
          if (n == null || n < 0) return 'Número inválido';
          return null;
        },
      ),
    );
  }
}