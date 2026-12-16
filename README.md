# PS Evolution

Aplicación móvil Flutter para la gestión financiera y de inventario de una tienda de consolas de videojuegos (PS3, PS4, PS5, Xbox Series S/X, Nintendo Switch OLED, PS Vita) y accesorios.

## Integrantes y aportes

| Integrante | Aporte concreto | Evidencia |
|---|---|---|
| Mario Endara | Análisis, diseño, implementación completa, pruebas y documentación | Todos los archivos y commits del repositorio |

> Modalidad: Individual.

## Problema

El negocio llevaba el inventario y las finanzas de forma manual (cuaderno/Excel). Esto impedía:
- Conocer el margen real por producto y plataforma.
- Saber a qué precio mínimo vender para cubrir la cuota del crédito emprendedor y los costos fijos.
- Detectar stock bajo o productos duplicados.
- Dar seguimiento a las fechas de pago del crédito.

## Objetivos

- **General:** diseñar e implementar una app móvil que apoye la gestión financiera y de inventario de una tienda de consolas y accesorios.
- **Específicos:**
  - Registrar productos mediante escaneo de códigos y consulta a una API externa.
  - Calcular el precio mínimo de venta (punto de equilibrio) por producto.
  - Clasificar financieramente cada producto (Rentable / Ajustado / Pérdida).
  - Alertar sobre ventas por debajo del equilibrio, stock bajo y fechas de pago del crédito.
  - Mostrar un dashboard con déficit acumulado, semáforo mensual y cumplimiento por mes del crédito.

## Propuesta de valor

PS Evolution responde a la pregunta: **"¿A cuánto debo vender cada producto para cubrir mi crédito, mis costos y ganar?"**

La app escanea un producto, obtiene datos de referencia, calcula su **precio mínimo de venta**, clasifica su rentabilidad y alerta sobre el crédito y el stock. Todo en un dashboard visual que muestra en tiempo real el déficit diario acumulado y el cumplimiento mensual.

## Innovación

Supera un inventario genérico al incorporar **reglas financieras propias**:
1. Cálculo de cuota del crédito (sistema francés).
2. Costo fijo diario a cubrir (cuota + costos fijos / 30).
3. Precio mínimo de venta por producto (punto de equilibrio).
4. Clasificación financiera (Rentable / Ajustado / Pérdida).
5. Alerta al vender por debajo del punto de equilibrio.
6. Déficit acumulado diario con saldo a favor y arrastre de déficit entre meses.
7. Cuenta regresiva al próximo pago (día 15) y semáforo mensual.
8. Gráfico dona de cumplimiento por mes del crédito (15 al 14) con comparación mes a mes.

## Funcionalidades

- **Dashboard financiero:** cuenta regresiva al pago, tarjeta del día (recaudado vs. meta), déficit acumulado, semáforo mensual, resumen financiero y gráfico dona.
- **Escanear:** cámara (`mobile_scanner`) para leer códigos de barras/QR + consulta a API + formulario de alta.
- **Inventario:** lista de productos con filtros por plataforma y estado de stock.
- **Detalle:** análisis financiero (precio mínimo, clasificación, cobertura del equilibrio), edición y eliminación.
- **Registrar venta:** descuenta stock, registra margen y actualiza el dashboard; alerta si la venta no cubre el equilibrio.
- **Ajustes:** configuración de crédito, costos fijos, tasa, plazo, día de pago y fecha de inicio.

## Arquitectura

┌─────────────────────────────────────────────┐
│ PRESENTATION (UI) │
│ Dashboard │ Escanear │ Inventario │ Ajustes │
│ Detalle producto │
└───────────────┬─────────────────────────────┘
│ Provider
┌───────────────▼─────────────────────────────┐
│ DOMAIN (lógica + reglas de negocio) │
│ Producto · Credito · CostosFijos · Venta │
│ ReglaCredito · ReglaMargen · ReglaStock │
│ ReglaSemaforo · ReglaDeficit │
└───────────────┬─────────────────────────────┘
│
┌───────────────▼──────────┐ ┌────────────────────┐
│ SERVICES │ │ DATA │
│ ApiService (CheapShark) │ │ InventarioRepository│
│ HiveService │ │ CreditoRepository │
│ │ │ VentaRepository │
│ │ │ CierreMensualRepo │
└───────────────┬──────────┘ └────────────────────┘
│
API externa · Cámara · Hive


## Tecnologías

- Flutter / Dart (SDK ^3.5.0)
- Provider (gestión de estado)
- Hive + hive_flutter (almacenamiento local)
- `mobile_scanner` (cámara para códigos de barras)
- `permission_handler` (permisos de cámara)
- `http` (consumo de API)
- `go_router` (navegación)
- `intl` (formato)

## APIs y sensores

