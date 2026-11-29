/* =====================================================================
   EA4 - Proyecto integrador | Grupo 16 | Base de Datos II
   Pruebas de verificacion de calidad de datos
   Bases revisadas: jardineria (origen), Staging_Jardineria y DM_Jardineria
   Dimensiones de calidad: completitud, unicidad, integridad referencial,
   validez, exactitud/consistencia (conciliacion con el origen) y calidad de texto.
   Tipos de prueba:
     ERR  = error: el valor esperado es 0 (debe dar PASS; si da FAIL hay un problema)
     INFO = defecto conocido de la fuente: se documenta, no se corrige
            (debe dar el valor esperado; sale como "ADVERTENCIA (esperada)")
   Requisito: haber ejecutado antes los scripts 01 a 05 de la EA3.
   ===================================================================== */
USE master;
GO
SET NOCOUNT ON;
IF OBJECT_ID('tempdb..#resultado') IS NOT NULL DROP TABLE #resultado;
CREATE TABLE #resultado (
    orden     INT IDENTITY(1,1),
    id_prueba VARCHAR(5),
    dimension VARCHAR(45),
    prueba    VARCHAR(220),
    tipo      VARCHAR(4),
    esperado  DECIMAL(18,2),
    obtenido  DECIMAL(18,2)
);

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'C01', 'Completitud', 'Hechos con alguna clave sustituta vacia o en cero', 'ERR', 0,
       (SELECT COUNT(*) FROM DM_Jardineria.dbo.Fact_Ventas WHERE SK_Tiempo IS NULL OR SK_Producto IS NULL OR SK_Cliente IS NULL OR SK_Empleado IS NULL OR SK_Estado IS NULL OR SK_Tiempo=0 OR SK_Producto=0 OR SK_Cliente=0 OR SK_Empleado=0 OR SK_Estado=0);

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'C02', 'Completitud', 'Hechos con cantidad, precio o total vacios', 'ERR', 0,
       (SELECT COUNT(*) FROM DM_Jardineria.dbo.Fact_Ventas WHERE cantidad IS NULL OR precio_unidad IS NULL OR total_linea IS NULL);

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'C03', 'Completitud', 'Productos sin codigo o sin nombre', 'ERR', 0,
       (SELECT COUNT(*) FROM DM_Jardineria.dbo.Dim_Producto WHERE CodigoProducto IS NULL OR nombre IS NULL OR DATALENGTH(CodigoProducto)=0 OR DATALENGTH(nombre)=0);

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'C04', 'Completitud', 'Clientes sin nombre o sin ciudad', 'ERR', 0,
       (SELECT COUNT(*) FROM DM_Jardineria.dbo.Dim_Cliente WHERE nombre_cliente IS NULL OR ciudad IS NULL OR DATALENGTH(nombre_cliente)=0 OR DATALENGTH(ciudad)=0);

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'C05', 'Completitud', 'Empleados sin nombre completo o sin oficina', 'ERR', 0,
       (SELECT COUNT(*) FROM DM_Jardineria.dbo.Dim_Empleado WHERE nombre_completo IS NULL OR oficina_ciudad IS NULL OR oficina_pais IS NULL OR DATALENGTH(nombre_completo)=0);

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'C06', 'Completitud', 'Textos vacios guardados como '''' en productos, clientes y empleados (deben ser NULL)', 'ERR', 0,
       (SELECT (SELECT COUNT(*) FROM DM_Jardineria.dbo.Dim_Producto WHERE dimensiones='' OR proveedor='') + (SELECT COUNT(*) FROM DM_Jardineria.dbo.Dim_Cliente WHERE nombre_contacto='' OR apellido_contacto='' OR region='' OR pais='' OR codigo_postal=''));

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'U01', 'Unicidad', 'ID_detalle_pedido repetido en la tabla de hechos', 'ERR', 0,
       (SELECT COUNT(*) FROM (SELECT ID_detalle_pedido FROM DM_Jardineria.dbo.Fact_Ventas GROUP BY ID_detalle_pedido HAVING COUNT(*)>1) x);

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'U02', 'Unicidad', 'ID_producto repetido en Dim_Producto', 'ERR', 0,
       (SELECT COUNT(*) FROM (SELECT ID_producto FROM DM_Jardineria.dbo.Dim_Producto GROUP BY ID_producto HAVING COUNT(*)>1) x);

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'U03', 'Unicidad', 'CodigoProducto repetido en Dim_Producto', 'ERR', 0,
       (SELECT COUNT(*) FROM (SELECT CodigoProducto FROM DM_Jardineria.dbo.Dim_Producto GROUP BY CodigoProducto HAVING COUNT(*)>1) x);

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'U04', 'Unicidad', 'ID_cliente repetido en Dim_Cliente', 'ERR', 0,
       (SELECT COUNT(*) FROM (SELECT ID_cliente FROM DM_Jardineria.dbo.Dim_Cliente GROUP BY ID_cliente HAVING COUNT(*)>1) x);

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'U05', 'Unicidad', 'Clientes repetidos por nombre en Dim_Cliente', 'ERR', 0,
       (SELECT COUNT(*) FROM (SELECT nombre_cliente FROM DM_Jardineria.dbo.Dim_Cliente GROUP BY nombre_cliente HAVING COUNT(*)>1) x);

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'U06', 'Unicidad', 'ID_empleado repetido en Dim_Empleado', 'ERR', 0,
       (SELECT COUNT(*) FROM (SELECT ID_empleado FROM DM_Jardineria.dbo.Dim_Empleado GROUP BY ID_empleado HAVING COUNT(*)>1) x);

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'U07', 'Unicidad', 'Estados repetidos en Dim_Estado_Pedido', 'ERR', 0,
       (SELECT COUNT(*) FROM (SELECT estado FROM DM_Jardineria.dbo.Dim_Estado_Pedido GROUP BY estado HAVING COUNT(*)>1) x);

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'U08', 'Unicidad', 'Fechas repetidas en Dim_Tiempo', 'ERR', 0,
       (SELECT COUNT(*) FROM (SELECT fecha FROM DM_Jardineria.dbo.Dim_Tiempo GROUP BY fecha HAVING COUNT(*)>1) x);

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'R01', 'Integridad referencial', 'Hechos cuyo SK_Tiempo no existe en Dim_Tiempo', 'ERR', 0,
       (SELECT COUNT(*) FROM DM_Jardineria.dbo.Fact_Ventas f WHERE NOT EXISTS (SELECT 1 FROM DM_Jardineria.dbo.Dim_Tiempo d WHERE d.SK_Tiempo=f.SK_Tiempo));

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'R02', 'Integridad referencial', 'Hechos cuyo SK_Producto no existe en Dim_Producto', 'ERR', 0,
       (SELECT COUNT(*) FROM DM_Jardineria.dbo.Fact_Ventas f WHERE NOT EXISTS (SELECT 1 FROM DM_Jardineria.dbo.Dim_Producto d WHERE d.SK_Producto=f.SK_Producto));

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'R03', 'Integridad referencial', 'Hechos cuyo SK_Cliente no existe en Dim_Cliente', 'ERR', 0,
       (SELECT COUNT(*) FROM DM_Jardineria.dbo.Fact_Ventas f WHERE NOT EXISTS (SELECT 1 FROM DM_Jardineria.dbo.Dim_Cliente d WHERE d.SK_Cliente=f.SK_Cliente));

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'R04', 'Integridad referencial', 'Hechos cuyo SK_Empleado no existe en Dim_Empleado', 'ERR', 0,
       (SELECT COUNT(*) FROM DM_Jardineria.dbo.Fact_Ventas f WHERE NOT EXISTS (SELECT 1 FROM DM_Jardineria.dbo.Dim_Empleado d WHERE d.SK_Empleado=f.SK_Empleado));

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'R05', 'Integridad referencial', 'Hechos cuyo SK_Estado no existe en Dim_Estado_Pedido', 'ERR', 0,
       (SELECT COUNT(*) FROM DM_Jardineria.dbo.Fact_Ventas f WHERE NOT EXISTS (SELECT 1 FROM DM_Jardineria.dbo.Dim_Estado_Pedido d WHERE d.SK_Estado=f.SK_Estado));

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'R06', 'Integridad referencial', 'Lineas de detalle (Staging) sin pedido', 'ERR', 0,
       (SELECT COUNT(*) FROM Staging_Jardineria.dbo.stg_detalle_pedido d WHERE NOT EXISTS (SELECT 1 FROM Staging_Jardineria.dbo.stg_pedido p WHERE p.ID_pedido=d.ID_pedido));

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'R07', 'Integridad referencial', 'Lineas de detalle (Staging) sin producto', 'ERR', 0,
       (SELECT COUNT(*) FROM Staging_Jardineria.dbo.stg_detalle_pedido d WHERE NOT EXISTS (SELECT 1 FROM Staging_Jardineria.dbo.stg_producto p WHERE p.ID_producto=d.ID_producto));

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'R08', 'Integridad referencial', 'Pedidos (Staging) sin cliente', 'ERR', 0,
       (SELECT COUNT(*) FROM Staging_Jardineria.dbo.stg_pedido p WHERE NOT EXISTS (SELECT 1 FROM Staging_Jardineria.dbo.stg_cliente c WHERE c.ID_cliente=p.ID_cliente));

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'R09', 'Integridad referencial', 'Clientes (Staging) sin empleado representante', 'ERR', 0,
       (SELECT COUNT(*) FROM Staging_Jardineria.dbo.stg_cliente c WHERE NOT EXISTS (SELECT 1 FROM Staging_Jardineria.dbo.stg_empleado e WHERE e.ID_empleado=c.ID_empleado_rep_ventas));

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'V01', 'Validez', 'Hechos con cantidad menor o igual a 0', 'ERR', 0,
       (SELECT COUNT(*) FROM DM_Jardineria.dbo.Fact_Ventas WHERE cantidad<=0);

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'V02', 'Validez', 'Hechos con precio_unidad menor o igual a 0', 'ERR', 0,
       (SELECT COUNT(*) FROM DM_Jardineria.dbo.Fact_Ventas WHERE precio_unidad<=0);

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'V03', 'Validez', 'Productos con precio_venta menor que precio_proveedor (venta con perdida)', 'ERR', 0,
       (SELECT COUNT(*) FROM DM_Jardineria.dbo.Dim_Producto WHERE precio_venta<precio_proveedor);

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'V04', 'Validez', 'Productos con precio_venta menor o igual a 0', 'ERR', 0,
       (SELECT COUNT(*) FROM DM_Jardineria.dbo.Dim_Producto WHERE precio_venta<=0);

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'V05', 'Validez', 'Clientes con limite de credito negativo', 'ERR', 0,
       (SELECT COUNT(*) FROM DM_Jardineria.dbo.Dim_Cliente WHERE limite_credito<0);

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'V06', 'Validez', 'Estados de pedido fuera de la lista (Entregado, Pendiente, Rechazado)', 'ERR', 0,
       (SELECT COUNT(*) FROM DM_Jardineria.dbo.Dim_Estado_Pedido WHERE estado NOT IN ('Entregado','Pendiente','Rechazado'));

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'V07', 'Validez', 'Paises fuera de la lista estandar (clientes y oficinas)', 'ERR', 0,
       (SELECT (SELECT COUNT(*) FROM DM_Jardineria.dbo.Dim_Cliente WHERE pais NOT IN ('Estados Unidos','Francia','Reino Unido','Australia') AND pais NOT LIKE 'Espa_a' AND pais NOT LIKE 'Jap_n') + (SELECT COUNT(*) FROM DM_Jardineria.dbo.Dim_Empleado WHERE oficina_pais NOT IN ('Estados Unidos','Francia','Reino Unido','Australia') AND oficina_pais NOT LIKE 'Espa_a' AND oficina_pais NOT LIKE 'Jap_n'));

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'V08', 'Validez', 'Meses, trimestres o semestres fuera de rango en Dim_Tiempo', 'ERR', 0,
       (SELECT COUNT(*) FROM DM_Jardineria.dbo.Dim_Tiempo WHERE mes NOT BETWEEN 1 AND 12 OR trimestre NOT BETWEEN 1 AND 4 OR semestre NOT BETWEEN 1 AND 2 OR dia NOT BETWEEN 1 AND 31 OR dia_semana NOT BETWEEN 1 AND 7);

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'V09', 'Validez', 'SK_Tiempo que no coincide con la fecha (aaaammdd)', 'ERR', 0,
       (SELECT COUNT(*) FROM DM_Jardineria.dbo.Dim_Tiempo WHERE SK_Tiempo <> YEAR(fecha)*10000 + MONTH(fecha)*100 + DAY(fecha));

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'V10', 'Validez', 'Calendario con dias faltantes (dias esperados menos dias cargados)', 'ERR', 0,
       (SELECT (DATEDIFF(DAY,(SELECT MIN(fecha) FROM DM_Jardineria.dbo.Dim_Tiempo),(SELECT MAX(fecha) FROM DM_Jardineria.dbo.Dim_Tiempo))+1) - (SELECT COUNT(*) FROM DM_Jardineria.dbo.Dim_Tiempo));

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'K01', 'Exactitud', 'Hechos donde total_linea es diferente de cantidad x precio_unidad', 'ERR', 0,
       (SELECT COUNT(*) FROM DM_Jardineria.dbo.Fact_Ventas WHERE total_linea <> cantidad*precio_unidad);

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'K02', 'Consistencia', 'Diferencia de filas: Fact_Ventas menos detalle_pedido del origen', 'ERR', 0,
       (SELECT (SELECT COUNT(*) FROM DM_Jardineria.dbo.Fact_Ventas) - (SELECT COUNT(*) FROM jardineria.dbo.detalle_pedido));

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'K03', 'Consistencia', 'Diferencia de unidades: Fact_Ventas menos origen', 'ERR', 0,
       (SELECT (SELECT SUM(cantidad) FROM DM_Jardineria.dbo.Fact_Ventas) - (SELECT SUM(cantidad) FROM jardineria.dbo.detalle_pedido));

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'K04', 'Consistencia', 'Diferencia de ventas: Fact_Ventas menos origen', 'ERR', 0,
       (SELECT CAST((SELECT SUM(total_linea) FROM DM_Jardineria.dbo.Fact_Ventas) - (SELECT SUM(cantidad*precio_unidad) FROM jardineria.dbo.detalle_pedido) AS DECIMAL(18,2)));

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'K05', 'Consistencia', 'Diferencia de filas: Dim_Producto menos producto del origen', 'ERR', 0,
       (SELECT (SELECT COUNT(*) FROM DM_Jardineria.dbo.Dim_Producto) - (SELECT COUNT(*) FROM jardineria.dbo.producto));

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'K06', 'Consistencia', 'Diferencia de filas: Dim_Cliente menos clientes distintos del origen', 'ERR', 0,
       (SELECT (SELECT COUNT(*) FROM DM_Jardineria.dbo.Dim_Cliente) - (SELECT COUNT(DISTINCT nombre_cliente) FROM jardineria.dbo.cliente));

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'K07', 'Consistencia', 'Diferencia de filas: Dim_Empleado menos empleado del origen', 'ERR', 0,
       (SELECT (SELECT COUNT(*) FROM DM_Jardineria.dbo.Dim_Empleado) - (SELECT COUNT(*) FROM jardineria.dbo.empleado));

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'K08', 'Consistencia', 'Diferencia de ventas por categoria (DM contra origen), categorias con diferencia', 'ERR', 0,
       (SELECT COUNT(*) FROM (SELECT p.Id_Categoria AS cat, SUM(f.total_linea) AS v FROM DM_Jardineria.dbo.Fact_Ventas f JOIN DM_Jardineria.dbo.Dim_Producto p ON p.SK_Producto=f.SK_Producto GROUP BY p.Id_Categoria) a JOIN (SELECT pr.Categoria AS cat, SUM(d.cantidad*d.precio_unidad) AS v FROM jardineria.dbo.detalle_pedido d JOIN jardineria.dbo.producto pr ON pr.ID_producto=d.ID_producto GROUP BY pr.Categoria) b ON a.cat=b.cat WHERE a.v<>b.v);

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'K09', 'Consistencia', 'Categorias con mas de una descripcion en Dim_Producto', 'ERR', 0,
       (SELECT COUNT(*) FROM (SELECT Id_Categoria FROM DM_Jardineria.dbo.Dim_Producto GROUP BY Id_Categoria HAVING COUNT(DISTINCT Desc_Categoria)>1) x);

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'T01', 'Calidad de texto', 'Textos con caracteres daniados (ej. A con tilde seguida de simbolo raro)', 'ERR', 0,
       (SELECT (SELECT COUNT(*) FROM DM_Jardineria.dbo.Dim_Producto WHERE nombre COLLATE Latin1_General_BIN LIKE '%'+CHAR(195)+'%' OR nombre COLLATE Latin1_General_BIN LIKE '%'+CHAR(194)+'%' OR proveedor COLLATE Latin1_General_BIN LIKE '%'+CHAR(195)+'%') + (SELECT COUNT(*) FROM DM_Jardineria.dbo.Dim_Cliente WHERE nombre_cliente COLLATE Latin1_General_BIN LIKE '%'+CHAR(195)+'%' OR nombre_contacto COLLATE Latin1_General_BIN LIKE '%'+CHAR(195)+'%' OR ciudad COLLATE Latin1_General_BIN LIKE '%'+CHAR(195)+'%'));

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'T02', 'Calidad de texto', 'Nombres de producto con barra invertida', 'ERR', 0,
       (SELECT COUNT(*) FROM DM_Jardineria.dbo.Dim_Producto WHERE nombre LIKE '%\%');

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'T03', 'Calidad de texto', 'Textos con espacios al inicio, al final o dobles (producto y cliente)', 'ERR', 0,
       (SELECT (SELECT COUNT(*) FROM DM_Jardineria.dbo.Dim_Producto WHERE DATALENGTH(nombre)<>DATALENGTH(LTRIM(RTRIM(nombre))) OR nombre LIKE '%  %' OR DATALENGTH(proveedor)<>DATALENGTH(LTRIM(RTRIM(proveedor)))) + (SELECT COUNT(*) FROM DM_Jardineria.dbo.Dim_Cliente WHERE DATALENGTH(nombre_cliente)<>DATALENGTH(LTRIM(RTRIM(nombre_cliente))) OR nombre_cliente LIKE '%  %'));

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'B01', 'Regla de negocio (informativa)', 'Pedidos del origen sin lineas de detalle (no generan ventas)', 'INFO', 13,
       (SELECT COUNT(*) FROM jardineria.dbo.pedido p WHERE NOT EXISTS (SELECT 1 FROM jardineria.dbo.detalle_pedido d WHERE d.ID_pedido=p.ID_pedido));

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'B02', 'Regla de negocio (informativa)', 'Pedidos del origen con fecha esperada anterior a la fecha del pedido', 'INFO', 4,
       (SELECT COUNT(*) FROM jardineria.dbo.pedido WHERE fecha_esperada<fecha_pedido);

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'B03', 'Regla de negocio (informativa)', 'Combinaciones pedido + numero_linea repetidas en el detalle del origen', 'INFO', 15,
       (SELECT COUNT(*) FROM (SELECT ID_pedido, numero_linea FROM jardineria.dbo.detalle_pedido GROUP BY ID_pedido, numero_linea HAVING COUNT(*)>1) x);

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'B04', 'Regla de negocio (informativa)', 'Productos que nunca se vendieron', 'INFO', 129,
       (SELECT COUNT(*) FROM DM_Jardineria.dbo.Dim_Producto p WHERE NOT EXISTS (SELECT 1 FROM DM_Jardineria.dbo.Fact_Ventas f WHERE f.SK_Producto=p.SK_Producto));

INSERT INTO #resultado (id_prueba, dimension, prueba, tipo, esperado, obtenido)
SELECT 'B05', 'Regla de negocio (informativa)', 'Categorias sin ninguna venta', 'INFO', 1,
       (SELECT COUNT(*) FROM Staging_Jardineria.dbo.stg_categoria_producto c WHERE NOT EXISTS (SELECT 1 FROM DM_Jardineria.dbo.Fact_Ventas f JOIN DM_Jardineria.dbo.Dim_Producto p ON p.SK_Producto=f.SK_Producto WHERE p.Id_Categoria=c.Id_Categoria));

-- ---------------------------------------------------------------------
-- RESULTADO 1: resumen
-- ---------------------------------------------------------------------
;WITH r AS (
    SELECT *, CASE WHEN tipo = 'ERR' AND obtenido = esperado THEN 'PASS'
                   WHEN tipo = 'ERR' THEN 'FAIL'
                   WHEN obtenido = esperado THEN 'ADVERTENCIA (esperada)'
                   ELSE 'REVISAR' END AS resultado
    FROM #resultado)
SELECT resultado, COUNT(*) AS pruebas FROM r GROUP BY resultado
UNION ALL
SELECT 'TOTAL DE PRUEBAS', COUNT(*) FROM r;

-- ---------------------------------------------------------------------
-- RESULTADO 2: detalle de cada prueba
-- ---------------------------------------------------------------------
SELECT id_prueba, dimension, prueba, tipo, esperado, obtenido,
       CASE WHEN tipo = 'ERR' AND obtenido = esperado THEN 'PASS'
            WHEN tipo = 'ERR' THEN 'FAIL'
            WHEN obtenido = esperado THEN 'ADVERTENCIA (esperada)'
            ELSE 'REVISAR' END AS resultado
FROM #resultado
ORDER BY orden;
GO
