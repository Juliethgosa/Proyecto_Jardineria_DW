/* =====================================================================
   EA3 - Proceso ETL | Grupo 16 | Base de Datos II
   Script 04: TRANSFORMACION dentro de Staging_Jardineria
   Limpieza, normalizacion y enriquecimiento con SQL.
   Primero se mide la calidad ANTES, luego se transforma y se mide DESPUES.
   ===================================================================== */
USE Staging_Jardineria;
GO
-- ---------------------------------------------------------------------
-- A) Funcion de limpieza de texto
--    * arregla caracteres danados (ej. C con cedilla guardada como dos simbolos raros), usando codigos CHAR()
--    * quita barra invertida delante de comillas (\" -> ")
--    * cambia tabuladores y saltos de linea por espacio
--    * deja un solo espacio entre palabras y quita espacios de los extremos
--    * si queda vacio devuelve NULL
-- ---------------------------------------------------------------------
CREATE OR ALTER FUNCTION dbo.fn_limpiar_texto (@t VARCHAR(MAX))
RETURNS VARCHAR(MAX)
AS
BEGIN
    IF @t IS NULL RETURN NULL;
    DECLARE @r VARCHAR(MAX) = @t;
    -- letras con tilde / enie / cedilla guardadas mal (UTF-8 leido como Windows-1252)
    SET @r = REPLACE(@r COLLATE Latin1_General_BIN, CHAR(195) + CHAR(177), CHAR(241)); -- n con tilde (enie)
    SET @r = REPLACE(@r COLLATE Latin1_General_BIN, CHAR(195) + CHAR(161), CHAR(225)); -- a con tilde
    SET @r = REPLACE(@r COLLATE Latin1_General_BIN, CHAR(195) + CHAR(169), CHAR(233)); -- e con tilde
    SET @r = REPLACE(@r COLLATE Latin1_General_BIN, CHAR(195) + CHAR(173), CHAR(237)); -- i con tilde
    SET @r = REPLACE(@r COLLATE Latin1_General_BIN, CHAR(195) + CHAR(179), CHAR(243)); -- o con tilde
    SET @r = REPLACE(@r COLLATE Latin1_General_BIN, CHAR(195) + CHAR(186), CHAR(250)); -- u con tilde
    SET @r = REPLACE(@r COLLATE Latin1_General_BIN, CHAR(195) + CHAR(167), CHAR(231)); -- c con cedilla
    SET @r = REPLACE(@r COLLATE Latin1_General_BIN, CHAR(195) + CHAR(168), CHAR(232)); -- e con acento grave
    SET @r = REPLACE(@r COLLATE Latin1_General_BIN, CHAR(195) + CHAR(188), CHAR(252)); -- u con dieresis
    SET @r = REPLACE(@r COLLATE Latin1_General_BIN, CHAR(195) + CHAR(147), CHAR(211)); -- O mayuscula con tilde
    SET @r = REPLACE(@r COLLATE Latin1_General_BIN, CHAR(195) + CHAR(145), CHAR(209)); -- Enie mayuscula
    SET @r = REPLACE(@r COLLATE Latin1_General_BIN, CHAR(195) + CHAR(137), CHAR(201)); -- E mayuscula con tilde
    SET @r = REPLACE(@r COLLATE Latin1_General_BIN, CHAR(194) + CHAR(170), CHAR(170)); -- indicador femenino
    SET @r = REPLACE(@r COLLATE Latin1_General_BIN, CHAR(194) + CHAR(186), CHAR(186)); -- indicador masculino
    SET @r = REPLACE(@r COLLATE Latin1_General_BIN, CHAR(194) + CHAR(191), CHAR(191)); -- signo de interrogacion de apertura
    SET @r = REPLACE(@r COLLATE Latin1_General_BIN, CHAR(194) + CHAR(161), CHAR(161)); -- signo de exclamacion de apertura
    -- barra invertida antes de comillas
    SET @r = REPLACE(@r, CHAR(92) + CHAR(34), CHAR(34));
    -- tabulador, salto de linea y retorno de carro -> espacio
    SET @r = REPLACE(REPLACE(REPLACE(@r, CHAR(9), ' '), CHAR(10), ' '), CHAR(13), ' ');
    -- espacios dobles -> un espacio
    WHILE CHARINDEX('  ', @r) > 0
        SET @r = REPLACE(@r, '  ', ' ');
    SET @r = LTRIM(RTRIM(@r));
    RETURN NULLIF(@r, '');
