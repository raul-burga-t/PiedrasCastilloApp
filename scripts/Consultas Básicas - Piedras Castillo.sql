--- Primera consulta: Cotizaciones aprobadas, de la más reciente a la más antigua.
SELECT codigo, fecha_cotizacion, validez_dias, estado, descuento
FROM dbo.Cotizacion
WHERE estado = 'APROBADA'
ORDER BY fecha_cotizacion DESC;

--- Segunda consulta: Apellidos distintos de clientes naturales que empiezan con 'C'.
SELECT DISTINCT apellidos
FROM dbo.ClienteNatural
WHERE apellidos LIKE 'C%'
ORDER BY apellidos;

--- Tercera consulta: Cantidad de cotizaciones por estado.
SELECT estado, COUNT(*) AS total_cotizaciones
FROM dbo.Cotizacion
GROUP BY estado
ORDER BY total_cotizaciones DESC;

--- Cuarta consulta: Tipos de piedra que aparecen en más de 5 líneas de cotización.
SELECT v.tipo_piedra, COUNT(*) AS lineas_cotizadas, SUM(d.cantidad) AS cantidad_total
FROM dbo.DetalleCotizacion AS d
JOIN dbo.Variedad AS v ON v.id_variedad = d.id_variedad
GROUP BY v.tipo_piedra
HAVING COUNT(*) > 5
ORDER BY lineas_cotizadas DESC;

--- Quinta consulta: Estadísticas de pagos por método de pago y moneda.
SELECT metodo, moneda, COUNT(*) AS num_pagos, SUM(monto) AS monto_total,
       AVG(monto) AS monto_promedio, MIN(monto) AS monto_minimo, MAX(monto) AS monto_maximo
FROM dbo.PagoVenta
GROUP BY metodo, moneda
ORDER BY monto_total DESC;

--- Sexta consulta: Proyectos con su cotización, estado y cliente.
SELECT p.codigo AS proyecto, p.direccion_obra, p.estado AS estado_proyecto,
       c.codigo AS cotizacion, cn.nombres + ' ' + cn.apellidos AS cliente
FROM dbo.Proyecto AS p
JOIN dbo.Cotizacion AS c ON c.id_cotizacion = p.id_cotizacion
JOIN dbo.Preproyecto AS pp ON pp.id_preproyecto = c.id_preproyecto
JOIN dbo.ClienteNatural AS cn ON cn.id_cliente = pp.id_cliente
ORDER BY p.codigo;

--- Séptima consulta: Vendedores con más de 3 órdenes de venta y total cobrado en soles.
SELECT ve.nombres + ' ' + ve.apellidos AS vendedor,
       COUNT(DISTINCT ov.id_ordenventa) AS ordenes,
       SUM(pg.monto) AS total_cobrado_pen
FROM dbo.Vendedor AS ve
JOIN dbo.OrdenVenta AS ov ON ov.id_vendedor = ve.id_vendedor
JOIN dbo.PagoVenta AS pg ON pg.id_ordenventa = ov.id_ordenventa
WHERE pg.moneda = 'PEN'
GROUP BY ve.nombres, ve.apellidos
HAVING COUNT(DISTINCT ov.id_ordenventa) > 3
ORDER BY total_cobrado_pen DESC;

--- Octava consulta: Pagos de octubre de 2026 realizados por Yape o transferencia.
SELECT id_pagoventa, id_ordenventa, numero_pago, monto, moneda, metodo, fecha_pago
FROM dbo.PagoVenta
WHERE fecha_pago BETWEEN '2026-10-01' AND '2026-10-31'
  AND metodo IN ('YAPE', 'TRANSFERENCIA')
ORDER BY fecha_pago, id_pagoventa;

--- Novena consulta: Órdenes de venta que todavía no registran ningún pago.
SELECT ov.id_ordenventa, ov.fecha_venta, ov.estado
FROM dbo.OrdenVenta AS ov
LEFT JOIN dbo.PagoVenta AS pg ON pg.id_ordenventa = ov.id_ordenventa
WHERE pg.id_pagoventa IS NULL;

--- Décima consulta: Líneas de cotización en PEN con precio mayor al promedio.
SELECT d.id_cotizacion, d.linea, s.nombre AS servicio, d.cantidad, d.precio_aplicado
FROM dbo.DetalleCotizacion AS d
JOIN dbo.Servicio AS s ON s.id_servicio = d.id_servicio
WHERE d.moneda = 'PEN'
  AND d.precio_aplicado > (SELECT AVG(precio_aplicado)
                           FROM dbo.DetalleCotizacion
                           WHERE moneda = 'PEN')
ORDER BY d.precio_aplicado DESC;