import 'package:hive_flutter/hive_flutter.dart';

class HiveService {
  static const String boxProductos = 'productos';
  static const String boxConfig = 'config';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(boxProductos);
    await Hive.openBox(boxConfig);
  }

  static Box get productos => Hive.box(boxProductos);
  static Box get config => Hive.box(boxConfig);
}