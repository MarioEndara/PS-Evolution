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
        color = Colors.green;
        icono = Icons.check_circle;
        titulo = 'Vas bien este mes';
        break;
      case SemaforoMensual.amarillo:
        color = Colors.orange;
        icono = Icons.remove_circle;
        titulo = 'En equilibrio';
        break;
      case SemaforoMensual.rojo:
        color = Colors.red;
        icono = Icons.cancel;
        titulo = 'Mes en déficit';
        break;
    }

    final porcentaje = metaMensual > 0
        ? ((margenMes / metaMensual) * 100).clamp(0, 200).toDouble()
        : 0.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icono, color: color, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Semáforo del mes',
                          style: TextStyle(fontSize: 12)),
                      Text(
                        titulo,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: (porcentaje / 100).clamp(0, 1),
              color: color,
              backgroundColor: color.withValues(alpha: 0.15),
              minHeight: 10,
            ),
            const SizedBox(height: 8),
            Text(
              '\$${margenMes.toStringAsFixed(2)} de \$${metaMensual.toStringAsFixed(2)} (${porcentaje.toStringAsFixed(0)}%)',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}