import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MainShell extends StatelessWidget {
  final Widget child;

  const MainShell({super.key, required this.child});

  static const _items = [
    BottomNavigationBarItem(
        icon: Icon(Icons.dashboard), label: 'Dashboard'),
    BottomNavigationBarItem(
        icon: Icon(Icons.qr_code_scanner), label: 'Escanear'),
    BottomNavigationBarItem(
        icon: Icon(Icons.inventory_2), label: 'Inventario'),
    BottomNavigationBarItem(
        icon: Icon(Icons.settings), label: 'Ajustes'),
  ];

  int _indexFromLocation(String location) {
    if (location.startsWith('/escanear')) return 1;
    if (location.startsWith('/inventario')) return 2;
    if (location.startsWith('/ajustes')) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final index = _indexFromLocation(location);

    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        type: BottomNavigationBarType.fixed,
        items: _items,
        onTap: (i) {
          switch (i) {
            case 0: context.go('/'); break;
            case 1: context.go('/escanear'); break;
            case 2: context.go('/inventario'); break;
            case 3: context.go('/ajustes'); break;
          }
        },
      ),
    );
  }
}