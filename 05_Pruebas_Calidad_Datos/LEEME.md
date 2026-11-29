# Pruebas de verificación de calidad de datos

Script: `Pruebas_Calidad_Datos.sql` (se ejecuta en SSMS después de los scripts 01 a 05 de la EA3).

El script revisa las tres bases (`jardineria`, `Staging_Jardineria` y `DM_Jardineria`) con **50 pruebas** agrupadas en seis dimensiones de calidad:

| Dimensión | Qué comprueba |
|---|---|
| Completitud | Que no haya claves ni campos obligatorios vacíos, ni textos vacíos en lugar de NULL |
| Unicidad | Que no haya claves repetidas ni clientes duplicados |
| Integridad referencial | Que todo hecho tenga su dimensión y que Staging no tenga registros huérfanos |
| Validez | Rangos y listas válidas (cantidades y precios positivos, estados, países, calendario) |
| Exactitud y consistencia | Que el Data Mart cuadre con el origen (filas, unidades y ventas, también por categoría) |
| Calidad de texto | Que no queden caracteres dañados, barras invertidas ni espacios sobrantes |

Tipos de prueba:
- **Error**: el valor esperado es 0. Debe dar `PASS`; si da `FAIL` hay un problema de calidad.
- **Informativa**: defecto conocido de la fuente que se documenta y no se corrige. Debe dar el valor esperado y sale como `ADVERTENCIA (esperada)`.

## Resultado esperado

Con los datos cargados en la EA3: **45 pruebas PASS y 5 ADVERTENCIA (esperada)**, ninguna FAIL.

Como control, las mismas pruebas aplicadas a los datos de Staging **sin transformar** detectan los problemas que la EA3 corrigió (texto vacío en vez de NULL, cliente repetido, países mezclados, caracteres dañados, comillas con barra y espacios sobrantes). Esto demuestra que las pruebas sí encuentran errores y que la transformación los resolvió.

## Catálogo de pruebas

| ID | Dimensión | Prueba | Esperado | Tipo |
|---|---|---|---|---|
| C01 | Completitud | Hechos con alguna clave sustituta vacia o en cero | 0 | Error |
| C02 | Completitud | Hechos con cantidad, precio o total vacios | 0 | Error |
| C03 | Completitud | Productos sin codigo o sin nombre | 0 | Error |
| C04 | Completitud | Clientes sin nombre o sin ciudad | 0 | Error |
| C05 | Completitud | Empleados sin nombre completo o sin oficina | 0 | Error |
| C06 | Completitud | Textos vacios guardados como '' en productos, clientes y empleados (deben ser NULL) | 0 | Error |
| U01 | Unicidad | ID_detalle_pedido repetido en la tabla de hechos | 0 | Error |
| U02 | Unicidad | ID_producto repetido en Dim_Producto | 0 | Error |
| U03 | Unicidad | CodigoProducto repetido en Dim_Producto | 0 | Error |
| U04 | Unicidad | ID_cliente repetido en Dim_Cliente | 0 | Error |
| U05 | Unicidad | Clientes repetidos por nombre en Dim_Cliente | 0 | Error |
| U06 | Unicidad | ID_empleado repetido en Dim_Empleado | 0 | Error |
| U07 | Unicidad | Estados repetidos en Dim_Estado_Pedido | 0 | Error |
| U08 | Unicidad | Fechas repetidas en Dim_Tiempo | 0 | Error |
| R01 | Integridad referencial | Hechos cuyo SK_Tiempo no existe en Dim_Tiempo | 0 | Error |
| R02 | Integridad referencial | Hechos cuyo SK_Producto no existe en Dim_Producto | 0 | Error |
| R03 | Integridad referencial | Hechos cuyo SK_Cliente no existe en Dim_Cliente | 0 | Error |
| R04 | Integridad referencial | Hechos cuyo SK_Empleado no existe en Dim_Empleado | 0 | Error |
| R05 | Integridad referencial | Hechos cuyo SK_Estado no existe en Dim_Estado_Pedido | 0 | Error |
| R06 | Integridad referencial | Lineas de detalle (Staging) sin pedido | 0 | Error |
| R07 | Integridad referencial | Lineas de detalle (Staging) sin producto | 0 | Error |
| R08 | Integridad referencial | Pedidos (Staging) sin cliente | 0 | Error |
| R09 | Integridad referencial | Clientes (Staging) sin empleado representante | 0 | Error |
| V01 | Validez | Hechos con cantidad menor o igual a 0 | 0 | Error |
| V02 | Validez | Hechos con precio_unidad menor o igual a 0 | 0 | Error |
| V03 | Validez | Productos con precio_venta menor que precio_proveedor (venta con perdida) | 0 | Error |
| V04 | Validez | Productos con precio_venta menor o igual a 0 | 0 | Error |
| V05 | Validez | Clientes con limite de credito negativo | 0 | Error |
| V06 | Validez | Estados de pedido fuera de la lista (Entregado, Pendiente, Rechazado) | 0 | Error |
| V07 | Validez | Paises fuera de la lista estandar (clientes y oficinas) | 0 | Error |
| V08 | Validez | Meses, trimestres o semestres fuera de rango en Dim_Tiempo | 0 | Error |
| V09 | Validez | SK_Tiempo que no coincide con la fecha (aaaammdd) | 0 | Error |
| V10 | Validez | Calendario con dias faltantes (dias esperados menos dias cargados) | 0 | Error |
| K01 | Exactitud | Hechos donde total_linea es diferente de cantidad x precio_unidad | 0 | Error |
| K02 | Consistencia | Diferencia de filas: Fact_Ventas menos detalle_pedido del origen | 0 | Error |
| K03 | Consistencia | Diferencia de unidades: Fact_Ventas menos origen | 0 | Error |
| K04 | Consistencia | Diferencia de ventas: Fact_Ventas menos origen | 0 | Error |
| K05 | Consistencia | Diferencia de filas: Dim_Producto menos producto del origen | 0 | Error |
| K06 | Consistencia | Diferencia de filas: Dim_Cliente menos clientes distintos del origen | 0 | Error |
| K07 | Consistencia | Diferencia de filas: Dim_Empleado menos empleado del origen | 0 | Error |
| K08 | Consistencia | Diferencia de ventas por categoria (DM contra origen), categorias con diferencia | 0 | Error |
| K09 | Consistencia | Categorias con mas de una descripcion en Dim_Producto | 0 | Error |
| T01 | Calidad de texto | Textos con caracteres daniados (ej. A con tilde seguida de simbolo raro) | 0 | Error |
| T02 | Calidad de texto | Nombres de producto con barra invertida | 0 | Error |
| T03 | Calidad de texto | Textos con espacios al inicio, al final o dobles (producto y cliente) | 0 | Error |
| B01 | Regla de negocio (informativa) | Pedidos del origen sin lineas de detalle (no generan ventas) | 13 | Informativa |
| B02 | Regla de negocio (informativa) | Pedidos del origen con fecha esperada anterior a la fecha del pedido | 4 | Informativa |
| B03 | Regla de negocio (informativa) | Combinaciones pedido + numero_linea repetidas en el detalle del origen | 15 | Informativa |
| B04 | Regla de negocio (informativa) | Productos que nunca se vendieron | 129 | Informativa |
| B05 | Regla de negocio (informativa) | Categorias sin ninguna venta | 1 | Informativa |

## Evidencia

Guardar en `evidencias/` la captura del resultado de ejecutar el script (resumen y detalle).
