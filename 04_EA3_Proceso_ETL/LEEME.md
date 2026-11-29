# EA3 - Proceso ETL (origen -> Staging -> Data Mart)

Orden de ejecución en SQL Server Management Studio (SSMS):

| Paso | Script | Qué hace |
|---|---|---|
| 1 | `01_Origen_jardineria.sql` | Recrea la base origen `jardineria` |
| 2 | `02_Verificar_Staging.sql` | Revisa disponibilidad y consistencia de Staging |
| 3 | `03_Staging_Extraccion.sql` | Extracción: recrea y carga las tablas `stg_` |
| 4 | `04_Transformacion.sql` | Transformación: limpieza, normalización, duplicados |
| 5 | `05_DataMart_Creacion_y_Carga.sql` | Crea `DM_Jardineria` y carga dimensiones y hechos |
| 6 | `06_Consultas_Analisis.sql` | Consultas de negocio (producto más vendido, etc.) |
| 7 | `07_BK_Bases_de_Datos.sql` | Copias de seguridad .bak (la carpeta `C:\BK` debe existir) |

`evidencias/` tiene las capturas de los resultados de cada script.
