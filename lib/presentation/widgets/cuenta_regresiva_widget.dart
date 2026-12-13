import 'package:flutter/material.dart';

class CuentaRegresivaWidget extends StatelessWidget {
  final DateTime proximoPago;

  const CuentaRegresivaWidget({super.key, required this.proximoPago});

  @override
  Widget build(BuildContext context) {
    final ahora = DateTime.now();
    final diff = proximoPago.difference(ahora);
    final dias = diff.inDays;
    final horas = diff.inHours % 24;

    Color color;
    String texto;
    IconData icono;

    if (diff.isNegative) {
      color = Colors.red;
      texto = 'Pago vencido';
      icono = Icons.error;
    } else if (dias <= 1) {
      color = Colors.red;
      texto = 'Faltan $dias dias, $horas h';
      icono = Icons.warning;
    } else if (dias <= 5) {
      color = Colors.orange;
      texto = 'Faltan $dias dias';
      icono = Icons.access_time;
    } else {
      color = Colors.green;
      texto = 'Faltan $dias dias';
      icono = Icons.check_circle_outline;
    }

    return Card(
      color: color.withValues(alpha: 0.12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icono, color: color, size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Proximo pago del credito',
                      style: TextStyle(fontSize: 12)),
                  Text(
                    texto,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  Text(
                    'Fecha: ${proximoPago.day}/${proximoPago.month}/${proximoPago.year}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
