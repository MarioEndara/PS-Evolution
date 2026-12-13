import 'package:hive_flutter/hive_flutter.dart';

class HiveService {
  static const String boxProductos = 'productos';
  static const String boxConfig = 'config';
  static const String boxVentas = 'ventas';
  static const String boxCierres = 'cierres';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(boxProductos);
    await Hive.openBox(boxConfig);
    await Hive.openBox(boxVentas);
    await Hive.openBox(boxCierres);
  }

  static Box get productos => Hive.box(boxProductos);
  static Box get config => Hive.box(boxConfig);
  static Box get ventas => Hive.box(boxVentas);
  static Box get cierres => Hive.box(boxCierres);
}