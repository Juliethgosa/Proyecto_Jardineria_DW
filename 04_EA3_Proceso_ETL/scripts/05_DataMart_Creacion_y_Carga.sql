/* =====================================================================
   EA3 - Proceso ETL | Grupo 16 | Base de Datos II
   Script 05: CARGA  Staging_Jardineria -> DM_Jardineria (modelo estrella)
   Modelo (EA1): Fact_Ventas + Dim_Tiempo, Dim_Producto, Dim_Cliente,
                 Dim_Empleado, Dim_Estado_Pedido
   Orden de carga: primero las dimensiones, al final la tabla de hechos.
   ===================================================================== */
USE master;
GO
IF DB_ID('DM_Jardineria') IS NOT NULL
BEGIN
    ALTER DATABASE DM_Jardineria SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE DM_Jardineria;
END
GO
CREATE DATABASE DM_Jardineria;
GO
USE DM_Jardineria;
GO
-- ---------------------------------------------------------------------
-- 1) Creacion de las tablas del modelo estrella
-- ---------------------------------------------------------------------
CREATE TABLE dbo.Dim_Tiempo (
    SK_Tiempo   INT         NOT NULL PRIMARY KEY,      -- formato aaaammdd
    fecha       DATE        NOT NULL,
    anio        SMALLINT    NOT NULL,
    semestre    TINYINT     NOT NULL,
    trimestre   TINYINT     NOT NULL,
    mes         TINYINT     NOT NULL,
    nombre_mes  VARCHAR(10) NOT NULL,
    dia         TINYINT     NOT NULL,
    dia_semana  TINYINT     NOT NULL,                  -- 1 = lunes ... 7 = domingo
    nombre_dia  VARCHAR(10) NOT NULL
);
CREATE TABLE dbo.Dim_Producto (
    SK_Producto      INT IDENTITY(1,1) PRIMARY KEY,
    ID_producto      INT           NOT NULL UNIQUE,
    CodigoProducto   VARCHAR(15)   NOT NULL,
    nombre           VARCHAR(70)   NOT NULL,
    dimensiones      VARCHAR(25)   NULL,
    proveedor        VARCHAR(50)   NULL,
    precio_venta     DECIMAL(15,2) NOT NULL,
    precio_proveedor DECIMAL(15,2) NULL,
    Id_Categoria     INT           NOT NULL,
    Desc_Categoria   VARCHAR(50)   NOT NULL
);
CREATE TABLE dbo.Dim_Cliente (
    SK_Cliente        INT IDENTITY(1,1) PRIMARY KEY,
    ID_cliente        INT           NOT NULL UNIQUE,
    nombre_cliente    VARCHAR(50)   NOT NULL,
    nombre_contacto   VARCHAR(30)   NULL,
    apellido_contacto VARCHAR(30)   NULL,
    ciudad            VARCHAR(50)   NOT NULL,
    region            VARCHAR(50)   NULL,
    pais              VARCHAR(50)   NULL,
    codigo_postal     VARCHAR(10)   NULL,
    limite_credito    DECIMAL(15,2) NULL
);
CREATE TABLE dbo.Dim_Empleado (
    SK_Empleado     INT IDENTITY(1,1) PRIMARY KEY,
    ID_empleado     INT          NOT NULL UNIQUE,
    nombre_completo VARCHAR(160) NOT NULL,
    puesto          VARCHAR(50)  NULL,
    oficina_ciudad  VARCHAR(30)  NOT NULL,
    oficina_pais    VARCHAR(50)  NOT NULL
);
CREATE TABLE dbo.Dim_Estado_Pedido (
    SK_Estado INT IDENTITY(1,1) PRIMARY KEY,
    estado    VARCHAR(15) NOT NULL UNIQUE
);
CREATE TABLE dbo.Fact_Ventas (
    ID_detalle_pedido INT           NOT NULL PRIMARY KEY,
    ID_pedido         INT           NOT NULL,
    numero_linea      SMALLINT      NOT NULL,
    SK_Tiempo         INT           NOT NULL,
    SK_Producto       INT           NOT NULL,
    SK_Cliente        INT           NOT NULL,
    SK_Empleado       INT           NOT NULL,
    SK_Estado         INT           NOT NULL,
    cantidad          INT           NOT NULL,
    precio_unidad     DECIMAL(15,2) NOT NULL,
    total_linea       DECIMAL(17,2) NOT NULL,
    CONSTRAINT FK_Fact_Tiempo   FOREIGN KEY (SK_Tiempo)   REFERENCES dbo.Dim_Tiempo (SK_Tiempo),
    CONSTRAINT FK_Fact_Producto FOREIGN KEY (SK_Producto) REFERENCES dbo.Dim_Producto (SK_Producto),
    CONSTRAINT FK_Fact_Cliente  FOREIGN KEY (SK_Cliente)  REFERENCES dbo.Dim_Cliente (SK_Cliente),
    CONSTRAINT FK_Fact_Empleado FOREIGN KEY (SK_Empleado) REFERENCES dbo.Dim_Empleado (SK_Empleado),
    CONSTRAINT FK_Fact_Estado   FOREIGN KEY (SK_Estado)   REFERENCES dbo.Dim_Estado_Pedido (SK_Estado)
);
GO
-- ---------------------------------------------------------------------
-- 2) Carga de dimensiones
-- ---------------------------------------------------------------------
-- 2.1 Dim_Tiempo: calendario completo desde el 1 de enero del primer anio
--     de pedidos hasta el 31 de diciembre del ultimo anio.
DECLARE @ini DATE = (SELECT DATEFROMPARTS(YEAR(MIN(fecha_pedido)), 1, 1)  FROM Staging_Jardineria.dbo.stg_pedido);
DECLARE @fin DATE = (SELECT DATEFROMPARTS(YEAR(MAX(fecha_pedido)), 12, 31) FROM Staging_Jardineria.dbo.stg_pedido);

