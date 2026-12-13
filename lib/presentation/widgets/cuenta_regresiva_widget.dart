import 'package:flutter/material.dart';

class CuentaRegresivaWidget extends StatelessWidget {
  final DateTime proximoPago;

  const CuentaRegresivaWidget({super.key, required this.proximoPago});

  @override
  Widget build(BuildContext context) {
    final ahora = DateTime.now();
    final diff = proximoPago.difference(ahora);
    final dias = diff.inDays;

    // Colores basados en tu diseño (dorado por defecto, rojo si es urgente)
    final bool urgente = dias <= 2;
    final colorBase = urgente ? const Color(0xFFD32F2F) : const Color(0xFFE5C07B);
    final colorFondo = urgente ? const Color(0xFF3E1A1A) : const Color(0xFF3A2E1A);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [colorFondo, const Color(0xFF151E32)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorBase.withValues(alpha: 0.3), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.access_time, color: colorBase, size: 40),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Próximo pago del crédito',
                      style: TextStyle(color: Colors.white70, fontSize: 12)),
                  Text(
                    'Faltan $dias días',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: colorBase,
                    ),
                  ),
                  Text(
                    'Fecha: ${proximoPago.day}/${proximoPago.month}/${proximoPago.year}',
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ],
              ),
            ),
            Icon(Icons.calendar_month, color: colorBase.withValues(alpha: 0.5), size: 50),
          ],
        ),
      ),
    );
  }
}