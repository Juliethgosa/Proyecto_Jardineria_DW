/* =====================================================================
   EA3 - Proceso ETL | Grupo 16 | Base de Datos II
   Script 02: Revision de la base Staging (disponibilidad y consistencia)
   Instruccion 1 de la guia: verificar que Staging existe y que su
   estructura es consistente con el origen y con el modelo estrella.
   ===================================================================== */
USE master;
GO
-- 1) Que bases de datos existen
SELECT name AS base_datos, state_desc AS estado, create_date AS fecha_creacion
FROM sys.databases
WHERE name IN ('jardineria', 'Staging_Jardineria', 'DM_Jardineria')
ORDER BY name;
GO
-- 2) Si Staging no existe se crea (si ya existe no pasa nada)
IF DB_ID('Staging_Jardineria') IS NULL
BEGIN
    CREATE DATABASE Staging_Jardineria;
    PRINT 'Staging_Jardineria no existia, se creo ahora.';
END
ELSE
    PRINT 'Staging_Jardineria ya existe (creada en la EA2).';
GO
USE Staging_Jardineria;
GO
-- 3) Tablas que hay hoy en Staging y cuantas filas tienen
SELECT t.name AS tabla_staging, SUM(p.rows) AS filas
FROM sys.tables t
JOIN sys.partitions p ON p.object_id = t.object_id AND p.index_id IN (0, 1)
GROUP BY t.name
ORDER BY t.name;
GO
-- 4) Comparacion de filas: tabla origen vs tabla staging
;WITH o AS (
    SELECT t.name, SUM(p.rows) AS filas
    FROM jardineria.sys.tables t
    JOIN jardineria.sys.partitions p ON p.object_id = t.object_id AND p.index_id IN (0, 1)
    GROUP BY t.name
),
s AS (
    SELECT t.name, SUM(p.rows) AS filas
    FROM Staging_Jardineria.sys.tables t
    JOIN Staging_Jardineria.sys.partitions p ON p.object_id = t.object_id AND p.index_id IN (0, 1)
    GROUP BY t.name
)
SELECT o.name AS tabla_origen,
       o.filas AS filas_origen,
       s.name  AS tabla_staging,
       s.filas AS filas_staging,
       CASE WHEN s.name IS NULL THEN 'No se usa en el modelo estrella'
            WHEN o.filas = s.filas THEN 'Mismo numero de filas'
            ELSE 'Diferente: hay que recargar' END AS resultado
FROM o
LEFT JOIN s ON LOWER(s.name) = LOWER('stg_' + o.name)
ORDER BY o.name;
GO
-- 5) Columnas clave que el modelo estrella necesita (CodigoProducto e ID_detalle_pedido)
SELECT 'stg_producto' AS tabla, 'CodigoProducto' AS columna_requerida,
       CASE WHEN COL_LENGTH('dbo.stg_producto', 'CodigoProducto') IS NULL THEN 'FALTA' ELSE 'OK' END AS estado
UNION ALL
SELECT 'stg_detalle_pedido', 'ID_detalle_pedido',
       CASE WHEN COL_LENGTH('dbo.stg_detalle_pedido', 'ID_detalle_pedido') IS NULL THEN 'FALTA' ELSE 'OK' END;
GO
/* Lectura: si en el punto 5 aparece FALTA, la Staging de la EA2 se hizo con la
   version del origen que no tenia esas columnas. No es problema: el script 03
   vuelve a crear las tablas stg_ con la estructura correcta y las recarga. */