END;
GO
-- ---------------------------------------------------------------------
-- B) Tablas de apoyo: bitacora, calidad de datos y equivalencia de paises
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS dbo.log_transformacion;
DROP TABLE IF EXISTS dbo.calidad_datos;
DROP TABLE IF EXISTS dbo.ref_pais;
GO
CREATE TABLE dbo.log_transformacion (
    id_paso INT IDENTITY(1,1) PRIMARY KEY,
    paso    VARCHAR(80),
    tabla   VARCHAR(40),
    filas   INT,
    fecha   DATETIME DEFAULT GETDATE()
);
CREATE TABLE dbo.calidad_datos (
    prueba  VARCHAR(90),
    momento VARCHAR(10),      -- ANTES / DESPUES
    filas   INT
);
CREATE TABLE dbo.ref_pais (
    pais_original VARCHAR(50),
    pais_estandar VARCHAR(50)
);
-- Los nombres de pais vienen mezclados en ingles y espanol: se unifican en espanol
INSERT INTO dbo.ref_pais (pais_original, pais_estandar) VALUES
 ('Spain',          'Espa' + CHAR(241) + 'a'),
 ('Espa' + CHAR(241) + 'a', 'Espa' + CHAR(241) + 'a'),
 ('USA',            'Estados Unidos'),
 ('EEUU',           'Estados Unidos'),
 ('France',         'Francia'),
 ('Francia',        'Francia'),
 ('United Kingdom', 'Reino Unido'),
 ('Inglaterra',     'Reino Unido'),
 ('Australia',      'Australia'),
 ('Jap' + CHAR(243) + 'n', 'Jap' + CHAR(243) + 'n');
GO
-- ---------------------------------------------------------------------
-- C) Calidad ANTES
-- ---------------------------------------------------------------------
INSERT INTO dbo.calidad_datos (prueba, momento, filas)
SELECT 'Productos con texto sucio (caracteres daniados, comillas \", espacios)', 'ANTES', COUNT(*)
FROM dbo.stg_producto
WHERE ISNULL(DATALENGTH(nombre), -1) <> ISNULL(DATALENGTH(dbo.fn_limpiar_texto(nombre)), -1)
   OR ISNULL(DATALENGTH(proveedor), -1) <> ISNULL(DATALENGTH(dbo.fn_limpiar_texto(proveedor)), -1);

INSERT INTO dbo.calidad_datos (prueba, momento, filas)
SELECT 'Productos con dimensiones vacias (texto vacio)', 'ANTES', COUNT(*)
FROM dbo.stg_producto WHERE dimensiones = '';

INSERT INTO dbo.calidad_datos (prueba, momento, filas)
SELECT 'Empleados con apellido2 vacio (texto vacio)', 'ANTES', COUNT(*)
FROM dbo.stg_empleado WHERE apellido2 = '';

INSERT INTO dbo.calidad_datos (prueba, momento, filas)
SELECT 'Clientes con texto danado (ej. Francois)', 'ANTES', COUNT(*)
FROM dbo.stg_cliente
WHERE ISNULL(DATALENGTH(nombre_cliente), -1) <> ISNULL(DATALENGTH(dbo.fn_limpiar_texto(nombre_cliente)), -1)
   OR ISNULL(DATALENGTH(nombre_contacto), -1) <> ISNULL(DATALENGTH(dbo.fn_limpiar_texto(nombre_contacto)), -1)
   OR ISNULL(DATALENGTH(apellido_contacto), -1) <> ISNULL(DATALENGTH(dbo.fn_limpiar_texto(apellido_contacto)), -1)
   OR ISNULL(DATALENGTH(ciudad), -1) <> ISNULL(DATALENGTH(dbo.fn_limpiar_texto(ciudad)), -1);

