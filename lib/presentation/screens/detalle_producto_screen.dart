import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../domain/models/categoria.dart';
import '../../domain/models/plataforma.dart';
import '../../domain/models/producto.dart';
import '../../domain/reglas/regla_margen.dart';
import '../providers/credito_provider.dart';
import '../providers/inventario_provider.dart';
import '../providers/venta_provider.dart';

// ignore_for_file: use_build_context_synchronously

class DetalleProductoScreen extends StatelessWidget {
  final String productoId;

  const DetalleProductoScreen({super.key, required this.productoId});

  @override
  Widget build(BuildContext context) {
    final inv = context.watch<InventarioProvider>();
    final cred = context.watch<CreditoProvider>();
    final ventas = context.watch<VentaProvider>();

    final Producto? prod =
        inv.productos.where((p) => p.id == productoId).firstOrNull;

    if (prod == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detalle')),
        body: const Center(child: Text('Producto no encontrado')),
      );
    }

    final costoFijoDiario = cred.costoFijoDiario;
    final precioMin = ReglaMargen.precioMinimo(prod, costoFijoDiario);
    final clasif = ReglaMargen.clasificar(prod, costoFijoDiario);
    final cubre = ReglaMargen.ventaCubreEquilibrio(prod, costoFijoDiario);

    Color colorClasif;
    String textoClasif;
    switch (clasif) {
      case ClasificacionFinanciera.rentable:
        colorClasif = const Color(0xFF20C997);
        textoClasif = 'Rentable';
        break;
      case ClasificacionFinanciera.ajustado:
        colorClasif = const Color(0xFFE5C07B);
        textoClasif = 'Ajustado';
        break;
      case ClasificacionFinanciera.perdida:
        colorClasif = Colors.red;
        textoClasif = 'Pérdida';
        break;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Editar producto',
            onPressed: () => _editarProducto(context, prod),
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            tooltip: 'Eliminar producto',
            onPressed: () => _eliminarProducto(context, prod),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(prod.nombre,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('${prod.plataforma.nombre} · ${prod.categoria.nombre}',
                      style: const TextStyle(color: Colors.white70)),
                  const SizedBox(height: 4),
                  Text('Código: ${prod.codigoBarras}',
                      style: const TextStyle(
                          fontSize: 12, color: Colors.white54)),
                  Text('Días en inventario: ${prod.diasEnInventario}',
                      style: const TextStyle(
                          fontSize: 12, color: Colors.white54)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Análisis financiero',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  _fila('Precio compra',
                      '\$${prod.precioCompra.toStringAsFixed(2)}'),
                  _fila('Precio venta',
                      '\$${prod.precioVenta.toStringAsFixed(2)}'),
                  _fila('Precio mínimo (equilibrio)',
                      '\$${precioMin.toStringAsFixed(2)}'),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Clasificación',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: colorClasif.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(textoClasif,
                            style: TextStyle(
                                color: colorClasif,
                                fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    cubre
                        ? '✅ La venta cubre el punto de equilibrio.'
                        : '⚠️ La venta NO cubre el punto de equilibrio.',
                    style: TextStyle(
                      color: cubre ? const Color(0xFF20C997) : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => _registrarVenta(context, prod, ventas),
            icon: const Icon(Icons.point_of_sale),
            label: const Text('Registrar venta'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFE5C07B),
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fila(String label, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(valor, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Future<void> _registrarVenta(
      BuildContext context, Producto prod, VentaProvider ventasProv) async {
    if (prod.stock <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sin stock disponible')),
      );
      return;
    }

    final cred = context.read<CreditoProvider>();
    final inv = context.read<InventarioProvider>();
    final precioMin = ReglaMargen.precioMinimo(prod, cred.costoFijoDiario);

    if (prod.precioVenta < precioMin) {
      final confirmar = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Advertencia'),
          content: Text(
              'Esta venta (\$${prod.precioVenta.toStringAsFixed(2)}) no cubre el precio mínimo (\$${precioMin.toStringAsFixed(2)}). ¿Confirmar de todos modos?'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancelar')),
            FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Confirmar')),
          ],
        ),
      );
      if (confirmar != true) return;
    }

    final margen = prod.precioVenta - prod.precioCompra;
    await ventasProv.registrar(prod, margen: margen);
    prod.stock--;
    await inv.agregar(prod);

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content:
              Text('Venta registrada. Margen: \$${margen.toStringAsFixed(2)}')),
    );
    context.pop();
  }

  Future<void> _editarProducto(BuildContext context, Producto prod) async {
    final nombreCtrl = TextEditingController(text: prod.nombre);
    final compraCtrl =
        TextEditingController(text: prod.precioCompra.toString());
    final ventaCtrl = TextEditingController(text: prod.precioVenta.toString());
    final stockCtrl = TextEditingController(text: prod.stock.toString());
    Plataforma plataformaSel = prod.plataforma;
    Categoria categoriaSel = prod.categoria;

    final guardar = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) => AlertDialog(
          title: const Text('Editar producto'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nombreCtrl,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<Plataforma>(
                  initialValue: plataformaSel,
                  decoration: const InputDecoration(labelText: 'Plataforma'),
                  items: Plataforma.values
                      .map((p) =>
                          DropdownMenuItem(value: p, child: Text(p.nombre)))
                      .toList(),
                  onChanged: (v) => setStateDialog(() => plataformaSel = v!),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<Categoria>(
                  initialValue: categoriaSel,
                  decoration: const InputDecoration(labelText: 'Categoría'),
                  items: Categoria.values
                      .map((c) =>
                          DropdownMenuItem(value: c, child: Text(c.nombre)))
                      .toList(),
                  onChanged: (v) => setStateDialog(() => categoriaSel = v!),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: compraCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Precio compra'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: ventaCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Precio venta'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: stockCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Stock'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );

    if (guardar != true) return;

    final compra = double.tryParse(compraCtrl.text) ?? prod.precioCompra;
    final venta = double.tryParse(ventaCtrl.text) ?? prod.precioVenta;
    final stock = int.tryParse(stockCtrl.text) ?? prod.stock;

    final editado = Producto(
      id: prod.id,
      codigoBarras: prod.codigoBarras,
      nombre: nombreCtrl.text.trim().isEmpty
          ? prod.nombre
          : nombreCtrl.text.trim(),
      plataforma: plataformaSel,
      categoria: categoriaSel,
      precioCompra: compra < 0 ? 0 : compra,
      precioVenta: venta < 0 ? 0 : venta,
      stock: stock < 0 ? 0 : stock,
      fechaIngreso: prod.fechaIngreso,
    );

    final inventarioProvider = context.read<InventarioProvider>();
    await inventarioProvider.agregar(editado);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Producto actualizado')),
    );
  }

  Future<void> _eliminarProducto(BuildContext context, Producto prod) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar producto'),
        content: Text(
            '¿Eliminar "${prod.nombre}" y todas sus ventas asociadas? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmar != true) return;

    final inv = context.read<InventarioProvider>();
    final ventas = context.read<VentaProvider>();
    await inv.eliminarConVentas(prod.id);
    ventas.cargar();

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text(
              'Producto y ventas eliminadas. Sistema financiero recalculado.')),
    );
    context.pop();
  }
}