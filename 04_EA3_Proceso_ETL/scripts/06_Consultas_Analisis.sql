/* =====================================================================
   EA3 - Proceso ETL | Grupo 16 | Base de Datos II
   Script 06: Consultas de analisis sobre el Data Mart (DM_Jardineria)
   ===================================================================== */
USE DM_Jardineria;
GO
-- 1) PRODUCTO MAS VENDIDO por unidades (top 10)
SELECT TOP 10 p.CodigoProducto, p.nombre AS producto, p.Desc_Categoria AS categoria,
       SUM(f.cantidad) AS unidades_vendidas,
       SUM(f.total_linea) AS ventas
FROM dbo.Fact_Ventas f
JOIN dbo.Dim_Producto p ON p.SK_Producto = f.SK_Producto
GROUP BY p.CodigoProducto, p.nombre, p.Desc_Categoria
ORDER BY unidades_vendidas DESC, ventas DESC;

-- 2) PRODUCTO MAS VENDIDO por ingresos (top 10)
SELECT TOP 10 p.CodigoProducto, p.nombre AS producto, p.Desc_Categoria AS categoria,
       SUM(f.total_linea) AS ventas,
       SUM(f.cantidad) AS unidades_vendidas
FROM dbo.Fact_Ventas f
JOIN dbo.Dim_Producto p ON p.SK_Producto = f.SK_Producto
GROUP BY p.CodigoProducto, p.nombre, p.Desc_Categoria
ORDER BY ventas DESC;

-- 3) Producto mas vendido SIN contar pedidos rechazados
SELECT TOP 5 p.CodigoProducto, p.nombre AS producto,
       SUM(f.cantidad) AS unidades_vendidas, SUM(f.total_linea) AS ventas
FROM dbo.Fact_Ventas f
JOIN dbo.Dim_Producto p ON p.SK_Producto = f.SK_Producto
JOIN dbo.Dim_Estado_Pedido e ON e.SK_Estado = f.SK_Estado
WHERE e.estado <> 'Rechazado'
GROUP BY p.CodigoProducto, p.nombre
ORDER BY unidades_vendidas DESC;

-- 4) Ventas por anio (todas las lineas y solo pedidos no rechazados)
SELECT t.anio,
       SUM(f.total_linea) AS ventas_totales,
       SUM(CASE WHEN e.estado <> 'Rechazado' THEN f.total_linea ELSE 0 END) AS ventas_sin_rechazados,
       SUM(f.cantidad) AS unidades
FROM dbo.Fact_Ventas f
JOIN dbo.Dim_Tiempo t ON t.SK_Tiempo = f.SK_Tiempo
JOIN dbo.Dim_Estado_Pedido e ON e.SK_Estado = f.SK_Estado
GROUP BY t.anio
ORDER BY t.anio;

-- 5) Ventas por anio y trimestre
SELECT t.anio, t.trimestre, SUM(f.total_linea) AS ventas, SUM(f.cantidad) AS unidades
FROM dbo.Fact_Ventas f
JOIN dbo.Dim_Tiempo t ON t.SK_Tiempo = f.SK_Tiempo
GROUP BY t.anio, t.trimestre
ORDER BY t.anio, t.trimestre;

-- 6) Ventas por categoria de producto
SELECT p.Desc_Categoria AS categoria, SUM(f.cantidad) AS unidades, SUM(f.total_linea) AS ventas,
       CAST(100.0 * SUM(f.total_linea) / SUM(SUM(f.total_linea)) OVER () AS DECIMAL(5,2)) AS porcentaje_ventas
FROM dbo.Fact_Ventas f
JOIN dbo.Dim_Producto p ON p.SK_Producto = f.SK_Producto
GROUP BY p.Desc_Categoria
ORDER BY ventas DESC;

-- 7) Ventas por estado del pedido
SELECT e.estado, COUNT(*) AS lineas, SUM(f.cantidad) AS unidades, SUM(f.total_linea) AS ventas,
       CAST(100.0 * SUM(f.total_linea) / SUM(SUM(f.total_linea)) OVER () AS DECIMAL(5,2)) AS porcentaje_ventas
FROM dbo.Fact_Ventas f
JOIN dbo.Dim_Estado_Pedido e ON e.SK_Estado = f.SK_Estado
GROUP BY e.estado
ORDER BY ventas DESC;

-- 8) Top 10 clientes por ventas
SELECT TOP 10 c.nombre_cliente, c.ciudad, c.pais, SUM(f.total_linea) AS ventas, COUNT(DISTINCT f.ID_pedido) AS pedidos
FROM dbo.Fact_Ventas f
JOIN dbo.Dim_Cliente c ON c.SK_Cliente = f.SK_Cliente
GROUP BY c.nombre_cliente, c.ciudad, c.pais
ORDER BY ventas DESC;

-- 9) Ventas por pais del cliente
SELECT c.pais, SUM(f.total_linea) AS ventas, COUNT(DISTINCT c.SK_Cliente) AS clientes_con_compras
FROM dbo.Fact_Ventas f
JOIN dbo.Dim_Cliente c ON c.SK_Cliente = f.SK_Cliente
GROUP BY c.pais
ORDER BY ventas DESC;

-- 10) Ventas por empleado representante (top 10)
SELECT TOP 10 e.nombre_completo, e.puesto, e.oficina_ciudad, SUM(f.total_linea) AS ventas
FROM dbo.Fact_Ventas f
JOIN dbo.Dim_Empleado e ON e.SK_Empleado = f.SK_Empleado
GROUP BY e.nombre_completo, e.puesto, e.oficina_ciudad
ORDER BY ventas DESC;

-- 11) Ventas por mes (todos los anios juntos) para ver estacionalidad
SELECT t.mes, t.nombre_mes, SUM(f.total_linea) AS ventas
FROM dbo.Fact_Ventas f
JOIN dbo.Dim_Tiempo t ON t.SK_Tiempo = f.SK_Tiempo
GROUP BY t.mes, t.nombre_mes
ORDER BY t.mes;

-- 12) Categorias y productos sin ventas
SELECT 'Productos sin ninguna venta' AS indicador, COUNT(*) AS cantidad
FROM dbo.Dim_Producto p WHERE NOT EXISTS (SELECT 1 FROM dbo.Fact_Ventas f WHERE f.SK_Producto = p.SK_Producto)
UNION ALL
SELECT 'Categorias sin ninguna venta', COUNT(*)
FROM (SELECT DISTINCT Id_Categoria FROM dbo.Dim_Producto) x
WHERE NOT EXISTS (SELECT 1 FROM dbo.Fact_Ventas f JOIN dbo.Dim_Producto p ON p.SK_Producto = f.SK_Producto WHERE p.Id_Categoria = x.Id_Categoria);
GO