INSERT INTO dbo.calidad_datos (prueba, momento, filas)
SELECT 'Clientes repetidos (mismo nombre)', 'ANTES', COUNT(*) - COUNT(DISTINCT nombre_cliente)
FROM dbo.stg_cliente;

INSERT INTO dbo.calidad_datos (prueba, momento, filas)
SELECT 'Paises sin estandarizar (cliente + oficina)', 'ANTES', SUM(x.n)
FROM (
    SELECT COUNT(*) AS n FROM dbo.stg_cliente c JOIN dbo.ref_pais r ON r.pais_original = c.pais WHERE r.pais_original COLLATE Latin1_General_BIN <> r.pais_estandar COLLATE Latin1_General_BIN
    UNION ALL
    SELECT COUNT(*) FROM dbo.stg_oficina o JOIN dbo.ref_pais r ON r.pais_original = o.pais WHERE r.pais_original COLLATE Latin1_General_BIN <> r.pais_estandar COLLATE Latin1_General_BIN
) x;

INSERT INTO dbo.calidad_datos (prueba, momento, filas)
SELECT 'Pedidos sin lineas de detalle (no generan ventas)', 'ANTES', COUNT(*)
FROM dbo.stg_pedido p WHERE NOT EXISTS (SELECT 1 FROM dbo.stg_detalle_pedido d WHERE d.ID_pedido = p.ID_pedido);

INSERT INTO dbo.calidad_datos (prueba, momento, filas)
SELECT 'Pedidos con fecha esperada anterior a la fecha del pedido (origen)', 'ANTES', COUNT(*)
FROM jardineria.dbo.pedido WHERE fecha_esperada < fecha_pedido;
GO
-- ---------------------------------------------------------------------
-- D) TRANSFORMACION
-- ---------------------------------------------------------------------
-- D1. Limpieza de texto (corregir caracteres, quitar espacios, vacio -> NULL)
UPDATE dbo.stg_oficina
SET Descripcion = dbo.fn_limpiar_texto(Descripcion),
    ciudad      = dbo.fn_limpiar_texto(ciudad),
    pais        = dbo.fn_limpiar_texto(pais);
INSERT INTO dbo.log_transformacion (paso, tabla, filas) VALUES ('D1 Limpieza de texto', 'stg_oficina', @@ROWCOUNT);

UPDATE dbo.stg_empleado
SET nombre    = dbo.fn_limpiar_texto(nombre),
    apellido1 = dbo.fn_limpiar_texto(apellido1),
    apellido2 = dbo.fn_limpiar_texto(apellido2),
    puesto    = dbo.fn_limpiar_texto(puesto);
INSERT INTO dbo.log_transformacion (paso, tabla, filas) VALUES ('D1 Limpieza de texto', 'stg_empleado', @@ROWCOUNT);

UPDATE dbo.stg_categoria_producto
SET Desc_Categoria = dbo.fn_limpiar_texto(Desc_Categoria);
INSERT INTO dbo.log_transformacion (paso, tabla, filas) VALUES ('D1 Limpieza de texto', 'stg_categoria_producto', @@ROWCOUNT);

UPDATE dbo.stg_producto
SET CodigoProducto = dbo.fn_limpiar_texto(CodigoProducto),
    nombre         = dbo.fn_limpiar_texto(nombre),
    dimensiones    = dbo.fn_limpiar_texto(dimensiones),
    proveedor      = dbo.fn_limpiar_texto(proveedor);
INSERT INTO dbo.log_transformacion (paso, tabla, filas) VALUES ('D1 Limpieza de texto', 'stg_producto', @@ROWCOUNT);

UPDATE dbo.stg_cliente
SET nombre_cliente    = dbo.fn_limpiar_texto(nombre_cliente),
    nombre_contacto   = dbo.fn_limpiar_texto(nombre_contacto),
    apellido_contacto = dbo.fn_limpiar_texto(apellido_contacto),
    ciudad            = dbo.fn_limpiar_texto(ciudad),
    region            = dbo.fn_limpiar_texto(region),
    pais              = dbo.fn_limpiar_texto(pais),
    codigo_postal     = dbo.fn_limpiar_texto(codigo_postal);
