import 'package:flutter/material.dart';

class DeficitWidget extends StatelessWidget {
  final double deficitAcumulado;

  const DeficitWidget({super.key, required this.deficitAcumulado});

  @override
  Widget build(BuildContext context) {
    final enDeficit = deficitAcumulado > 0;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: enDeficit 
              ? [const Color(0xFF3E1A1A), const Color(0xFF151E32)]
              : [const Color(0xFF0F5132), const Color(0xFF0B2E1D)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: enDeficit ? Colors.red.withValues(alpha: 0.3) : const Color(0xFF198754),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              enDeficit ? Icons.trending_down : Icons.check_circle,
              color: enDeficit ? Colors.red : const Color(0xFF20C997),
              size: 48,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    enDeficit ? 'Déficit acumulado' : 'Estás al día',
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  Text(
                    enDeficit ? '\$${deficitAcumulado.toStringAsFixed(2)}' : '¡Sin déficit!',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: enDeficit ? Colors.red : const Color(0xFF20C997),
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