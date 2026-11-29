/* =====================================================================
   02_Staging_Jardineria.sql
   Base de datos Staging a partir de la base de datos jardineria (SQL Server)
   Orden de ejecucion: primero 01_Jardineria_corregido.sql y luego este script.

   Contenido:
   PARTE 1. Creacion de la base de datos Staging_Jardineria
   PARTE 2. Creacion de las tablas stg_ (estructura)
   PARTE 3. Consultas de extraccion y carga (INSERT ... SELECT)
   PARTE 4. Consultas de validacion
   ===================================================================== */

/* ---------------------------------------------------------------------
   PARTE 1. Creacion de la base de datos
   --------------------------------------------------------------------- */
USE master;
GO
IF DB_ID('Staging_Jardineria') IS NOT NULL
BEGIN
    ALTER DATABASE Staging_Jardineria SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE Staging_Jardineria;
END
GO
CREATE DATABASE Staging_Jardineria;
GO
USE Staging_Jardineria;
GO

/* ---------------------------------------------------------------------
   PARTE 2. Tablas de staging
   - Prefijo stg_ en cada tabla.
   - Mismos nombres y tipos de dato que la base de origen.
   - Sin llaves primarias ni foraneas: el staging recibe los datos tal como
     vienen (incluidos los que tienen problemas) y se revisan despues.
   - fecha_carga guarda el momento en que se copio cada registro.
   --------------------------------------------------------------------- */
CREATE TABLE stg_oficina (
    ID_oficina   INT         NOT NULL,
    Descripcion  VARCHAR(10) NOT NULL,
    ciudad       VARCHAR(30) NOT NULL,
    pais         VARCHAR(50) NOT NULL,
    fecha_carga  DATETIME    NOT NULL DEFAULT GETDATE()
);

CREATE TABLE stg_empleado (
    ID_empleado  INT         NOT NULL,
    nombre       VARCHAR(50) NOT NULL,
    apellido1    VARCHAR(50) NOT NULL,
    apellido2    VARCHAR(50) NULL,
    puesto       VARCHAR(50) NULL,
    ID_oficina   INT         NOT NULL,
    ID_jefe      INT         NULL,
    fecha_carga  DATETIME    NOT NULL DEFAULT GETDATE()
);

CREATE TABLE stg_categoria_producto (
    Id_Categoria    INT         NOT NULL,
    Desc_Categoria  VARCHAR(50) NOT NULL,
    fecha_carga     DATETIME    NOT NULL DEFAULT GETDATE()
);

CREATE TABLE stg_producto (
    ID_producto       VARCHAR(15)   NOT NULL,
    nombre            VARCHAR(70)   NOT NULL,
    Categoria         INT           NOT NULL,
    dimensiones       VARCHAR(25)   NULL,
    proveedor         VARCHAR(50)   NULL,
    precio_venta      NUMERIC(15,2) NOT NULL,
    precio_proveedor  NUMERIC(15,2) NULL,
    fecha_carga       DATETIME      NOT NULL DEFAULT GETDATE()
);

CREATE TABLE stg_cliente (
    ID_cliente              INT           NOT NULL,
    nombre_cliente          VARCHAR(50)   NOT NULL,
    nombre_contacto         VARCHAR(30)   NULL,
    apellido_contacto       VARCHAR(30)   NULL,
    ciudad                  VARCHAR(50)   NOT NULL,
    region                  VARCHAR(50)   NULL,
    pais                    VARCHAR(50)   NULL,
    codigo_postal           VARCHAR(10)   NULL,
    ID_empleado_rep_ventas  INT           NULL,
    limite_credito          NUMERIC(15,2) NULL,
    fecha_carga             DATETIME      NOT NULL DEFAULT GETDATE()
);

CREATE TABLE stg_pedido (
    ID_pedido     INT         NOT NULL,
    fecha_pedido  DATE        NOT NULL,
    estado        VARCHAR(15) NOT NULL,
    ID_cliente    INT         NOT NULL,
    fecha_carga   DATETIME    NOT NULL DEFAULT GETDATE()
);

CREATE TABLE stg_detalle_pedido (
    ID_pedido      INT           NOT NULL,
    ID_producto    VARCHAR(15)   NOT NULL,
    cantidad       INT           NOT NULL,
    precio_unidad  NUMERIC(15,2) NOT NULL,
    numero_linea   SMALLINT      NOT NULL,
    fecha_carga    DATETIME      NOT NULL DEFAULT GETDATE()
);
GO

/* ---------------------------------------------------------------------
   PARTE 3. Consultas de extraccion y carga
   Se vacia cada tabla antes de cargarla para poder repetir el proceso.
   La tabla pago no se traslada (no se usa en las preguntas de negocio).
   --------------------------------------------------------------------- */

