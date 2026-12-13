import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'presentation/providers/inventario_provider.dart';
import 'presentation/providers/credito_provider.dart';
import 'presentation/providers/venta_provider.dart';
import 'presentation/providers/cierre_mensual_provider.dart';
import 'router.dart';
import 'services/hive_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => InventarioProvider()..cargar()),
        ChangeNotifierProvider(create: (_) => CreditoProvider()..cargar()),
        ChangeNotifierProvider(create: (_) => VentaProvider()..cargar()),
        ChangeNotifierProvider(create: (_) => CierreMensualProvider()..cargar()),
      ],
      child: MaterialApp.router(
        title: 'PS Evolution',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF0B101E), // Fondo oscuro azulado
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFFE5C07B), // Dorado
            secondary: Color(0xFFE5C07B),
            surface: Color(0xFF151E32), // Fondo de las tarjetas
            onPrimary: Colors.black,
            onSurface: Colors.white,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF0B101E),
            elevation: 0,
            centerTitle: false,
            titleTextStyle: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
            iconTheme: IconThemeData(color: Color(0xFFE5C07B)),
          ),
          cardTheme: CardThemeData(
            color: const Color(0xFF151E32),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
            ),
          ),
          bottomNavigationBarTheme: const BottomNavigationBarThemeData(
            backgroundColor: Color(0xFF151E32),
            selectedItemColor: Color(0xFFE5C07B),
            unselectedItemColor: Colors.white54,
            type: BottomNavigationBarType.fixed,
          ),
        ),
        routerConfig: appRouter,
      ),
    );
  }
}