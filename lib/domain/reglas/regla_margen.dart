import '../models/producto.dart';

enum ClasificacionFinanciera { rentable, ajustado, perdida }

class ReglaMargen {
  static double precioMinimo(Producto producto, double costoFijoDiario) {
    final margenMinimo = producto.precioCompra * 0.15;
    final proporcionFija =
        (costoFijoDiario * producto.diasEnInventario) / producto.stock;
    return producto.precioCompra + margenMinimo + proporcionFija;
  }

  static ClasificacionFinanciera clasificar(
      Producto producto, double costoFijoDiario) {
    final min = precioMinimo(producto, costoFijoDiario);
    if (producto.precioVenta >= min * 1.15) {
      return ClasificacionFinanciera.rentable;
    } else if (producto.precioVenta >= min) {
      return ClasificacionFinanciera.ajustado;
    }
    return ClasificacionFinanciera.perdida;
  }

  static bool ventaCubreEquilibrio(Producto producto, double costoFijoDiario) {
    return producto.precioVenta >= precioMinimo(producto, costoFijoDiario);
  }
}