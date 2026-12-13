import 'package:flutter/material.dart';

class TarjetaDiaWidget extends StatelessWidget {
  final double recaudadoHoy;
  final double metaDiaria;

  const TarjetaDiaWidget({
    super.key,
    required this.recaudadoHoy,
    required this.metaDiaria,
  });

  @override
  Widget build(BuildContext context) {
    final diff = recaudadoHoy - metaDiaria;
    final cumplio = diff >= 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Hoy',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _item('Recaudado', '\$${recaudadoHoy.toStringAsFixed(2)}',
                    Colors.blue),
                _item('Meta diaria', '\$${metaDiaria.toStringAsFixed(2)}',
                    Colors.grey),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: cumplio
                    ? Colors.green.withValues(alpha: 0.15)
                    : Colors.orange.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(cumplio ? Icons.check_circle : Icons.info,
                      color: cumplio ? Colors.green : Colors.orange),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      cumplio
                          ? '¡Cumpliste! Saldo a favor: \$${diff.abs().toStringAsFixed(2)}'
                          : 'Faltó: \$${diff.abs().toStringAsFixed(2)}',
                      style: TextStyle(
                        color: cumplio ? Colors.green[800] : Colors.orange[800],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _item(String label, String valor, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12)),
        Text(valor,
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }
}