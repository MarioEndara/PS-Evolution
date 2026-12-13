import 'dart:math';
import 'package:flutter/material.dart';

class GraficoDonaWidget extends StatelessWidget {
  final double porcentaje; // 0.0 a 1.0 (o más si hay excedente)
  final Color color;
  final String centroTexto;
  final String centroSubtexto;

  const GraficoDonaWidget({
    super.key,
    required this.porcentaje,
    required this.color,
    required this.centroTexto,
    required this.centroSubtexto,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      height: 180,
      child: CustomPaint(
        painter: _DonaPainter(
          porcentaje: porcentaje.clamp(0.0, 1.0),
          color: color,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                centroTexto,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                centroSubtexto,
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DonaPainter extends CustomPainter {
  final double porcentaje;
  final Color color;

  _DonaPainter({required this.porcentaje, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final centro = Offset(size.width / 2, size.height / 2);
    final radio = size.width / 2 - 12;
    const grosor = 22.0;

    // Fondo (porción faltante, rojo suave)
    final paintFondo = Paint()
      ..color = Colors.red.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(centro, radio, paintFondo);

    // Porción cubierta (verde o color)
    final paintValor = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor
      ..strokeCap = StrokeCap.round;

    final sweep = 2 * pi * porcentaje;
    canvas.drawArc(
      Rect.fromCircle(center: centro, radius: radio),
      -pi / 2, // empieza arriba
      sweep,
      false,
      paintValor,
    );
  }

  @override
  bool shouldRepaint(covariant _DonaPainter oldDelegate) =>
      oldDelegate.porcentaje != porcentaje || oldDelegate.color != color;
}