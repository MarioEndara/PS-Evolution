import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../domain/models/plataforma.dart';
import '../providers/inventario_provider.dart';
import '../widgets/producto_card.dart';

class InventarioScreen extends StatefulWidget {
  const InventarioScreen({super.key});

  @override
  State<InventarioScreen> createState() => _InventarioScreenState();
}

class _InventarioScreenState extends State<InventarioScreen> {
  String _filtroPlataforma = 'Todas';

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<InventarioProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventario'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => prov.cargar(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/escanear'),
        icon: const Icon(Icons.add),
        label: const Text('Agregar'),
        backgroundColor: const Color(0xFFE5C07B),
        foregroundColor: Colors.black,
      ),
      body: Column(
        children: [
          // Filtros por plataforma
          Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _chip('Todas'),
                  ...Plataforma.values.map((p) => _chip(p.nombre)),
                ],
              ),
            ),
          ),
          Expanded(
            child: _body(prov),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label) {
    final selected = _filtroPlataforma == label;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => setState(() => _filtroPlataforma = label),
        selectedColor: const Color(0xFFE5C07B),
        backgroundColor: const Color(0xFF151E32),
        labelStyle: TextStyle(
          color: selected ? Colors.black : Colors.white70,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _body(InventarioProvider prov) {
    if (prov.cargando) {
      return const Center(child: CircularProgressIndicator());
    }
    if (prov.error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 64),
            const SizedBox(height: 12),
            Text(prov.error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => prov.cargar(),
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    final lista = _filtroPlataforma == 'Todas'
        ? prov.productos
        : prov.porPlataforma(_filtroPlataforma);

    if (lista.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.inventory_2_outlined,
                  size: 64, color: Colors.white54),
              const SizedBox(height: 12),
              Text(
                _filtroPlataforma == 'Todas'
                    ? 'Aún no hay productos registrados.\nToca "Agregar" para escanear uno.'
                    : 'Sin productos en $_filtroPlataforma.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: lista.length,
      itemBuilder: (context, i) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: ProductoCard(producto: lista[i]),
      ),
    );
  }
}