- **Sensor:** cámara del dispositivo mediante `mobile_scanner` para escanear códigos de barras/QR.
- **API externa:** CheapShark API (`https://www.cheapshark.com/api/1.0`), gratuita y sin API key, para consultar datos de juegos por nombre. Se eligió tras descartar RAWG por requerir registro.
- **Tabla local de precios de referencia** para consolas y accesorios (ninguna API pública los cubre de forma fiable).

## Capturas

| Dashboard | Escanear | Inventario |
|---|---|---|
| ![Dashboard](docs/capturas/dashboard.jpg) | ![Escanear](docs/capturas/escanear.jpg) | ![Inventario](docs/capturas/inventario.jpg) |

| Detalle | Ajustes | Gráfico dona |
|---|---|---|
| ![Detalle](docs/capturas/detalle.jpg) | ![Ajustes](docs/capturas/ajustes.jpg) | ![Dona](docs/capturas/dona.jpg) |

## Video de demostración

[Ver video de demostración de PS Evolution (3-5 min)]
https://youtu.be/b3HdBmRyrmw
> El video muestra: problema, demo en dispositivo real, integración de cámara y API, innovación (reglas financieras), manejo de error de permiso y contribución individual.
> 
## Instalación y ejecución

### Requisitos
- Flutter 3.35+ instalado
- Android SDK configurado
- JDK 21 (Android Studio JBR)
- Dispositivo Android o emulador

### Pasos
```bash
git clone https://github.com/MarioEndara/PS-Evolution.git
cd PS-Evolution
flutter pub get
flutter run

APK
Descarga el APK instalable desde GitHub Releases:
APK v1.0.0

Capturas
Reemplaza las rutas por tus capturas reales en docs/capturas/.

Dashboard	Escanear	Inventario
https://docs/capturas/dashboard.png	https://docs/capturas/escanear.png	https://docs/capturas/inventario.png
Detalle	Ajustes	Gráfico dona
https://docs/capturas/detalle.png	https://docs/capturas/ajustes.png	https://docs/capturas/dona.png
Pruebas
#	Tipo	Entrada	Resultado esperado	Resultado observado	Corrección
1	Normal	Crédito 5000, 12%, 24m	Cuota ≈ $235.37	$226.92 (verificado)	—
2	Normal	Escanear código de juego	Detecta y consulta API	Detecta y muestra aviso/API	—
3	Normal	Registrar venta $600 (compra $400)	Stock baja, margen $200, déficit baja	Correcto	—
4	Error	Denegar permiso de cámara	Pantalla de permiso denegado + botón	Correcto	—
5	Error	Guardar producto sin nombre	Muestra "Requerido" y no guarda	Correcto	—
Decisiones técnicas
Gestión de estado: setState vs Provider vs Riverpod → Provider. Justificación: curva baja, suficiente para 5 pantallas, estándar en la materia. Consecuencia: si crece, migrar a Riverpod.

Almacenamiento: sqflite vs Hive → Hive. Justificación: objetos pequeños, rápido, sin SQL. Consecuencia: no apto para consultas relacionales complejas; aquí no se necesitan.

API externa: RAWG vs CheapShark vs tabla local → híbrida CheapShark + tabla local. Justificación: CheapShark no requiere API key (RAWG sí) y la tabla local cubre consolas. Consecuencia: la tabla local debe mantenerse manualmente.

Cálculo financiero: librería externa vs implementación propia → propia en domain/reglas/. Justificación: fórmulas simples y control de redondeos. Consecuencia: hay que probar bordes (tasa 0, plazo 1).

Uso de inteligencia artificial
Consulta	Evaluación	Decisión	Validación
Cómo calcular la cuota del crédito en Dart	Propuesta inicial simple monto/plazo (ignora interés)	Modificada a sistema francés con tasa mensual	Prueba unitaria: cuota verificada con calculadora
Qué API usar para consolas	IA sugirió RAWG sola	Modificada a CheapShark (sin registro) + tabla local	Comparación manual de 10 productos
Cómo persistir inventario y crédito	IA propuso sqflite	Modificada a Hive por objetos pequeños	Prueba de guardado/recuperación tras cerrar app
Limitaciones
La API de CheapShark busca por nombre de juego, no por código de barras EAN; si el código es numérico, la app permite llenar los datos manualmente.

La tabla local de precios de consolas y accesorios no se actualiza automáticamente.

La notificación al final del día es in-app (aviso al abrir), no una notificación push nativa.

Mejoras futuras
Integrar notificación local real (flutter_local_notifications) para el cierre diario.

Ampliar la API para consolas y accesorios (o una base de datos propia).

Exportar reportes mensuales a PDF/Excel.

Multiusuario y sincronización en la nube.

Modo offline completo con caché de API.

Pantalla de historial de ventas con filtros por fecha.
