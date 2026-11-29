# Proyecto integrador - Data Warehouse de Jardinería

**Base de Datos II** · Institución Universitaria Digital de Antioquia · Grupo 16
**Autora:** María Julieth Gómez Sarrazola · **Tutora:** Carolina Márquez Narváez

Repositorio con todas las evidencias de aprendizaje del curso: modelo estrella, base de Staging, proceso ETL hasta el Data Mart y pruebas de calidad de datos.

## Estructura de carpetas

```
Proyecto_Jardineria_DW/
├── 01_Datos_Origen/            Scripts de la base origen (jardineria)
├── 02_EA1_Modelo_Estrella/     Informe y diagrama del modelo estrella
├── 03_EA2_Staging/             Informe y scripts de la base Staging
├── 04_EA3_Proceso_ETL/         Informe, scripts 01-07 y evidencias del ETL
├── 05_Pruebas_Calidad_Datos/   Pruebas de verificación de calidad de datos
├── 06_Backups/                 Copias de seguridad (.bak)
└── 07_EA4_Integracion_Final/   Documento de entrega de la EA4
```

## Resumen de cada evidencia

| Evidencia | Contenido | Carpeta |
|---|---|---|
| EA1 | Modelo estrella: `Fact_Ventas` + 5 dimensiones | `02_EA1_Modelo_Estrella` |
| EA2 | Base `Staging_Jardineria` y carga con INSERT ... SELECT | `03_EA2_Staging` |
| EA3 | ETL completo: origen -> Staging -> `DM_Jardineria`, análisis de negocio y respaldos | `04_EA3_Proceso_ETL` |
| EA4 | Repositorio integrador y 50 pruebas de calidad de datos | `05_Pruebas_Calidad_Datos` |

## Cómo reproducir el proyecto (SQL Server + SSMS)

1. Ejecutar en orden los scripts de `04_EA3_Proceso_ETL/scripts` (01 a 05). Crean el origen, la Staging y el Data Mart.
2. Ejecutar `05_Pruebas_Calidad_Datos/Pruebas_Calidad_Datos.sql` para verificar la calidad de los datos.
3. Opcional: `06_Consultas_Analisis.sql` (respuestas de negocio) y `07_BK_Bases_de_Datos.sql` (respaldos, requiere la carpeta `C:\BK`).

## Resultados principales

- Datos cargados: 276 productos, 35 clientes, 31 empleados, 3 estados, 1.461 días de calendario y 318 hechos de venta.
- Control de integridad: 8.540 unidades y 217.738 en ventas coinciden entre origen, Staging y Data Mart.
- Producto más vendido por unidades: **Thymus Vulgaris (961)**; por ingresos: **Trachycarpus Fortunei (73.510)**.
- Calidad de datos: 50 pruebas; 45 PASS y 5 advertencias esperadas por defectos conocidos de la fuente.