;WITH calendario AS (
    SELECT @ini AS fecha
    UNION ALL
    SELECT DATEADD(DAY, 1, fecha) FROM calendario WHERE fecha < @fin
)
INSERT INTO dbo.Dim_Tiempo (SK_Tiempo, fecha, anio, semestre, trimestre, mes, nombre_mes, dia, dia_semana, nombre_dia)
SELECT CONVERT(INT, CONVERT(CHAR(8), fecha, 112)),
       fecha,
       YEAR(fecha),
       CASE WHEN MONTH(fecha) <= 6 THEN 1 ELSE 2 END,
       DATEPART(QUARTER, fecha),
       MONTH(fecha),
       CHOOSE(MONTH(fecha), 'Enero','Febrero','Marzo','Abril','Mayo','Junio','Julio','Agosto','Septiembre','Octubre','Noviembre','Diciembre'),
       DAY(fecha),
       DATEDIFF(DAY, CAST('19000101' AS DATE), fecha) % 7 + 1,      -- 01/01/1900 fue lunes
       CHOOSE(DATEDIFF(DAY, CAST('19000101' AS DATE), fecha) % 7 + 1, 'Lunes','Martes','Miercoles','Jueves','Viernes','Sabado','Domingo')
FROM calendario
OPTION (MAXRECURSION 0);
GO
-- 2.2 Dim_Producto: producto + descripcion de su categoria (enriquecimiento)
INSERT INTO dbo.Dim_Producto (ID_producto, CodigoProducto, nombre, dimensiones, proveedor, precio_venta, precio_proveedor, Id_Categoria, Desc_Categoria)
SELECT p.ID_producto, p.CodigoProducto, p.nombre, p.dimensiones, p.proveedor,
       p.precio_venta, p.precio_proveedor, c.Id_Categoria, c.Desc_Categoria
FROM Staging_Jardineria.dbo.stg_producto p
JOIN Staging_Jardineria.dbo.stg_categoria_producto c ON c.Id_Categoria = p.Categoria
ORDER BY p.ID_producto;

