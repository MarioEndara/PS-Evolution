import 'package:flutter/material.dart';

class DeficitWidget extends StatelessWidget {
  final double deficitAcumulado;

  const DeficitWidget({super.key, required this.deficitAcumulado});

  @override
  Widget build(BuildContext context) {
    final enDeficit = deficitAcumulado > 0;

    return Card(
      color: enDeficit
          ? Colors.red.withValues(alpha: 0.10)
          : Colors.green.withValues(alpha: 0.10),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              enDeficit ? Icons.trending_down : Icons.trending_up,
              color: enDeficit ? Colors.red : Colors.green,
              size: 36,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    enDeficit ? 'Déficit acumulado' : 'Estás al día',
                    style: const TextStyle(fontSize: 12),
                  ),
                  Text(
                    enDeficit
                        ? '\$${deficitAcumulado.toStringAsFixed(2)}'
                        : '¡Sin déficit!',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: enDeficit ? Colors.red : Colors.green,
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
}