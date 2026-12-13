import 'package:flutter/material.dart';
import '../../domain/reglas/regla_deficit.dart'; // Importar la regla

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
      dropdownColor: const Color(0xFF1A2233), // Color oscuro para el menú
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: 'Ciclo',
        labelStyle: const TextStyle(color: Colors.white70),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
      ),
      items: mesesDisponibles.map((m) {
        // Parseamos el ID "2026-12" a una fecha para obtener el texto "Dic - Ene"
        final partes = m.split('-');
        final fecha = DateTime(int.parse(partes[0]), int.parse(partes[1]), 20);
        final texto = ReglaDeficit.mesCreditoTexto(fecha);
        
        return DropdownMenuItem(value: m, child: Text(texto));
      }).toList(),
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }
}