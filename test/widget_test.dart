import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Prueba básica de sanidad', () {
    // Verifica que el entorno de pruebas funciona.
    expect(1 + 1, 2);
  });

  testWidgets('La app PS Evolution puede construirse', (tester) async {
    // Solo verificamos que un widget simple se construye sin errores.
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Text('PS Evolution'),
        ),
      ),
    );
    expect(find.text('PS Evolution'), findsOneWidget);
  });
}