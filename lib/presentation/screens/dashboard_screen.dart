import 'package:flutter/material.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Dashboard financiero\n(semáforo, saldo, alertas)',
          textAlign: TextAlign.center),
    );
  }
}