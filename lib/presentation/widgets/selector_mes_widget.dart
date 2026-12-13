import 'package:flutter/material.dart';

class SelectorMesWidget extends StatelessWidget {
  final List<String> mesesDisponibles;
  final String mesSeleccionado;
  final ValueChanged<String> onChanged;

  const SelectorMesWidget({
    super.key,
    required this.mesesDisponibles,
    required this.mesSeleccionado,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: mesSeleccionado,
      decoration: const InputDecoration(
        labelText: 'Mes del crédito',
        border: OutlineInputBorder(),
      ),
      items: mesesDisponibles
          .map((m) => DropdownMenuItem(value: m, child: Text(_formatear(m))))
          .toList(),
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }

  String _formatear(String mesId) {
    // mesId: "2026-12" → "Dic 2026"
    final partes = mesId.split('-');
    if (partes.length != 2) return mesId;
    final year = partes[0];
    final mes = int.tryParse(partes[1]) ?? 1;
    const nombres = [
      'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
      'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'
    ];
    return '${nombres[(mes - 1).clamp(0, 11)]} $year';
  }
}