import 'package:flutter/material.dart';
import '../../domain/reglas/regla_semaforo.dart';

class SemaforoWidget extends StatelessWidget {
  final SemaforoMensual estado;
  final double margenMes;
  final double metaMensual;

  const SemaforoWidget({
    super.key,
    required this.estado,
    required this.margenMes,
    required this.metaMensual,
  });

  @override
  Widget build(BuildContext context) {
    Color color;
    IconData icono;
    String titulo;

    switch (estado) {
      case SemaforoMensual.verde:
        color = const Color(0xFF20C997); // Verde brillante
        icono = Icons.check_circle;
        titulo = 'Vas bien este mes';
        break;
      case SemaforoMensual.amarillo:
        color = const Color(0xFFE5C07B); // Dorado
        icono = Icons.remove_circle;
        titulo = 'En equilibrio';
        break;
      case SemaforoMensual.rojo:
        color = const Color(0xFFD32F2F); // Rojo
        icono = Icons.cancel;
        titulo = 'Mes en déficit';
        break;
    }

    final porcentaje = metaMensual > 0
        ? ((margenMes / metaMensual) * 100).clamp(0, 200).toDouble()
        : 0.0;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF151E32),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icono, color: color, size: 36),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Semáforo del mes', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      Text(titulo, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
                    ],
                  ),
                ),
                Icon(Icons.bar_chart, color: color.withValues(alpha: 0.5), size: 40),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: (porcentaje / 100).clamp(0, 1),
                color: color,
                backgroundColor: Colors.white.withValues(alpha: 0.1),
                minHeight: 12,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '\$${margenMes.toStringAsFixed(2)} de \$${metaMensual.toStringAsFixed(2)} (${porcentaje.toStringAsFixed(0)}%)',
              style: const TextStyle(fontSize: 13, color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}