using System.Data;
using PiedrasCastillo.DAL.Repositories;
using PiedrasCastillo.Entities;

namespace PiedrasCastillo.BLL.Services
{
    public class ConsultaService
    {
        private readonly ConsultaRepository _repo = new();

        public DataTable ObtenerHistorialCliente(int idCliente)
        {
            return _repo.ObtenerHistorialPorCliente(idCliente);
        }

        public DataTable EjecutarReporte(ConsultaReporte consulta, string? estado = null, DateTime? desde = null, DateTime? hasta = null)
        {
            var parametros = new Dictionary<string, object?>();

            if (consulta.RequiereParametroEstado)
            {
                parametros["@estado"] = string.IsNullOrWhiteSpace(estado) || estado == "TODOS" ? null : estado;
            }
            if (consulta.RequiereParametroFecha)
            {
                parametros["@desde"] = (desde ?? new DateTime(2025, 1, 1)).Date;
                parametros["@hasta"] = (hasta ?? new DateTime(2026, 12, 31)).Date;
            }

            return _repo.EjecutarConsulta(consulta.SqlQuery, parametros);
        }

        public List<ConsultaReporte> ObtenerCatalogoConsultas()
        {
            return new List<ConsultaReporte>
            {
                // ================= CONSULTAS BÁSICAS =================
                new ConsultaReporte
                {
                    Codigo = "BAS-01",
                    Categoria = "Básica",
                    Titulo = "1. Cotizaciones por estado (más recientes primero)",
                    Descripcion = "Lista las cotizaciones filtradas por estado ordenadas de la más reciente a la más antigua.",
                    RequiereParametroEstado = true,
                    EstadoPorDefecto = "APROBADA",
                    SqlQuery = @"
                        SELECT codigo, fecha_cotizacion, validez_dias, estado, descuento
                        FROM dbo.Cotizacion
                        WHERE (@estado IS NULL OR estado = @estado)
                        ORDER BY fecha_cotizacion DESC;"
                },
                new ConsultaReporte
                {
                    Codigo = "BAS-02",
                    Categoria = "Básica",
                    Titulo = "2. Apellidos distintos que empiezan con 'C'",
                    Descripcion = "Apellidos distintos de clientes naturales que empiezan con la letra C.",
                    SqlQuery = @"
                        SELECT DISTINCT apellidos
                        FROM dbo.ClienteNatural
                        WHERE apellidos LIKE 'C%'
                        ORDER BY apellidos;"
                },
                new ConsultaReporte
                {
                    Codigo = "BAS-03",
                    Categoria = "Básica",
                    Titulo = "3. Cantidad de cotizaciones por estado",
                    Descripcion = "Agrupación y conteo total de cotizaciones según su estado.",
                    SqlQuery = @"
                        SELECT estado, COUNT(*) AS total_cotizaciones
                        FROM dbo.Cotizacion
                        GROUP BY estado
                        ORDER BY total_cotizaciones DESC;"
                },
                new ConsultaReporte
                {
                    Codigo = "BAS-04",
                    Categoria = "Básica",
                    Titulo = "1. Tipos de piedra con más de 5 líneas cotizadas",
                    Descripcion = "Variedades de piedra más solicitadas en detalles de cotización (HAVING COUNT > 5).",
                    SqlQuery = @"
                        SELECT v.tipo_piedra, COUNT(*) AS lineas_cotizadas, SUM(d.cantidad) AS cantidad_total
                        FROM dbo.DetalleCotizacion AS d
                        JOIN dbo.Variedad AS v ON v.id_variedad = d.id_variedad
                        GROUP BY v.tipo_piedra
                        HAVING COUNT(*) > 5
                        ORDER BY lineas_cotizadas DESC;"
                },
                new ConsultaReporte
                {
                    Codigo = "BAS-05",
                    Categoria = "Básica",
                    Titulo = "6. Estadísticas de pagos por método y moneda",
                    Descripcion = "Cantidad, suma, promedio, mínimo y máximo de pagos agrupados por método y moneda.",
                    SqlQuery = @"
                        SELECT metodo, moneda, COUNT(*) AS num_pagos,
                               CAST(SUM(monto) AS DECIMAL(12,2)) AS monto_total,
                               CAST(AVG(monto) AS DECIMAL(12,2)) AS monto_promedio,
                               MIN(monto) AS monto_minimo, MAX(monto) AS monto_maximo
                        FROM dbo.PagoVenta
                        GROUP BY metodo, moneda
                        ORDER BY monto_total DESC;"
                },
                new ConsultaReporte
                {
                    Codigo = "BAS-06",
                    Categoria = "Básica",
                    Titulo = "6. Proyectos con su cotización, estado y cliente",
                    Descripcion = "Relación completa entre Proyecto, Cotización, Preproyecto y Cliente Natural.",
                    SqlQuery = @"
                        SELECT p.codigo AS proyecto, p.direccion_obra, p.estado AS estado_proyecto,
                               c.codigo AS cotizacion, cn.nombres + ' ' + cn.apellidos AS cliente
                        FROM dbo.Proyecto AS p
                        JOIN dbo.Cotizacion AS c ON c.id_cotizacion = p.id_cotizacion
                        JOIN dbo.Preproyecto AS pp ON pp.id_preproyecto = c.id_preproyecto
                        JOIN dbo.ClienteNatural AS cn ON cn.id_cliente = pp.id_cliente
                        ORDER BY p.codigo;"
                },
                new ConsultaReporte
                {
                    Codigo = "BAS-07",
                    Categoria = "Básica",
                    Titulo = "10. Vendedores con más de 3 órdenes y total cobrado en PEN",
                    Descripcion = "Desempeño de vendedores con más de 3 órdenes de venta pagadas en soles.",
                    SqlQuery = @"
                        SELECT ve.nombres + ' ' + ve.apellidos AS vendedor,
                               COUNT(DISTINCT ov.id_ordenventa) AS ordenes,
                               SUM(pg.monto) AS total_cobrado_pen
                        FROM dbo.Vendedor AS ve
                        JOIN dbo.OrdenVenta AS ov ON ov.id_vendedor = ve.id_vendedor
                        JOIN dbo.PagoVenta AS pg ON pg.id_ordenventa = ov.id_ordenventa
                        WHERE pg.moneda = 'PEN'
                        GROUP BY ve.nombres, ve.apellidos
                        HAVING COUNT(DISTINCT ov.id_ordenventa) > 3
                        ORDER BY total_cobrado_pen DESC;"
                },
                new ConsultaReporte
                {
                    Codigo = "BAS-08",
                    Categoria = "Básica",
                    Titulo = "8. Pagos por Yape o Transferencia en rango de fechas",
                    Descripcion = "Filtra los pagos realizados mediante YAPE o TRANSFERENCIA dentro de las fechas seleccionadas.",
                    RequiereParametroFecha = true,
                    SqlQuery = @"
                        SELECT id_pagoventa, id_ordenventa, numero_pago, monto, moneda, metodo, fecha_pago
                        FROM dbo.PagoVenta
                        WHERE fecha_pago BETWEEN @desde AND @hasta
                          AND metodo IN ('YAPE', 'TRANSFERENCIA')
                        ORDER BY fecha_pago, id_pagoventa;"
                },
                new ConsultaReporte
                {
                    Codigo = "BAS-09",
                    Categoria = "Básica",
                    Titulo = "9. Órdenes de venta sin ningún pago registrado",
                    Descripcion = "Anti-join (LEFT JOIN IS NULL) para detectar órdenes sin abonos.",
                    SqlQuery = @"
                        SELECT ov.id_ordenventa, p.codigo AS proyecto, ov.fecha_venta, ov.estado
                        FROM dbo.OrdenVenta AS ov
                        JOIN dbo.Proyecto AS p ON p.id_proyecto = ov.id_proyecto
                        LEFT JOIN dbo.PagoVenta AS pg ON pg.id_ordenventa = ov.id_ordenventa
                        WHERE pg.id_pagoventa IS NULL;"
                },
                new ConsultaReporte
                {
                    Codigo = "BAS-10",
                    Categoria = "Básica",
                    Titulo = "10. Líneas de cotización en PEN sobre el precio promedio",
                    Descripcion = "Subconsulta escalar que compara el precio aplicado contra el promedio en soles.",
                    SqlQuery = @"
                        SELECT d.id_cotizacion, d.linea, s.nombre AS servicio, d.cantidad, d.precio_aplicado
                        FROM dbo.DetalleCotizacion AS d
                        JOIN dbo.Servicio AS s ON s.id_servicio = d.id_servicio
                        WHERE d.moneda = 'PEN'
                          AND d.precio_aplicado > (SELECT AVG(precio_aplicado)
                                                   FROM dbo.DetalleCotizacion
                                                   WHERE moneda = 'PEN')
                        ORDER BY d.precio_aplicado DESC;"
                },

                // ================= CONSULTAS AVANZADAS =================
                new ConsultaReporte
                {
                    Codigo = "ADV-01",
                    Categoria = "Avanzada",
                    Titulo = "9. Clientes con cotizaciones por estado (JOIN Supertipo/Subtipo)",
                    Descripcion = "Lista clientes naturales y jurídicos con cotizaciones en el estado elegido (por defecto APROBADA para mostrar registros).",
                    RequiereParametroEstado = true,
                    EstadoPorDefecto = "APROBADA",
                    SqlQuery = @"
                        SELECT  c.id_cliente,
                                COALESCE(cj.razon_social, cn.nombres + ' ' + cn.apellidos) AS nombre_o_razon_social,
                                ISNULL(c.telefono, 'Sin teléfono') AS telefono,
                                CASE WHEN cn.id_cliente IS NOT NULL THEN 'NATURAL' ELSE 'JURIDICO' END AS tipo_cliente,
                                COUNT(cot.id_cotizacion) AS cantidad_cotizaciones
                        FROM dbo.Cliente AS c
                        LEFT JOIN dbo.ClienteNatural AS cn ON cn.id_cliente = c.id_cliente
                        LEFT JOIN dbo.ClienteJuridico AS cj ON cj.id_cliente = c.id_cliente
                        JOIN dbo.Preproyecto AS pp ON pp.id_cliente = c.id_cliente
                        JOIN dbo.Cotizacion AS cot ON cot.id_preproyecto = pp.id_preproyecto
                        WHERE (@estado IS NULL OR cot.estado = @estado)
                        GROUP BY c.id_cliente, cn.nombres, cn.apellidos, cj.razon_social, c.telefono, cn.id_cliente
                        ORDER BY cantidad_cotizaciones DESC, nombre_o_razon_social;"
                },
                new ConsultaReporte
                {
                    Codigo = "ADV-02",
                    Categoria = "Avanzada",
                    Titulo = "5. Recaudación por Orden de Venta y Proyecto (Último trimestre registrado)",
                    Descripcion = "Convierte pagos en USD a PEN usando el tipo de cambio de la cotización en los últimos 3 meses registrados.",
                    SqlQuery = @"
                        SELECT 
                            ov.id_ordenventa,
                            p.codigo AS codigo_proyecto,
                            p.direccion_obra,
                            ov.estado AS estado_venta,
                            COUNT(pv.id_pagoventa) AS cantidad_abonos,
                            CAST(SUM(CASE WHEN pv.moneda = 'USD' THEN pv.monto * ISNULL(c.tipo_cambio, 3.45) ELSE pv.monto END) AS DECIMAL(12,2)) AS total_recaudado_pen
                        FROM dbo.Proyecto p
                        INNER JOIN dbo.Cotizacion c ON c.id_cotizacion = p.id_cotizacion
                        INNER JOIN dbo.OrdenVenta ov ON ov.id_proyecto = p.id_proyecto
                        INNER JOIN dbo.PagoVenta pv ON pv.id_ordenventa = ov.id_ordenventa
                        WHERE pv.fecha_pago >= DATEADD(MONTH, -3, (SELECT MAX(fecha_pago) FROM dbo.PagoVenta))
                        GROUP BY ov.id_ordenventa, p.codigo, p.direccion_obra, ov.estado
                        ORDER BY total_recaudado_pen DESC;"
                },
                new ConsultaReporte
                {
                    Codigo = "ADV-03",
                    Categoria = "Avanzada",
                    Titulo = "3. Proyectos cuyo costo en servicios supera el promedio general",
                    Descripcion = "CTE + Subconsulta escalar sobre vw_DetalleCotizacion para identificar proyectos de alto valor.",
                    SqlQuery = @"
                        WITH total_por_proyecto AS (
                            SELECT p.id_proyecto, p.codigo AS codigo_proyecto,
                                   ISNULL(p.nombre, p.direccion_obra) AS proyecto_obra,
                                   p.estado AS estado_proyecto,
                                   SUM(dc.subtotal_soles) AS total_servicios_soles
                            FROM dbo.Proyecto AS p
                            JOIN dbo.Cotizacion AS c ON c.id_cotizacion = p.id_cotizacion
                            JOIN dbo.vw_DetalleCotizacion AS dc ON dc.id_cotizacion = c.id_cotizacion
                            GROUP BY p.id_proyecto, p.codigo, p.nombre, p.direccion_obra, p.estado
                        )
                        SELECT codigo_proyecto, proyecto_obra, estado_proyecto, total_servicios_soles,
                               CAST((SELECT AVG(total_servicios_soles) FROM total_por_proyecto) AS DECIMAL(12,2)) AS promedio_general_soles
                        FROM total_por_proyecto tpp
                        WHERE tpp.total_servicios_soles > (SELECT AVG(total_servicios_soles) FROM total_por_proyecto)
                        ORDER BY tpp.total_servicios_soles DESC;"
                },
                new ConsultaReporte
                {
                    Codigo = "ADV-04",
                    Categoria = "Avanzada",
                    Titulo = "12. Ranking de servicios más cotizados (ROW_NUMBER)",
                    Descripcion = "Top 10 servicios técnicos más cotizados por monto total en soles usando funciones de ventana.",
                    SqlQuery = @"
                        WITH servicios_cotizados AS (
                            SELECT s.id_servicio, s.codigo, s.nombre,
                                   COUNT(dc.id_detalle_cot) AS lineas_cotizadas,
                                   SUM(dc.cantidad) AS cantidad_total_cotizada,
                                   SUM(dc.subtotal_soles) AS monto_total_soles
                            FROM dbo.Servicio AS s
                            JOIN dbo.DetalleCotizacion AS d ON d.id_servicio = s.id_servicio
                            JOIN dbo.vw_DetalleCotizacion AS dc ON dc.id_detalle_cot = d.id_detalle_cot
                            JOIN dbo.Cotizacion AS c ON c.id_cotizacion = d.id_cotizacion
                            WHERE c.estado IN ('APROBADA','PENDIENTE')
                            GROUP BY s.id_servicio, s.codigo, s.nombre
                        )
                        SELECT TOP 10
                               ROW_NUMBER() OVER (ORDER BY monto_total_soles DESC) AS posicion,
                               codigo, nombre, lineas_cotizadas, cantidad_total_cotizada, monto_total_soles
                        FROM servicios_cotizados
                        ORDER BY posicion;"
                },
                new ConsultaReporte
                {
                    Codigo = "ADV-05",
                    Categoria = "Avanzada",
                    Titulo = "11. Saldo pendiente por Orden de Venta (vw_Contrato_Resumen)",
                    Descripcion = "Control de cobranzas: subtotal, descuento, adelanto pactado, pagado y saldo por cobrar.",
                    SqlQuery = @"
                        SELECT cr.codigo AS codigo_cotizacion,
                               cr.subtotal_soles, cr.descuento_soles, cr.total_soles,
                               cr.adelanto_pactado_soles, cr.pagado_soles, cr.saldo_soles,
                               ov.id_ordenventa, ov.estado AS estado_orden_venta,
                               CASE WHEN cr.total_soles = 0 THEN 0
                                    ELSE CAST(cr.pagado_soles * 100.0 / cr.total_soles AS DECIMAL(5,2))
                               END AS porcentaje_pagado
                        FROM dbo.vw_Contrato_Resumen AS cr
                        JOIN dbo.Proyecto AS p ON p.id_cotizacion = cr.id_cotizacion
                        JOIN dbo.OrdenVenta AS ov ON ov.id_proyecto = p.id_proyecto
                        WHERE cr.saldo_soles > 0 AND ov.estado <> 'ANULADA'
                        ORDER BY cr.saldo_soles DESC;"
                },
                new ConsultaReporte
                {
                    Codigo = "ADV-06",
                    Categoria = "Avanzada",
                    Titulo = "4. Clientes naturales con pagos acumulados > S/ 10,000",
                    Descripcion = "Subconsulta correlacionada que suma todos los abonos de proyectos por cliente natural.",
                    SqlQuery = @"
                        SELECT cl.id_cliente, cn.dni,
                               CONCAT(cn.nombres, ' ', cn.apellidos) AS cliente_natural,
                               cl.telefono, cl.direccion
                        FROM dbo.ClienteNatural cn
                        INNER JOIN dbo.Cliente cl ON cl.id_cliente = cn.id_cliente
                        WHERE (
                            SELECT SUM(CASE WHEN pv.moneda = 'USD' THEN pv.monto * ISNULL(c.tipo_cambio, 3.45) ELSE pv.monto END)
                            FROM dbo.Preproyecto pp
                            INNER JOIN dbo.Cotizacion c ON c.id_preproyecto = pp.id_preproyecto
                            INNER JOIN dbo.Proyecto p ON p.id_cotizacion = c.id_cotizacion
                            INNER JOIN dbo.OrdenVenta ov ON ov.id_proyecto = p.id_proyecto
                            INNER JOIN dbo.PagoVenta pv ON pv.id_ordenventa = ov.id_ordenventa
                            WHERE pp.id_cliente = cn.id_cliente
                        ) > 10000;"
                },
                new ConsultaReporte
                {
                    Codigo = "ADV-07",
                    Categoria = "Avanzada",
                    Titulo = "3. Clientes recurrentes (más de 1 preproyecto con EXISTS)",
                    Descripcion = "Subconsulta correlacionada con EXISTS para detectar clientes con múltiples solicitudes.",
                    SqlQuery = @"
                        SELECT cl.id_cliente,
                               COALESCE(cj.razon_social, CONCAT(cn.nombres, ' ', cn.apellidos)) AS nombre_o_razon_social,
                               CASE WHEN cj.id_cliente IS NOT NULL THEN 'JURÍDICO' ELSE 'NATURAL' END AS tipo_cliente,
                               cl.telefono,
                               (SELECT COUNT(*) FROM dbo.Preproyecto pp2 WHERE pp2.id_cliente = cl.id_cliente) AS total_solicitudes
                        FROM dbo.Cliente cl
                        LEFT JOIN dbo.ClienteNatural cn ON cn.id_cliente = cl.id_cliente
                        LEFT JOIN dbo.ClienteJuridico cj ON cj.id_cliente = cl.id_cliente
                        WHERE EXISTS (
                            SELECT 1 FROM dbo.Preproyecto pp
                            WHERE pp.id_cliente = cl.id_cliente
                            GROUP BY pp.id_cliente HAVING COUNT(*) > 1
                        )
                        ORDER BY total_solicitudes DESC;"
                },
                new ConsultaReporte
                {
                    Codigo = "ADV-08",
                    Categoria = "Avanzada",
                    Titulo = "7. Ranking y cuota de mercado por Vendedor (RANK OVER)",
                    Descripcion = "Calcula el puesto y porcentaje de participación en ingresos de cada vendedor.",
                    SqlQuery = @"
                        SELECT CONCAT(v.nombres, ' ', v.apellidos) AS vendedor,
                               COUNT(DISTINCT ov.id_ordenventa) AS total_ventas,
                               CAST(SUM(CASE WHEN pv.moneda = 'USD' THEN pv.monto * 3.45 ELSE pv.monto END) AS DECIMAL(12,2)) AS recaudado_pen,
                               RANK() OVER (ORDER BY SUM(CASE WHEN pv.moneda = 'USD' THEN pv.monto * 3.45 ELSE pv.monto END) DESC) AS puesto_ranking,
                               CAST(SUM(CASE WHEN pv.moneda = 'USD' THEN pv.monto * 3.45 ELSE pv.monto END) * 100.0 /
                                    SUM(SUM(CASE WHEN pv.moneda = 'USD' THEN pv.monto * 3.45 ELSE pv.monto END)) OVER () AS DECIMAL(5,2)) AS porcentaje_participacion
                        FROM dbo.Vendedor v
                        INNER JOIN dbo.OrdenVenta ov ON ov.id_vendedor = v.id_vendedor
                        INNER JOIN dbo.PagoVenta pv ON pv.id_ordenventa = ov.id_ordenventa
                        GROUP BY v.id_vendedor, v.nombres, v.apellidos;"
                },
                new ConsultaReporte
                {
                    Codigo = "ADV-09",
                    Categoria = "Avanzada",
                    Titulo = "9. Recaudación mensual con subtotales (GROUP BY ROLLUP)",
                    Descripcion = "Resumen mensual y subtotales anuales de pagos recibidos (meses con >= 3 pagos).",
                    SqlQuery = @"
                        SELECT
                            CASE WHEN GROUPING(YEAR(pv.fecha_pago)) = 1 THEN 'TOTAL GENERAL'
                                 ELSE CAST(YEAR(pv.fecha_pago) AS VARCHAR(4)) END AS anio,
                            CASE WHEN GROUPING(YEAR(pv.fecha_pago)) = 1 THEN NULL
                                 WHEN GROUPING(MONTH(pv.fecha_pago)) = 1 THEN 'Subtotal año'
                                 ELSE RIGHT('0' + CAST(MONTH(pv.fecha_pago) AS VARCHAR(2)), 2) END AS mes,
                            COUNT(pv.id_pagoventa) AS cantidad_pagos,
                            CAST(SUM(CASE WHEN pv.moneda = 'USD' THEN pv.monto * ISNULL(c.tipo_cambio, 3.45) ELSE pv.monto END) AS DECIMAL(12,2)) AS total_pen,
                            CAST(AVG(CASE WHEN pv.moneda = 'USD' THEN pv.monto * ISNULL(c.tipo_cambio, 3.45) ELSE pv.monto END) AS DECIMAL(12,2)) AS promedio_pago_pen,
                            MIN(pv.monto) AS pago_menor,
                            MAX(pv.monto) AS pago_mayor
                        FROM dbo.PagoVenta pv
                        INNER JOIN dbo.OrdenVenta ov ON ov.id_ordenventa = pv.id_ordenventa
                        INNER JOIN dbo.Proyecto p ON p.id_proyecto = ov.id_proyecto
                        INNER JOIN dbo.Cotizacion c ON c.id_cotizacion = p.id_cotizacion
                        GROUP BY ROLLUP (YEAR(pv.fecha_pago), MONTH(pv.fecha_pago))
                        HAVING COUNT(pv.id_pagoventa) >= 3
                        ORDER BY GROUPING(YEAR(pv.fecha_pago)), YEAR(pv.fecha_pago),
                                 GROUPING(MONTH(pv.fecha_pago)), MONTH(pv.fecha_pago);"
                },
                new ConsultaReporte
                {
                    Codigo = "ADV-10",
                    Categoria = "Avanzada",
                    Titulo = "10. Auditoría de calidad e integridad de datos (UNION ALL)",
                    Descripcion = "Detecta cotizaciones sin detalle, órdenes sin pagos, órdenes sin vendedor o detalles sin variedad.",
                    SqlQuery = @"
                        SELECT h.tipo_hallazgo, COUNT(*) AS casos,
                               MIN(h.referencia) AS primera_referencia,
                               MAX(h.referencia) AS ultima_referencia
                        FROM (
                            SELECT 'Cotización sin detalle' AS tipo_hallazgo, c.codigo AS referencia
                            FROM dbo.Cotizacion c
                            LEFT JOIN dbo.DetalleCotizacion dc ON dc.id_cotizacion = c.id_cotizacion
                            WHERE dc.id_detalle_cot IS NULL
                            UNION ALL
                            SELECT 'Orden de venta sin pagos', p.codigo
                            FROM dbo.OrdenVenta ov
                            INNER JOIN dbo.Proyecto p ON p.id_proyecto = ov.id_proyecto
                            LEFT JOIN dbo.PagoVenta pv ON pv.id_ordenventa = ov.id_ordenventa
                            WHERE pv.id_pagoventa IS NULL
                            UNION ALL
                            SELECT 'Orden de venta sin vendedor', p.codigo
                            FROM dbo.OrdenVenta ov
                            INNER JOIN dbo.Proyecto p ON p.id_proyecto = ov.id_proyecto
                            WHERE NOT EXISTS (SELECT 1 FROM dbo.Vendedor ve WHERE ve.id_vendedor = ov.id_vendedor)
                            UNION ALL
                            SELECT 'Detalle sin variedad de piedra', c.codigo
                            FROM dbo.DetalleCotizacion dc
                            INNER JOIN dbo.Cotizacion c ON c.id_cotizacion = dc.id_cotizacion
                            WHERE NOT EXISTS (SELECT 1 FROM dbo.Variedad v WHERE v.id_variedad = dc.id_variedad)
                        ) AS h
                        GROUP BY h.tipo_hallazgo
                        ORDER BY casos DESC;"
                }
            };
        }
    }
}