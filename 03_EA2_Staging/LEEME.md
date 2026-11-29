# EA2 - Base de datos de Staging

- Informe: `EA2_Grupo16_Staging_Jardineria.pdf` (y versión Word).
- `scripts/01_Jardineria_corregido.sql`: crea la base origen a partir del material de estudio, con las correcciones explicadas en el informe.
- `scripts/02_Staging_Jardineria.sql`: crea `Staging_Jardineria` y carga las tablas `stg_` con INSERT ... SELECT.
- `scripts/03_BK_Jardineria_y_Staging.sql`: copias de seguridad (.bak) de las dos bases.

Nota: en la EA3 las tablas de Staging se recrearon, porque les faltaban las columnas `CodigoProducto` e `ID_detalle_pedido` del modelo estrella.
