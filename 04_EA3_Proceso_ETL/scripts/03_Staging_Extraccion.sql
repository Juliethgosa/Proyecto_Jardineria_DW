/* =====================================================================
   EA3 - Proceso ETL | Grupo 16 | Base de Datos II
   Script 03: EXTRACCION  origen (jardineria) -> Staging_Jardineria
   Se vuelven a crear las tablas stg_ y se cargan con INSERT ... SELECT.
   Los datos se copian TAL CUAL (sin limpiar); la limpieza es el script 04.
   ===================================================================== */
USE Staging_Jardineria;
GO
DROP TABLE IF EXISTS dbo.stg_detalle_pedido;
DROP TABLE IF EXISTS dbo.stg_pedido;
DROP TABLE IF EXISTS dbo.stg_cliente;
DROP TABLE IF EXISTS dbo.stg_producto;
DROP TABLE IF EXISTS dbo.stg_categoria_producto;
DROP TABLE IF EXISTS dbo.stg_empleado;
DROP TABLE IF EXISTS dbo.stg_oficina;
GO
CREATE TABLE dbo.stg_oficina (
    ID_oficina   INT,
    Descripcion  VARCHAR(10),
    ciudad       VARCHAR(30),
    pais         VARCHAR(50),
    fecha_carga  DATETIME DEFAULT GETDATE()
);
CREATE TABLE dbo.stg_empleado (
    ID_empleado  INT,
    nombre       VARCHAR(50),
    apellido1    VARCHAR(50),
    apellido2    VARCHAR(50),
    puesto       VARCHAR(50),
    ID_oficina   INT,
    ID_jefe      INT,
    fecha_carga  DATETIME DEFAULT GETDATE()
);
CREATE TABLE dbo.stg_categoria_producto (
    Id_Categoria   INT,
    Desc_Categoria VARCHAR(50),
    fecha_carga    DATETIME DEFAULT GETDATE()
);
CREATE TABLE dbo.stg_producto (
    ID_producto      INT,
    CodigoProducto   VARCHAR(15),
    nombre           VARCHAR(70),
    Categoria        INT,
    dimensiones      VARCHAR(25),
    proveedor        VARCHAR(50),
    precio_venta     NUMERIC(15,2),
    precio_proveedor NUMERIC(15,2),
    fecha_carga      DATETIME DEFAULT GETDATE()
);
CREATE TABLE dbo.stg_cliente (
    ID_cliente             INT,
    nombre_cliente         VARCHAR(50),
    nombre_contacto        VARCHAR(30),
    apellido_contacto      VARCHAR(30),
    ciudad                 VARCHAR(50),
    region                 VARCHAR(50),
    pais                   VARCHAR(50),
    codigo_postal          VARCHAR(10),
    ID_empleado_rep_ventas INT,
    limite_credito         NUMERIC(15,2),
    fecha_carga            DATETIME DEFAULT GETDATE()
);
CREATE TABLE dbo.stg_pedido (
    ID_pedido    INT,
    fecha_pedido DATE,
    estado       VARCHAR(15),
    ID_cliente   INT,
    fecha_carga  DATETIME DEFAULT GETDATE()
);
CREATE TABLE dbo.stg_detalle_pedido (
    ID_detalle_pedido INT,
    ID_pedido         INT,
    ID_producto       INT,
    cantidad          INT,
    precio_unidad     NUMERIC(15,2),
    numero_linea      SMALLINT,
    fecha_carga       DATETIME DEFAULT GETDATE()
);
GO
-- ---------- EXTRACCION (INSERT ... SELECT desde el origen) ----------
INSERT INTO dbo.stg_oficina (ID_oficina, Descripcion, ciudad, pais)
SELECT ID_oficina, Descripcion, ciudad, pais FROM jardineria.dbo.oficina;

INSERT INTO dbo.stg_empleado (ID_empleado, nombre, apellido1, apellido2, puesto, ID_oficina, ID_jefe)
SELECT ID_empleado, nombre, apellido1, apellido2, puesto, ID_oficina, ID_jefe FROM jardineria.dbo.empleado;

INSERT INTO dbo.stg_categoria_producto (Id_Categoria, Desc_Categoria)
SELECT Id_Categoria, Desc_Categoria FROM jardineria.dbo.Categoria_producto;

INSERT INTO dbo.stg_producto (ID_producto, CodigoProducto, nombre, Categoria, dimensiones, proveedor, precio_venta, precio_proveedor)
SELECT ID_producto, CodigoProducto, nombre, Categoria, dimensiones, proveedor, precio_venta, precio_proveedor FROM jardineria.dbo.producto;

