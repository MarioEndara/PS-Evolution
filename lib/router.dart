import 'package:go_router/go_router.dart';
import 'presentation/screens/main_shell.dart';
import 'presentation/screens/dashboard_screen.dart';
import 'presentation/screens/escanear_screen.dart';
import 'presentation/screens/inventario_screen.dart';
import 'presentation/screens/ajustes_screen.dart';
import 'presentation/screens/detalle_producto_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    ShellRoute(
      builder: (context, state, child) => MainShell(child: child),
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const DashboardScreen(),
        ),
        GoRoute(
          path: '/escanear',
          builder: (context, state) => const EscanearScreen(),
        ),
        GoRoute(
          path: '/inventario',
          builder: (context, state) => const InventarioScreen(),
        ),
        GoRoute(
          path: '/ajustes',
          builder: (context, state) => const AjustesScreen(),
        ),
      ],
    ),
    GoRoute(
      path: '/inventario/:id',
      builder: (context, state) =>
          DetalleProductoScreen(productoId: state.pathParameters['id']!),
    ),
  ],
);