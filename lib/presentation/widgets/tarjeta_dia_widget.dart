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
  mainAxisAlignment: MainAxisAlignment.spaceBetween,
  children: [
    _item('Recaudado', '\$${recaudadoHoy.toStringAsFixed(2)}', Colors.white),
    const SizedBox(
      width: 1,
      height: 40,
      child: ColoredBox(color: Colors.white24),
    ),
    _item('Meta diaria', '\$${metaDiaria.toStringAsFixed(2)}', Colors.white),
  ],
),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _item('Recaudado', '\$${recaudadoHoy.toStringAsFixed(2)}',
                    Colors.white),
                Container(width: 1, height: 40, color: Colors.white24),
                _item('Meta diaria', '\$${metaDiaria.toStringAsFixed(2)}',
                    Colors.white),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              decoration: BoxDecoration(
                color: cumplio
                    ? Colors.green.withValues(alpha: 0.15)
                    : const Color(0xFFD4A017),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(cumplio ? Icons.check_circle : Icons.error,
                      color: Colors.black, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    cumplio
                        ? '¡Cumpliste! Saldo a favor: \$${diff.abs().toStringAsFixed(2)}'
                        : 'Faltó: \$${diff.abs().toStringAsFixed(2)}',
                    style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 16),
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
        Text(label,
            style: const TextStyle(fontSize: 12, color: Colors.white70)),
        Text(valor,
            style: TextStyle(
                fontSize: 22, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }
}