-- 2.3 Dim_Cliente
INSERT INTO dbo.Dim_Cliente (ID_cliente, nombre_cliente, nombre_contacto, apellido_contacto, ciudad, region, pais, codigo_postal, limite_credito)
SELECT ID_cliente, nombre_cliente, nombre_contacto, apellido_contacto, ciudad, region, pais, codigo_postal, limite_credito
FROM Staging_Jardineria.dbo.stg_cliente
ORDER BY ID_cliente;

-- 2.4 Dim_Empleado: nombre completo + ciudad y pais de su oficina (enriquecimiento)
INSERT INTO dbo.Dim_Empleado (ID_empleado, nombre_completo, puesto, oficina_ciudad, oficina_pais)
SELECT e.ID_empleado,
       LTRIM(RTRIM(e.nombre + ' ' + e.apellido1 + ISNULL(' ' + e.apellido2, ''))),
       e.puesto, o.ciudad, o.pais
FROM Staging_Jardineria.dbo.stg_empleado e
JOIN Staging_Jardineria.dbo.stg_oficina o ON o.ID_oficina = e.ID_oficina
ORDER BY e.ID_empleado;

-- 2.5 Dim_Estado_Pedido
INSERT INTO dbo.Dim_Estado_Pedido (estado)
SELECT DISTINCT estado FROM Staging_Jardineria.dbo.stg_pedido ORDER BY estado;
GO
-- ---------------------------------------------------------------------
-- 3) Carga de la tabla de hechos (una fila por linea de pedido)
--    Se buscan las claves sustitutas (SK_) de cada dimension.
--    El empleado de la venta es el representante de ventas del cliente.
-- ---------------------------------------------------------------------
INSERT INTO dbo.Fact_Ventas (ID_detalle_pedido, ID_pedido, numero_linea, SK_Tiempo, SK_Producto, SK_Cliente, SK_Empleado, SK_Estado, cantidad, precio_unidad, total_linea)
SELECT d.ID_detalle_pedido,
       d.ID_pedido,
       d.numero_linea,
       t.SK_Tiempo,
       pr.SK_Producto,
       cl.SK_Cliente,
       em.SK_Empleado,
       es.SK_Estado,
       d.cantidad,
       d.precio_unidad,
       d.cantidad * d.precio_unidad
FROM Staging_Jardineria.dbo.stg_detalle_pedido d
JOIN Staging_Jardineria.dbo.stg_pedido  p  ON p.ID_pedido = d.ID_pedido
JOIN Staging_Jardineria.dbo.stg_cliente sc ON sc.ID_cliente = p.ID_cliente
JOIN dbo.Dim_Tiempo         t  ON t.fecha = p.fecha_pedido
JOIN dbo.Dim_Producto       pr ON pr.ID_producto = d.ID_producto
JOIN dbo.Dim_Cliente        cl ON cl.ID_cliente = p.ID_cliente
JOIN dbo.Dim_Empleado       em ON em.ID_empleado = sc.ID_empleado_rep_ventas
JOIN dbo.Dim_Estado_Pedido  es ON es.estado = p.estado
ORDER BY d.ID_detalle_pedido;
GO
-- ---------------------------------------------------------------------
-- 4) Verificacion de la carga
-- ---------------------------------------------------------------------
SELECT prueba, esperado, obtenido,
       CASE WHEN esperado = obtenido THEN 'OK' ELSE 'REVISAR' END AS resultado