-- 3.1 oficina
TRUNCATE TABLE Staging_Jardineria.dbo.stg_oficina;
INSERT INTO Staging_Jardineria.dbo.stg_oficina (ID_oficina, Descripcion, ciudad, pais)
SELECT ID_oficina, Descripcion, ciudad, pais
FROM jardineria.dbo.oficina;

-- 3.2 empleado
TRUNCATE TABLE Staging_Jardineria.dbo.stg_empleado;
INSERT INTO Staging_Jardineria.dbo.stg_empleado
       (ID_empleado, nombre, apellido1, apellido2, puesto, ID_oficina, ID_jefe)
SELECT ID_empleado, nombre, apellido1, apellido2, puesto, ID_oficina, ID_jefe
FROM jardineria.dbo.empleado;

-- 3.3 categoria de producto
TRUNCATE TABLE Staging_Jardineria.dbo.stg_categoria_producto;
INSERT INTO Staging_Jardineria.dbo.stg_categoria_producto (Id_Categoria, Desc_Categoria)
SELECT Id_Categoria, Desc_Categoria
FROM jardineria.dbo.Categoria_producto;

-- 3.4 producto
TRUNCATE TABLE Staging_Jardineria.dbo.stg_producto;
INSERT INTO Staging_Jardineria.dbo.stg_producto
       (ID_producto, nombre, Categoria, dimensiones, proveedor, precio_venta, precio_proveedor)
SELECT ID_producto, nombre, Categoria, dimensiones, proveedor, precio_venta, precio_proveedor
FROM jardineria.dbo.producto;

-- 3.5 cliente
TRUNCATE TABLE Staging_Jardineria.dbo.stg_cliente;
INSERT INTO Staging_Jardineria.dbo.stg_cliente
       (ID_cliente, nombre_cliente, nombre_contacto, apellido_contacto, ciudad, region,
        pais, codigo_postal, ID_empleado_rep_ventas, limite_credito)
SELECT ID_cliente, nombre_cliente, nombre_contacto, apellido_contacto, ciudad, region,
       pais, codigo_postal, ID_empleado_rep_ventas, limite_credito
FROM jardineria.dbo.cliente;

-- 3.6 pedido
TRUNCATE TABLE Staging_Jardineria.dbo.stg_pedido;
INSERT INTO Staging_Jardineria.dbo.stg_pedido (ID_pedido, fecha_pedido, estado, ID_cliente)
SELECT ID_pedido, fecha_pedido, estado, ID_cliente
FROM jardineria.dbo.pedido;

-- 3.7 detalle_pedido
TRUNCATE TABLE Staging_Jardineria.dbo.stg_detalle_pedido;
INSERT INTO Staging_Jardineria.dbo.stg_detalle_pedido
       (ID_pedido, ID_producto, cantidad, precio_unidad, numero_linea)
SELECT ID_pedido, ID_producto, cantidad, precio_unidad, numero_linea
FROM jardineria.dbo.detalle_pedido;
GO

/* ---------------------------------------------------------------------
   PARTE 4. Validacion
   --------------------------------------------------------------------- */

-- 4.1 Conteo de registros: origen contra staging (la diferencia debe ser 0)
SELECT tabla, registros_origen, registros_staging,
       registros_origen - registros_staging AS diferencia
FROM (
    SELECT 'oficina' AS tabla,
           (SELECT COUNT(*) FROM jardineria.dbo.oficina) AS registros_origen,
           (SELECT COUNT(*) FROM Staging_Jardineria.dbo.stg_oficina) AS registros_staging
    UNION ALL
    SELECT 'empleado',
           (SELECT COUNT(*) FROM jardineria.dbo.empleado),
           (SELECT COUNT(*) FROM Staging_Jardineria.dbo.stg_empleado)
    UNION ALL
    SELECT 'Categoria_producto',
           (SELECT COUNT(*) FROM jardineria.dbo.Categoria_producto),
           (SELECT COUNT(*) FROM Staging_Jardineria.dbo.stg_categoria_producto)
    UNION ALL
    SELECT 'producto',
           (SELECT COUNT(*) FROM jardineria.dbo.producto),
           (SELECT COUNT(*) FROM Staging_Jardineria.dbo.stg_producto)
    UNION ALL
    SELECT 'cliente',
           (SELECT COUNT(*) FROM jardineria.dbo.cliente),
           (SELECT COUNT(*) FROM Staging_Jardineria.dbo.stg_cliente)
    UNION ALL
    SELECT 'pedido',
           (SELECT COUNT(*) FROM jardineria.dbo.pedido),
           (SELECT COUNT(*) FROM Staging_Jardineria.dbo.stg_pedido)
    UNION ALL
    SELECT 'detalle_pedido',
           (SELECT COUNT(*) FROM jardineria.dbo.detalle_pedido),
           (SELECT COUNT(*) FROM Staging_Jardineria.dbo.stg_detalle_pedido)
) AS v;

