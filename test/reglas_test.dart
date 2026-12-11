import 'package:flutter_test/flutter_test.dart';
import 'package:ps_evolution/domain/models/credito.dart';
import 'package:ps_evolution/domain/models/producto.dart';
import 'package:ps_evolution/domain/models/categoria.dart';
import 'package:ps_evolution/domain/models/plataforma.dart';
import 'package:ps_evolution/domain/reglas/regla_credito.dart';
import 'package:ps_evolution/domain/reglas/regla_margen.dart';

void main() {
  test('Cuota del crédito - sistema francés', () {
    final credito = Credito(
      montoTotal: 5000,
      tasaInteresAnual: 12,
      plazoMeses: 24,
      fechaInicio: DateTime(2026, 1, 1),
      diaPago: 15,
    );
    final cuota = ReglaCredito.calcularCuota(credito);
    expect(cuota, closeTo(235.37, 0.5));
  });

  test('Producto rentable', () {
    final producto = Producto(
      id: '1',
      codigoBarras: '123',
      nombre: 'PS5',
      plataforma: Plataforma.ps5,
      categoria: Categoria.consola,
      precioCompra: 400,
      precioVenta: 600,
      stock: 3,
      fechaIngreso: DateTime.now(),
    );
    final clasif = ReglaMargen.clasificar(producto, 10);
    expect(clasif, ClasificacionFinanciera.rentable);
  });
}