INSERT INTO dbo.stg_cliente (ID_cliente, nombre_cliente, nombre_contacto, apellido_contacto, ciudad, region, pais, codigo_postal, ID_empleado_rep_ventas, limite_credito)
SELECT ID_cliente, nombre_cliente, nombre_contacto, apellido_contacto, ciudad, region, pais, codigo_postal, ID_empleado_rep_ventas, limite_credito FROM jardineria.dbo.cliente;

INSERT INTO dbo.stg_pedido (ID_pedido, fecha_pedido, estado, ID_cliente)
SELECT ID_pedido, fecha_pedido, estado, ID_cliente FROM jardineria.dbo.pedido;

INSERT INTO dbo.stg_detalle_pedido (ID_detalle_pedido, ID_pedido, ID_producto, cantidad, precio_unidad, numero_linea)
SELECT ID_detalle_pedido, ID_pedido, ID_producto, cantidad, precio_unidad, numero_linea FROM jardineria.dbo.detalle_pedido;
GO
-- ---------- VERIFICACION DE INTEGRIDAD: origen vs staging ----------
SELECT prueba, origen, staging,
       CASE WHEN origen = staging THEN 'OK' ELSE 'REVISAR' END AS resultado
FROM (
    SELECT 1 AS n, 'Filas oficina' AS prueba,
           (SELECT COUNT(*) FROM jardineria.dbo.oficina) AS origen,
           (SELECT COUNT(*) FROM dbo.stg_oficina) AS staging
    UNION ALL SELECT 2, 'Filas empleado', (SELECT COUNT(*) FROM jardineria.dbo.empleado), (SELECT COUNT(*) FROM dbo.stg_empleado)
    UNION ALL SELECT 3, 'Filas categoria', (SELECT COUNT(*) FROM jardineria.dbo.Categoria_producto), (SELECT COUNT(*) FROM dbo.stg_categoria_producto)
    UNION ALL SELECT 4, 'Filas producto', (SELECT COUNT(*) FROM jardineria.dbo.producto), (SELECT COUNT(*) FROM dbo.stg_producto)
    UNION ALL SELECT 5, 'Filas cliente', (SELECT COUNT(*) FROM jardineria.dbo.cliente), (SELECT COUNT(*) FROM dbo.stg_cliente)
    UNION ALL SELECT 6, 'Filas pedido', (SELECT COUNT(*) FROM jardineria.dbo.pedido), (SELECT COUNT(*) FROM dbo.stg_pedido)
    UNION ALL SELECT 7, 'Filas detalle_pedido', (SELECT COUNT(*) FROM jardineria.dbo.detalle_pedido), (SELECT COUNT(*) FROM dbo.stg_detalle_pedido)
    UNION ALL SELECT 8, 'Suma cantidad (unidades)',
           (SELECT SUM(cantidad) FROM jardineria.dbo.detalle_pedido),
           (SELECT SUM(cantidad) FROM dbo.stg_detalle_pedido)
    UNION ALL SELECT 9, 'Suma cantidad x precio_unidad',
           (SELECT CAST(SUM(cantidad * precio_unidad) AS DECIMAL(18,2)) FROM jardineria.dbo.detalle_pedido),
           (SELECT CAST(SUM(cantidad * precio_unidad) AS DECIMAL(18,2)) FROM dbo.stg_detalle_pedido)
) x
ORDER BY n;
GO
-- Integridad referencial dentro de Staging (todas deben dar 0)
SELECT 'Detalles sin pedido' AS prueba, COUNT(*) AS filas_problema
FROM dbo.stg_detalle_pedido d WHERE NOT EXISTS (SELECT 1 FROM dbo.stg_pedido p WHERE p.ID_pedido = d.ID_pedido)
UNION ALL
SELECT 'Detalles sin producto', COUNT(*)
FROM dbo.stg_detalle_pedido d WHERE NOT EXISTS (SELECT 1 FROM dbo.stg_producto p WHERE p.ID_producto = d.ID_producto)
UNION ALL
SELECT 'Pedidos sin cliente', COUNT(*)
FROM dbo.stg_pedido p WHERE NOT EXISTS (SELECT 1 FROM dbo.stg_cliente c WHERE c.ID_cliente = p.ID_cliente)
UNION ALL
SELECT 'Clientes sin empleado representante', COUNT(*)
FROM dbo.stg_cliente c WHERE NOT EXISTS (SELECT 1 FROM dbo.stg_empleado e WHERE e.ID_empleado = c.ID_empleado_rep_ventas)
UNION ALL
SELECT 'Productos sin categoria', COUNT(*)
FROM dbo.stg_producto p WHERE NOT EXISTS (SELECT 1 FROM dbo.stg_categoria_producto c WHERE c.Id_Categoria = p.Categoria);
GO
