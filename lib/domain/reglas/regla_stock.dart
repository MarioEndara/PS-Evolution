import '../models/categoria.dart';
import '../models/producto.dart';

class ReglaStock {
  static bool stockBajo(Producto producto) {
    return producto.stock < producto.categoria.umbralStockBajo;
  }
}