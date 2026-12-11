# PS Evolution

Aplicación móvil Flutter para la gestión financiera y de inventario de una tienda de consolas de videojuegos (PS3, PS4, PS5, Xbox Series S/X, Nintendo Switch OLED, PS Vita) y accesorios.

## Problema

El negocio lleva el inventario y las finanzas de forma manual (cuaderno/Excel). Esto impide:
- Conocer el margen real por producto y plataforma.
- Saber a qué precio mínimo vender para cubrir la cuota del crédito y los costos fijos.
- Detectar stock bajo o productos duplicados.
- Dar seguimiento a las fechas de pago del crédito emprendedor.

## Propuesta de valor

PS Evolution responde a la pregunta: **"¿A cuánto debo vender cada producto para cubrir mi crédito, mis costos y ganar?"**

La app escanea el código de un producto, obtiene datos de referencia, calcula su **precio mínimo de venta** (punto de equilibrio), clasifica su rentabilidad y alerta sobre el crédito y el stock.

## Innovación

Supera un inventario genérico al incorporar **reglas financieras propias**:
1. Cálculo de cuota del crédito (sistema francés).
2. Costo fijo diario a cubrir.
3. Precio mínimo de venta por producto.
4. Clasificación financiera (Rentable / Ajustado / Pérdida).
5. Alerta al vender por debajo del punto de equilibrio.
6. Progreso y fechas del crédito.
7. Semáforo de rentabilidad mensual.

## Tecnologías

- Flutter / Dart
- Provider (gestión de estado)
- Hive (almacenamiento local)
- Cámara (`mobile_scanner`) para escaneo de códigos
- API híbrida: RAWG (metadatos de juegos) + tabla local de precios de consolas/accesorios

## Estado del proyecto

En desarrollo. Primer commit: definición del problema y propuesta preliminar.

## Autor

- Nombre: Mario Endara
- Repositorio: https://github.com/MarioEndara/PS-Evolution
- Modalidad: Individual