INSERT INTO dbo.log_transformacion (paso, tabla, filas) VALUES ('D1 Limpieza de texto', 'stg_cliente', @@ROWCOUNT);

UPDATE dbo.stg_pedido
SET estado = dbo.fn_limpiar_texto(estado);
INSERT INTO dbo.log_transformacion (paso, tabla, filas) VALUES ('D1 Limpieza de texto', 'stg_pedido', @@ROWCOUNT);
GO
-- D2. Normalizacion de paises (cliente y oficina)
UPDATE c SET c.pais = r.pais_estandar
FROM dbo.stg_cliente c
JOIN dbo.ref_pais r ON r.pais_original = c.pais;
INSERT INTO dbo.log_transformacion (paso, tabla, filas) VALUES ('D2 Paises en espanol', 'stg_cliente', @@ROWCOUNT);

UPDATE o SET o.pais = r.pais_estandar
FROM dbo.stg_oficina o
JOIN dbo.ref_pais r ON r.pais_original = o.pais;
INSERT INTO dbo.log_transformacion (paso, tabla, filas) VALUES ('D2 Paises en espanol', 'stg_oficina', @@ROWCOUNT);
GO
-- D3. Clientes repetidos: los pedidos pasan al cliente que se conserva y se borra el duplicado
UPDATE p SET p.ID_cliente = k.ID_conservar
FROM dbo.stg_pedido p
JOIN (SELECT ID_cliente,
             MIN(ID_cliente) OVER (PARTITION BY nombre_cliente, ciudad, codigo_postal) AS ID_conservar
      FROM dbo.stg_cliente) k ON k.ID_cliente = p.ID_cliente
WHERE k.ID_cliente <> k.ID_conservar;
INSERT INTO dbo.log_transformacion (paso, tabla, filas) VALUES ('D3 Pedidos reasignados al cliente conservado', 'stg_pedido', @@ROWCOUNT);

;WITH rep AS (
    SELECT ROW_NUMBER() OVER (PARTITION BY nombre_cliente, ciudad, codigo_postal ORDER BY ID_cliente) AS rn
    FROM dbo.stg_cliente
)
DELETE FROM rep WHERE rn > 1;
INSERT INTO dbo.log_transformacion (paso, tabla, filas) VALUES ('D3 Clientes duplicados eliminados', 'stg_cliente', @@ROWCOUNT);
GO
-- ---------------------------------------------------------------------
-- E) Calidad DESPUES
-- ---------------------------------------------------------------------
INSERT INTO dbo.calidad_datos (prueba, momento, filas)
SELECT 'Productos con texto sucio (caracteres daniados, comillas \", espacios)', 'DESPUES', COUNT(*)
FROM dbo.stg_producto
WHERE ISNULL(DATALENGTH(nombre), -1) <> ISNULL(DATALENGTH(dbo.fn_limpiar_texto(nombre)), -1)
   OR ISNULL(DATALENGTH(proveedor), -1) <> ISNULL(DATALENGTH(dbo.fn_limpiar_texto(proveedor)), -1);

INSERT INTO dbo.calidad_datos (prueba, momento, filas)
SELECT 'Productos con dimensiones vacias (texto vacio)', 'DESPUES', COUNT(*)
FROM dbo.stg_producto WHERE dimensiones = '';

INSERT INTO dbo.calidad_datos (prueba, momento, filas)
SELECT 'Empleados con apellido2 vacio (texto vacio)', 'DESPUES', COUNT(*)
FROM dbo.stg_empleado WHERE apellido2 = '';

