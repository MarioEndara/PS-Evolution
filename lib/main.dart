import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'presentation/providers/inventario_provider.dart';
import 'presentation/providers/credito_provider.dart';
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
      ],
      child: MaterialApp.router(
        title: 'PS Evolution',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        routerConfig: appRouter,
      ),
    );
  }
}