FROM (
    SELECT 1 AS n, 'Dim_Producto = productos en staging' AS prueba,
           (SELECT COUNT(*) FROM Staging_Jardineria.dbo.stg_producto) AS esperado,
           (SELECT COUNT(*) FROM dbo.Dim_Producto) AS obtenido
    UNION ALL SELECT 2, 'Dim_Cliente = clientes en staging (sin duplicados)',
           (SELECT COUNT(*) FROM Staging_Jardineria.dbo.stg_cliente), (SELECT COUNT(*) FROM dbo.Dim_Cliente)
    UNION ALL SELECT 3, 'Dim_Empleado = empleados en staging',
           (SELECT COUNT(*) FROM Staging_Jardineria.dbo.stg_empleado), (SELECT COUNT(*) FROM dbo.Dim_Empleado)
    UNION ALL SELECT 4, 'Dim_Estado_Pedido = estados distintos',
           (SELECT COUNT(DISTINCT estado) FROM Staging_Jardineria.dbo.stg_pedido), (SELECT COUNT(*) FROM dbo.Dim_Estado_Pedido)
    UNION ALL SELECT 5, 'Dim_Tiempo = dias del calendario',
           (SELECT DATEDIFF(DAY, MIN(fecha), MAX(fecha)) + 1 FROM dbo.Dim_Tiempo), (SELECT COUNT(*) FROM dbo.Dim_Tiempo)
    UNION ALL SELECT 6, 'Fact_Ventas = lineas de detalle en staging',
           (SELECT COUNT(*) FROM Staging_Jardineria.dbo.stg_detalle_pedido), (SELECT COUNT(*) FROM dbo.Fact_Ventas)
    UNION ALL SELECT 7, 'Suma de cantidades (unidades)',
           (SELECT SUM(cantidad) FROM Staging_Jardineria.dbo.stg_detalle_pedido), (SELECT SUM(cantidad) FROM dbo.Fact_Ventas)
    UNION ALL SELECT 8, 'Suma de ventas (total_linea)',
           (SELECT CAST(SUM(cantidad * precio_unidad) AS DECIMAL(18,2)) FROM Staging_Jardineria.dbo.stg_detalle_pedido),
           (SELECT CAST(SUM(total_linea) AS DECIMAL(18,2)) FROM dbo.Fact_Ventas)
    UNION ALL SELECT 9, 'Suma de ventas del DM = suma en la base origen',
           (SELECT CAST(SUM(cantidad * precio_unidad) AS DECIMAL(18,2)) FROM jardineria.dbo.detalle_pedido),
           (SELECT CAST(SUM(total_linea) AS DECIMAL(18,2)) FROM dbo.Fact_Ventas)
) x
ORDER BY n;

-- Hechos que no encontraron una dimension (deben ser 0)
SELECT 'Hechos sin producto' AS prueba, COUNT(*) AS filas_problema FROM dbo.Fact_Ventas f WHERE NOT EXISTS (SELECT 1 FROM dbo.Dim_Producto d WHERE d.SK_Producto = f.SK_Producto)
UNION ALL SELECT 'Hechos sin cliente',  COUNT(*) FROM dbo.Fact_Ventas f WHERE NOT EXISTS (SELECT 1 FROM dbo.Dim_Cliente d  WHERE d.SK_Cliente = f.SK_Cliente)
UNION ALL SELECT 'Hechos sin empleado', COUNT(*) FROM dbo.Fact_Ventas f WHERE NOT EXISTS (SELECT 1 FROM dbo.Dim_Empleado d WHERE d.SK_Empleado = f.SK_Empleado)
UNION ALL SELECT 'Hechos sin fecha',    COUNT(*) FROM dbo.Fact_Ventas f WHERE NOT EXISTS (SELECT 1 FROM dbo.Dim_Tiempo d   WHERE d.SK_Tiempo = f.SK_Tiempo)
UNION ALL SELECT 'Hechos sin estado',   COUNT(*) FROM dbo.Fact_Ventas f WHERE NOT EXISTS (SELECT 1 FROM dbo.Dim_Estado_Pedido d WHERE d.SK_Estado = f.SK_Estado);

-- Vista rapida de los datos cargados
SELECT TOP 5 * FROM dbo.Dim_Tiempo ORDER BY SK_Tiempo;
SELECT TOP 5 * FROM dbo.Fact_Ventas ORDER BY ID_detalle_pedido;
GO