-- 4.2 Sumas de control: los valores de origen y de staging deben ser iguales
SELECT 'SUM(cantidad) en detalle_pedido' AS control,
       (SELECT SUM(cantidad) FROM jardineria.dbo.detalle_pedido) AS origen,
       (SELECT SUM(cantidad) FROM Staging_Jardineria.dbo.stg_detalle_pedido) AS staging
UNION ALL
SELECT 'SUM(cantidad * precio_unidad) en detalle_pedido',
       (SELECT SUM(cantidad * precio_unidad) FROM jardineria.dbo.detalle_pedido),
       (SELECT SUM(cantidad * precio_unidad) FROM Staging_Jardineria.dbo.stg_detalle_pedido)
UNION ALL
SELECT 'SUM(precio_venta) en producto',
       (SELECT SUM(precio_venta) FROM jardineria.dbo.producto),
       (SELECT SUM(precio_venta) FROM Staging_Jardineria.dbo.stg_producto)
UNION ALL
SELECT 'SUM(limite_credito) en cliente',
       (SELECT SUM(limite_credito) FROM jardineria.dbo.cliente),
       (SELECT SUM(limite_credito) FROM Staging_Jardineria.dbo.stg_cliente);

-- 4.3 Revision de calidad sobre los datos ya cargados en staging
SELECT 'Lineas de detalle_pedido cuyo pedido no existe' AS revision, COUNT(*) AS registros
FROM Staging_Jardineria.dbo.stg_detalle_pedido d
WHERE NOT EXISTS (SELECT 1 FROM Staging_Jardineria.dbo.stg_pedido p WHERE p.ID_pedido = d.ID_pedido)
UNION ALL
SELECT 'Pedidos cuyo cliente no existe', COUNT(*)
FROM Staging_Jardineria.dbo.stg_pedido p
WHERE NOT EXISTS (SELECT 1 FROM Staging_Jardineria.dbo.stg_cliente c WHERE c.ID_cliente = p.ID_cliente)
UNION ALL
SELECT 'Pedidos sin lineas de detalle', COUNT(*)
FROM Staging_Jardineria.dbo.stg_pedido p
WHERE NOT EXISTS (SELECT 1 FROM Staging_Jardineria.dbo.stg_detalle_pedido d WHERE d.ID_pedido = p.ID_pedido)
UNION ALL
SELECT 'Productos sin ventas', COUNT(*)
FROM Staging_Jardineria.dbo.stg_producto p
WHERE NOT EXISTS (SELECT 1 FROM Staging_Jardineria.dbo.stg_detalle_pedido d WHERE d.ID_producto = p.ID_producto)
UNION ALL
SELECT 'Categorias sin productos', COUNT(*)
FROM Staging_Jardineria.dbo.stg_categoria_producto c
WHERE NOT EXISTS (SELECT 1 FROM Staging_Jardineria.dbo.stg_producto p WHERE p.Categoria = c.Id_Categoria)
UNION ALL
SELECT 'Productos con espacios sobrantes en el nombre', COUNT(*)
FROM Staging_Jardineria.dbo.stg_producto
WHERE DATALENGTH(nombre) <> DATALENGTH(LTRIM(RTRIM(nombre)));

-- 4.4 Las tres preguntas de negocio resueltas con los datos del staging
-- a) Producto mas vendido (por unidades)
SELECT TOP 1 p.nombre, SUM(d.cantidad) AS unidades_vendidas
FROM Staging_Jardineria.dbo.stg_detalle_pedido d
JOIN Staging_Jardineria.dbo.stg_producto p ON p.ID_producto = d.ID_producto
GROUP BY p.ID_producto, p.nombre
ORDER BY unidades_vendidas DESC;

-- b) Categoria con mas productos
SELECT TOP 1 c.Desc_Categoria, COUNT(*) AS total_productos
FROM Staging_Jardineria.dbo.stg_producto p
JOIN Staging_Jardineria.dbo.stg_categoria_producto c ON c.Id_Categoria = p.Categoria
GROUP BY c.Id_Categoria, c.Desc_Categoria
ORDER BY total_productos DESC;

-- c) Anio con mas ventas (solo lineas cuyo pedido existe)
SELECT TOP 1 YEAR(p.fecha_pedido) AS anio, SUM(d.cantidad * d.precio_unidad) AS ventas
FROM Staging_Jardineria.dbo.stg_detalle_pedido d
JOIN Staging_Jardineria.dbo.stg_pedido p ON p.ID_pedido = d.ID_pedido
GROUP BY YEAR(p.fecha_pedido)
ORDER BY ventas DESC;
GO
