import 'package:flutter/material.dart';

class EscanearScreen extends StatelessWidget {
  const EscanearScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Escáner de códigos\n(cámara + API)',
          textAlign: TextAlign.center),
    );
  }
}