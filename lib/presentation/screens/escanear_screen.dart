import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import '../../domain/models/categoria.dart';
import '../../domain/models/plataforma.dart';
import '../../domain/models/producto.dart';
import '../../services/api_service.dart';
import '../providers/inventario_provider.dart';

class EscanearScreen extends StatefulWidget {
  const EscanearScreen({super.key});

  @override
  State<EscanearScreen> createState() => _EscanearScreenState();
}

class _EscanearScreenState extends State<EscanearScreen> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );

  bool _escaneando = true;
  String? _codigoEscaneado;
  bool _buscandoApi = false;
  String? _errorApi;
  Map<String, dynamic>? _datosApi;
  PermissionStatus? _permisoCamara;

  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _precioCompraCtrl = TextEditingController();
  final _precioVentaCtrl = TextEditingController();
  final _stockCtrl = TextEditingController(text: '1');
  Plataforma _plataforma = Plataforma.ps5;
  Categoria _categoria = Categoria.consola;

  @override
  void initState() {
    super.initState();
    _verificarPermiso();
  }

  Future<void> _verificarPermiso() async {
    final status = await Permission.camera.request();
    setState(() => _permisoCamara = status);
  }

  @override
  void dispose() {
    _controller.dispose();
    _nombreCtrl.dispose();
    _precioCompraCtrl.dispose();
    _precioVentaCtrl.dispose();
    _stockCtrl.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (!_escaneando) return;
    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;
    final raw = barcodes.first.rawValue;
    if (raw == null || raw.isEmpty) return;

    setState(() {
      _escaneando = false;
      _codigoEscaneado = raw;
    });
    _controller.stop();
    _buscarEnApi(raw);
  }

  Future<void> _buscarEnApi(String codigo) async {
    setState(() {
      _buscandoApi = true;
      _errorApi = null;
      _datosApi = null;
    });

    try {
      final data = await ApiService.buscarJuego(codigo);
      setState(() {
        _datosApi = data;
        _buscandoApi = false;
        if (data != null && data['nombre'] != null) {
          _nombreCtrl.text = data['nombre'].toString();
        }
      });
    } catch (e) {
      setState(() {
        _errorApi = e.toString().replaceFirst('Exception: ', '');
        _buscandoApi = false;
      });
    }
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    if (_codigoEscaneado == null || _codigoEscaneado!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Primero escanea un código')),
      );
      return;
    }

    final producto = Producto(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      codigoBarras: _codigoEscaneado!,
      nombre: _nombreCtrl.text.trim(),
      plataforma: _plataforma,
      categoria: _categoria,
      precioCompra: double.parse(_precioCompraCtrl.text),
      precioVenta: double.parse(_precioVentaCtrl.text),
      stock: int.parse(_stockCtrl.text),
      fechaIngreso: DateTime.now(),
    );

    final prov = context.read<InventarioProvider>();
    await prov.agregar(producto);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Producto guardado')),
    );
    _reset();
  }

  void _reset() {
    setState(() {
      _escaneando = true;
      _codigoEscaneado = null;
      _datosApi = null;
      _errorApi = null;
      _buscandoApi = false;
      _nombreCtrl.clear();
      _precioCompraCtrl.clear();
      _precioVentaCtrl.clear();
      _stockCtrl.text = '1';
    });
    _controller.start();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Escanear'),
        actions: [
          if (!_escaneando)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _reset,
              tooltip: 'Escanear otro',
            ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    // Permiso denegado o permanentemente denegado
    if (_permisoCamara != null &&
        !(_permisoCamara!.isGranted)) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.no_photography, size: 64, color: Colors.orange),
              const SizedBox(height: 16),
              const Text(
                'Permiso de cámara denegado',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Para escanear códigos necesitas permitir el acceso a la cámara.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () async {
                  if (_permisoCamara!.isPermanentlyDenied) {
                    await openAppSettings();
                  } else {
                    _verificarPermiso();
                  }
                },
                child: const Text('Reintentar / Abrir ajustes'),
              ),
            ],
          ),
        ),
      );
    }

    if (_escaneando) return _buildScanner();
    return _buildFormulario();
  }

  Widget _buildScanner() {
    return Stack(
      children: [
        MobileScanner(
          controller: _controller,
          onDetect: _onDetect,
        ),
        Center(
          child: Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFE5C07B), width: 3),
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        Positioned(
          bottom: 40,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Apunta al código de barras',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFormulario() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Icon(Icons.qr_code, color: Color(0xFFE5C07B)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Código: $_codigoEscaneado',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (_buscandoApi)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_errorApi != null)
              Card(
                color: Colors.orange.withValues(alpha: 0.15),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, color: Colors.orange),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'No se pudo consultar la API: $_errorApi\nPuedes llenar los datos manualmente.',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else if (_datosApi != null)
              Card(
                color: Colors.green.withValues(alpha: 0.15),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle, color: Colors.green),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Datos obtenidos de API: ${_datosApi!['nombre']}',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nombreCtrl,
              decoration: const InputDecoration(
                labelText: 'Nombre del producto',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Requerido' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<Plataforma>(
              initialValue: _plataforma,
              decoration: const InputDecoration(
                labelText: 'Plataforma',
                border: OutlineInputBorder(),
              ),
              items: Plataforma.values
                  .map((p) => DropdownMenuItem(
                        value: p,
                        child: Text(p.nombre),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _plataforma = v!),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<Categoria>(
              initialValue: _categoria,
              decoration: const InputDecoration(
                labelText: 'Categoría',
                border: OutlineInputBorder(),
              ),
              items: Categoria.values
                  .map((c) => DropdownMenuItem(
                        value: c,
                        child: Text(c.nombre),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _categoria = v!),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _precioCompraCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Precio compra',
                      border: OutlineInputBorder(),
                      prefixText: '\$ ',
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Requerido';
                      final n = double.tryParse(v);
                      if (n == null || n < 0) return 'Inválido';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _precioVentaCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Precio venta',
                      border: OutlineInputBorder(),
                      prefixText: '\$ ',
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Requerido';
                      final n = double.tryParse(v);
                      if (n == null || n < 0) return 'Inválido';
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _stockCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Stock',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Requerido';
                final n = int.tryParse(v);
                if (n == null || n < 0) return 'Inválido';
                return null;
              },
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _guardar,
              icon: const Icon(Icons.save),
              label: const Text('Guardar producto'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFE5C07B),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}