INSERT INTO dbo.calidad_datos (prueba, momento, filas)
SELECT 'Clientes con texto danado (ej. Francois)', 'DESPUES', COUNT(*)
FROM dbo.stg_cliente
WHERE ISNULL(DATALENGTH(nombre_cliente), -1) <> ISNULL(DATALENGTH(dbo.fn_limpiar_texto(nombre_cliente)), -1)
   OR ISNULL(DATALENGTH(nombre_contacto), -1) <> ISNULL(DATALENGTH(dbo.fn_limpiar_texto(nombre_contacto)), -1)
   OR ISNULL(DATALENGTH(apellido_contacto), -1) <> ISNULL(DATALENGTH(dbo.fn_limpiar_texto(apellido_contacto)), -1)
   OR ISNULL(DATALENGTH(ciudad), -1) <> ISNULL(DATALENGTH(dbo.fn_limpiar_texto(ciudad)), -1);

INSERT INTO dbo.calidad_datos (prueba, momento, filas)
SELECT 'Clientes repetidos (mismo nombre)', 'DESPUES', COUNT(*) - COUNT(DISTINCT nombre_cliente)
FROM dbo.stg_cliente;

INSERT INTO dbo.calidad_datos (prueba, momento, filas)
SELECT 'Paises sin estandarizar (cliente + oficina)', 'DESPUES', SUM(x.n)
FROM (
    SELECT COUNT(*) AS n FROM dbo.stg_cliente c JOIN dbo.ref_pais r ON r.pais_original = c.pais WHERE r.pais_original COLLATE Latin1_General_BIN <> r.pais_estandar COLLATE Latin1_General_BIN
    UNION ALL
    SELECT COUNT(*) FROM dbo.stg_oficina o JOIN dbo.ref_pais r ON r.pais_original = o.pais WHERE r.pais_original COLLATE Latin1_General_BIN <> r.pais_estandar COLLATE Latin1_General_BIN
) x;

INSERT INTO dbo.calidad_datos (prueba, momento, filas)
SELECT 'Pedidos sin lineas de detalle (no generan ventas)', 'DESPUES', COUNT(*)
FROM dbo.stg_pedido p WHERE NOT EXISTS (SELECT 1 FROM dbo.stg_detalle_pedido d WHERE d.ID_pedido = p.ID_pedido);

INSERT INTO dbo.calidad_datos (prueba, momento, filas)
SELECT 'Pedidos con fecha esperada anterior a la fecha del pedido (origen)', 'DESPUES', COUNT(*)
FROM jardineria.dbo.pedido WHERE fecha_esperada < fecha_pedido;
GO
-- ---------------------------------------------------------------------
-- F) Resultados para revisar
-- ---------------------------------------------------------------------
-- F1. Calidad antes y despues
-- (la comparacion usa DATALENGTH porque SQL Server ignora los espacios finales al comparar con <>)
SELECT a.prueba, a.filas AS antes, d.filas AS despues,
       CASE WHEN d.filas < a.filas THEN 'Corregido'
            WHEN d.filas = a.filas AND a.filas = 0 THEN 'Sin problema'
            ELSE 'Se deja como esta (se explica en el informe)' END AS resultado
FROM dbo.calidad_datos a
JOIN dbo.calidad_datos d ON d.prueba = a.prueba AND d.momento = 'DESPUES'
WHERE a.momento = 'ANTES'
ORDER BY a.prueba;

-- F2. Bitacora de pasos
SELECT id_paso, paso, tabla, filas FROM dbo.log_transformacion ORDER BY id_paso;

-- F3. Ejemplos de valores ya corregidos
SELECT ID_cliente, nombre_cliente, nombre_contacto, ciudad, pais FROM dbo.stg_cliente WHERE ID_cliente IN (5, 11, 31);
SELECT ID_producto, CodigoProducto, nombre, dimensiones FROM dbo.stg_producto WHERE ID_producto IN (135, 168, 232) OR CodigoProducto = 'FR-17';

-- F4. Control: las ventas no cambiaron con la limpieza
SELECT COUNT(*) AS lineas, SUM(cantidad) AS unidades,
       CAST(SUM(cantidad * precio_unidad) AS DECIMAL(18,2)) AS ventas_totales
FROM dbo.stg_detalle_pedido;
GO
