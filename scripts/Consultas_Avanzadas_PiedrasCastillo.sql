-- =====================================================================
-- CONSULTAS AVANZADAS - BASE DE DATOS Piedras Castillo
-- Proyecto: Implementación de un Diseño de Base de Datos Relacional
--           Orientado a la Gestión Operativa y el Análisis Comercial
-- Asignatura: Base de Datos - UNT (Escuela de Ingeniería Industrial)
-- Motor: SQL Server 2025
-- ---------------------------------------------------------------------
-- IMPORTANTE - POR QUÉ ALGUNAS CONSULTAS DEVUELVEN 0 FILAS
--   (solo se ven los encabezados de columna, ningún registro):
--
--   El script 01_poblacion.sql SOLO pobla las tablas del proceso
--   comercial/ventas: Cliente, ClienteNatural, Preproyecto, Servicio,
--   Variedad, Vendedor, Cotizacion, DetalleCotizacion, Proyecto,
--   OrdenVenta, PagoVenta. Las tablas de abastecimiento, inventario,
--   personal y órdenes de trabajo NO están pobladas todavía.
--
--   Además, en los datos de prueba:
--     * Todas las Cotizaciones están en estado 'APROBADA' (no hay
--       'PENDIENTE' ni 'RECHAZADA' ni 'VENCIDA').
--     * Todas las Órdenes de Venta están en estado 'ABIERTA' (no hay
--       'CERRADA' ni 'ANULADA').
--     * Los Pagos van de 2024-07 a 2026-10.
--
--   SOLUCIÓN aplicada en este archivo:
--     1) Las consultas que filtran por estado o por fecha usan VARIABLES
--        (DECLARE @... ) con el valor por defecto que pide el requerimiento
--        (Tabla 3). Si tu data usa otro estado/caso, cámbialo en la
--        variable y verás resultados.
--     2) Las consultas que dependen de tablas NO pobladas por
--        01_poblacion.sql llevan la nota "REQUIERE POBLACIÓN DE:" con la
--        lista de tablas que debes llenar para obtener registros.
--
-- Convenciones del esquema:
--   * Tablas en PascalCase (dbo.Cotizacion, dbo.Proyecto, ...).
--   * Columnas en snake_case (id_cotizacion, fecha_cotizacion, ...).
--   * Monedas 'PEN' y 'USD'; tipo_cambio en dbo.Cotizacion convierte USD a PEN.
--   * El catálogo de servicios está en dbo.Servicio; las variedades de piedra en dbo.Variedad.
--   * Empleado y Operario son subtipos de Trabajador; ClienteNatural y ClienteJuridico son subtipos de Cliente.
--   * PlanchaCompleta, PlanchaRetazo e Insumo son subtipos de Material (a través de PlanchaPiedra para las planchas).
--
-- Cada consulta incluye un encabezado con:
--   * QUÉ HACE:     descripción del resultado que devuelve.
--   * TIPO:        tipo de consulta avanzada empleada (JOIN complejo, subconsulta
--                  escalar/correlacionada, GROUP BY + HAVING, ventana, CTE, vista, etc.).
--   * REQUERIMIENTO: requerimiento del proyecto (Tabla 3 "Requerimientos de Consultas",
--                   Tabla 2 "Transacciones COREs" o proceso general de la Sección 2.2.1)
--                   al que está ligada la consulta.
--   * REQUIERE POBLACIÓN DE: (solo en consultas que dependen de tablas no pobladas
--                   por 01_poblacion.sql) lista de tablas que debes llenar para
--                   obtener registros.
-- =====================================================================

USE PiedrasCastillo;
GO
SET NOCOUNT ON;
GO


-- =====================================================================
-- CONSULTA 1 -- Clientes con cotizaciones en estado PENDIENTE (JOIN + ISNULL)
-- ---------------------------------------------------------------------
-- QUÉ HACE: Lista a todos los clientes (naturales y jurídicos) que tienen al menos
--          una cotización registrada en estado 'PENDIENTE', mostrando nombre/razón
--          social, apellidos (sólo naturales), teléfono, tipo de cliente y el número
--          de cotizaciones pendientes que tiene cada uno. Une el supertipo Cliente
--          con sus subtipos ClienteNatural y ClienteJuridico usando LEFT JOIN y
--          ISNULL para componer el "nombre a mostrar" sin duplicar filas.
-- TIPO:    JOIN Avanzado (5 tablas) + ISNULL + agregación por cliente.
-- REQUERIMIENTO: Requerimiento de Consulta N°1 (Tabla 3):
--          "Listar la razón social o nombres y apellidos, teléfono y tipo de
--          cliente de los Clientes que tienen Cotizaciones registradas en
--          estado 'Pendiente'". Tablas: Cliente, Cliente_Natural,
--          Cliente_Jurídico, Preproyecto, Cotización.
-- REQUIERE POBLACIÓN DE: ClienteJuridico (opcional, para ver también
--          clientes jurídicos). Las demás tablas ya están pobladas.
-- NOTA: El script de población solo registra cotizaciones en estado
--          'APROBADA'. El requerimiento pide 'PENDIENTE'; por eso se usa
--          la variable @estado_cotizacion (valor por defecto 'PENDIENTE').
--          Si quieres ver resultados con la data actual, cámbiala a
--          'APROBADA' o a NULL (este último listaría todos los estados).
-- =====================================================================
DECLARE @estado_cotizacion VARCHAR(15) = 'PENDIENTE';  -- cambiar a 'APROBADA' para ver datos con 01_poblacion.sql

SELECT  c.id_cliente,
        CASE
            WHEN cn.id_cliente IS NOT NULL
                THEN cn.nombres + ' ' + cn.apellidos
            ELSE cj.razon_social
        END                                                          AS nombre_o_razon_social,
        ISNULL(cn.apellidos, '-')                                     AS apellidos,
        ISNULL(c.telefono, 'Sin teléfono')                           AS telefono,
        CASE
            WHEN cn.id_cliente IS NOT NULL THEN 'NATURAL'
            ELSE 'JURIDICO'
        END                                                          AS tipo_cliente,
        COUNT(cot.id_cotizacion)                                     AS cotizaciones_pendientes
FROM    dbo.Cliente          AS c
LEFT JOIN dbo.ClienteNatural  AS cn  ON cn.id_cliente = c.id_cliente
LEFT JOIN dbo.ClienteJuridico AS cj  ON cj.id_cliente = c.id_cliente
JOIN    dbo.Preproyecto       AS pp  ON pp.id_cliente = c.id_cliente
JOIN    dbo.Cotizacion        AS cot ON cot.id_preproyecto = pp.id_preproyecto
WHERE   (@estado_cotizacion IS NULL OR cot.estado = @estado_cotizacion)
GROUP BY c.id_cliente,
        cn.nombres, cn.apellidos,
        cj.razon_social, c.telefono,
        cn.id_cliente, cj.id_cliente
ORDER BY cotizaciones_pendientes DESC,
        nombre_o_razon_social;
GO


-- =====================================================================
-- CONSULTA 2 -- Trabajador-Operario con su especialidad y tarifa de destajo
-- ---------------------------------------------------------------------
-- QUÉ HACE: Muestra el nombre completo del trabajador (de la superclase Trabajador)
--          junto con la especialidad técnica y la tarifa por destajo (tarifa_ml)
--          registradas en el subtipo Operario. Filtra los trabajadores que son
--          operarios (INNER JOIN con la tabla subtipo) y ordena por tarifa de
--          mayor a menor para identificar a los operarios mejor pagados.
-- TIPO:    JOIN simple entre supertipo (Trabajador) y subtipo (Operario) +
--          concatenación de nombres + ORDER BY.
-- REQUERIMIENTO: Requerimiento de Consulta N°2 (Tabla 3):
--          "Mostrar el Nombre Completo del Trabajador junto con su especialidad
--          y tarifa por destajo registradas en la subclase Operario".
--          Tablas: Trabajador, Operario. Ligado al CRUD de Operario.
-- REQUIERE POBLACIÓN DE: Trabajador, Operario. Estas tablas NO están
--          pobladas por 01_poblacion.sql, por lo que la consulta
--          devolverá 0 filas (solo encabezados) hasta que las llenes.
-- =====================================================================
SELECT  t.id_trabajador,
        t.nombres + ' ' + t.apellidos                 AS nombre_completo,
        t.num_doc                                     AS documento,
        ISNULL(o.especialidad, 'Sin especialidad')    AS especialidad,
        o.tarifa_ml                                   AS tarifa_por_destajo
FROM    dbo.Trabajador AS t
INNER JOIN dbo.Operario AS o ON o.id_trabajador = t.id_trabajador
ORDER BY o.tarifa_ml DESC,
        t.apellidos, t.nombres;
GO


-- =====================================================================
-- CONSULTA 3 -- Planchas (completas y retazos) por caballete
-- ---------------------------------------------------------------------
-- QUÉ HACE: Cuenta cuántas planchas de piedra (completas y retazos) hay
--          ubicadas actualmente en cada caballete del almacén, distinguiendo
--          el tipo (COMPLETA o RETAZO) y mostrando la cantidad de planchas
--          distintas y el total de metros/ubicados por caballete. Solo considera
--          materiales que efectivamente heredan de PlanchaPiedra (es decir, los
--          que están en dbo.PlanchaCompleta o dbo.PlanchaRetazo).
-- TIPO:    Agrupación simple (COUNT) con JOIN de tablas subtipo
--          (Material -> PlanchaPiedra -> PlanchaCompleta/PlanchaRetazo) +
--          AsignacionUbicacion + Caballete, usando UNION ALL dentro de un CTE.
-- REQUERIMIENTO: Requerimiento de Consulta N°3 (Tabla 3):
--          "Obtener el número total de Planchas de piedra (completas y retazos)
--          ubicadas actualmente en cada Caballete del almacén". Tablas: Caballete,
--          Asignación_Ubicación, Material, Plancha_Piedra.
-- REQUIERE POBLACIÓN DE: Caballete, Material, PlanchaPiedra,
--          PlanchaCompleta, PlanchaRetazo, AsignacionUbicacion. Ninguna de
--          estas tablas está poblada por 01_poblacion.sql, por lo que la
--          consulta devolverá 0 filas (solo encabezados) hasta que las llenes.
-- =====================================================================
WITH planchas_ubicadas AS
(
    -- Planchas completas
    SELECT  au.id_caballete,
            pc.id_material,
            'COMPLETA' AS tipo_plancha,
            au.cantidad_ubicada
    FROM    dbo.AsignacionUbicacion AS au
    JOIN    dbo.PlanchaCompleta AS pc ON pc.id_material = au.id_material

    UNION ALL

    -- Retazos (cada retazo es una unidad física distinta)
    SELECT  au.id_caballete,
            pr.id_material,
            'RETAZO'   AS tipo_plancha,
            au.cantidad_ubicada
    FROM    dbo.AsignacionUbicacion AS au
    JOIN    dbo.PlanchaRetazo      AS pr ON pr.id_material = au.id_material
)
SELECT  cab.codigo                               AS codigo_caballete,
        pu.tipo_plancha                          AS tipo_plancha,
        COUNT(*)                                 AS total_planchas,
        SUM(pu.cantidad_ubicada)                 AS total_ubicado
FROM    planchas_ubicadas AS pu
JOIN    dbo.Caballete     AS cab ON cab.id_caballete = pu.id_caballete
GROUP BY cab.codigo, pu.tipo_plancha
ORDER BY cab.codigo, pu.tipo_plancha;
GO


-- =====================================================================
-- CONSULTA 4 -- Notas de ingreso con su detalle en un rango de fechas
-- ---------------------------------------------------------------------
-- QUÉ HACE: Lista todas las notas de ingreso al almacén registradas dentro de un
--          rango de fechas (parámetros @desde / @hasta), mostrando para cada nota
--          el número de nota, el número de contenedor de procedencia, la fecha de
--          ingreso, el código de la orden de compra vinculada y cada línea
--          recibida (material, cantidad ingresada, precio unitario y subtotal de
--          la línea). Permite auditar la recepción de importaciones por fecha.
-- TIPO:    Búsqueda por parámetro (rango de fechas) con JOIN múltiple +
--          columna calculada (subtotal). Parámetros declarados con DECLARE.
-- REQUERIMIENTO: Requerimiento de Consulta N°4 (Tabla 3):
--          "Listar los detalles de todas las Notas de Ingreso registradas dentro
--          de un rango de fechas específico, junto con el número de contenedor
--          de procedencia". Tablas: Nota_Ingreso, Detalle_Ingreso. Ligado al
--          CORE "Nota de Ingreso" (Tabla 2) que vincula cada línea recibida con
--          su orden de compra.
-- REQUIERE POBLACIÓN DE: OrdenCompra, NotaIngreso, DetalleIngreso, Material.
--          Ninguna de estas tablas está poblada por 01_poblacion.sql, por lo
--          que la consulta devolverá 0 filas (solo encabezados) hasta que las
--          llenes. Ajusta @desde / @hasta al rango de tus fechas de ingreso.
-- =====================================================================
DECLARE @desde DATE = '20250101';
DECLARE @hasta DATE = '20261231';

SELECT  ni.num_nota,
        ni.num_contenedor                                  AS contenedor_procedencia,
        ni.fecha_ingreso,
        oc.codigo_oc                                       AS orden_compra,
        m.codigo                                           AS codigo_material,
        m.nombre                                           AS material,
        di.cantidad_ingresada,
        di.precio_unitario,
        CAST(di.cantidad_ingresada * di.precio_unitario AS DECIMAL(12,2)) AS subtotal_linea
FROM    dbo.NotaIngreso        AS ni
JOIN    dbo.OrdenCompra         AS oc ON oc.id_orden_compra = ni.id_orden_compra
JOIN    dbo.DetalleIngreso      AS di ON di.id_nota_ingreso   = ni.id_nota_ingreso
JOIN    dbo.Material            AS m  ON m.id_material        = di.id_material
WHERE   ni.fecha_ingreso BETWEEN @desde AND @hasta
ORDER BY ni.fecha_ingreso, ni.num_nota, di.id_detalle_ingreso;
GO


-- =====================================================================
-- CONSULTA 5 -- Planchas Sinterizadas disponibles en stock
-- ---------------------------------------------------------------------
-- QUÉ HACE: Muestra el código, nombre del material, largo, ancho y grosor de las
--          planchas de piedra cuyo tipo de piedra es 'PIEDRA SINTERIZADA' (lajas
--          y superficies sinterizadas) y que tienen stock disponible (estado
--          'DISPONIBLE' y cantidad de planchas mayor a cero). Resulta útil para
--          el área comercial para saber qué material sinterizado hay listo para
--          vender o destinar a un proyecto.
-- TIPO:    Búsqueda por atributo en tabla relacionada (tipo_piedra) + filtro
--          compuesto (estado + stock) + JOIN subtipo.
-- REQUERIMIENTO: Requerimiento de Consulta N°5 (Tabla 3):
--          "Mostrar el código, largo, ancho y grosor de las Planchas de piedra
--          de tipo 'Sinterizado' con stock disponible mayor a cero". Tablas:
--          Material, Plancha_Piedra, Plancha_Completa. Ligado al CRUD
--          Plancha_Piedra y al proceso de inventario de la Sección 2.2.1 (3).
-- REQUIERE POBLACIÓN DE: Material, PlanchaPiedra, PlanchaCompleta. Ninguna
--          de estas tablas está poblada por 01_poblacion.sql, por lo que la
--          consulta devolverá 0 filas (solo encabezados) hasta que las llenes.
-- =====================================================================
SELECT  m.codigo,
        m.nombre,
        pc.largo,
        pc.ancho,
        pp.grosor_mm,
        pp.tipo_piedra,
        pp.color,
        pp.estado,
        pc.cantidad_planchas
FROM    dbo.Material         AS m
JOIN    dbo.PlanchaPiedra    AS pp ON pp.id_material = m.id_material
JOIN    dbo.PlanchaCompleta  AS pc ON pc.id_material = m.id_material
WHERE   pp.tipo_piedra = 'PIEDRA SINTERIZADA'
  AND   pp.estado      = 'DISPONIBLE'
  AND   pc.cantidad_planchas > 0
ORDER BY m.codigo;
GO


-- =====================================================================
-- CONSULTA 6 -- Monto total recaudado por Orden de Venta en el último trimestre
-- ---------------------------------------------------------------------
-- QUÉ HACE: Para cada orden de venta con pagos registrados dentro del último
--          trimestre (calculado dinámicamente con DATEADD respecto a la fecha
--          actual), muestra el código del proyecto, el nombre del proyecto, el
--          estado de la orden de venta, el número de pagos, el monto total
--          recaudado en soles (convirtiendo pagos en USD con el tipo de cambio de
--          la cotización del proyecto) y la fecha del último pago recibido.
--          Permite al área comercial ver los cobros consolidados del trimestre.
-- TIPO:    JOIN Avanzado Complejo (OrdenVenta -> Proyecto -> Cotizacion -> PagoVenta)
--          + Filtro por fecha con DATEADD + conversión de moneda con CASE y +
--          agregaciones COUNT / SUM / MAX.
-- REQUERIMIENTO: Requerimiento de Consulta N°6 (Tabla 3):
--          "Obtener el monto total recaudado en Pagos por cada Orden de Venta,
--          junto con el nombre del Proyecto, durante el último trimestre".
--          Tablas: Proyecto, Orden_Venta, Pago_Venta. Ligado al CORE "Pago"
--          (Tabla 2) que controla los abonos por partes de cada orden de venta.
-- NOTA: El filtro original usa GETDATE() (fecha real del servidor). Como los
--          pagos de prueba van de 2024-07 a 2026-10, si GETDATE() cae fuera
--          de ese rango la consulta devuelve 0 filas. Por eso se usan las
--          variables @fecha_hasta (fecha de corte) y @fecha_desde (3 meses
--          antes, calculado con DATEADD). Para ver datos con 01_poblacion.sql,
--          ajusta @fecha_hasta a una fecha dentro del rango de pagos
--          (por ejemplo '2026-10-31').
-- =====================================================================
DECLARE @fecha_hasta DATE = CAST(GETDATE() AS DATE);           -- fecha de corte (cámbiala a '2026-10-31' para ver datos de prueba)
DECLARE @fecha_desde DATE = DATEADD(month, -3, @fecha_hasta);  -- último trimestre respecto a @fecha_hasta

SELECT  p.codigo                                           AS codigo_proyecto,
        ISNULL(p.nombre, p.direccion_obra)                 AS nombre_proyecto,
        ov.estado                                          AS estado_orden_venta,
        COUNT(pg.id_pagoventa)                             AS numero_pagos,
        SUM(CASE WHEN pg.moneda = 'USD'
                 THEN pg.monto * c.tipo_cambio
                 ELSE pg.monto
            END)                                           AS monto_total_recaudado_soles,
        MAX(pg.fecha_pago)                                 AS fecha_ultimo_pago
FROM    dbo.OrdenVenta  AS ov
JOIN    dbo.Proyecto    AS p  ON p.id_proyecto    = ov.id_proyecto
JOIN    dbo.Cotizacion  AS c  ON c.id_cotizacion = p.id_cotizacion
JOIN    dbo.PagoVenta   AS pg ON pg.id_ordenventa = ov.id_ordenventa
WHERE   pg.fecha_pago BETWEEN @fecha_desde AND @fecha_hasta
GROUP BY p.codigo, p.nombre, p.direccion_obra, ov.estado
ORDER BY monto_total_recaudado_soles DESC;
GO


-- =====================================================================
-- CONSULTA 7 -- Proyectos cuyo costo en servicios supera el promedio general
-- ---------------------------------------------------------------------
-- QUÉ HACE: Calcula para cada proyecto el total en soles de los servicios
--          cotizados en la cotización que le dio origen (usando la vista
--          vw_DetalleCotizacion para homogeneizar PEN/USD a soles) y luego
--          lista sólo los proyectos cuyo total supera el promedio general de
--          todos los proyectos. La subconsulta escalar calcula ese promedio.
--          Es un reporte gerencial para identificar proyectos "de mayor valor".
-- TIPO:    Subconsulta Escalar (SELECT AVG(...) dentro del WHERE) + JOIN con
--          vista (vw_DetalleCotizacion) + CTE para el total por proyecto.
-- REQUERIMIENTO: Requerimiento de Consulta N°7 (Tabla 3):
--          "Listar los Proyectos cuyo costo total en servicios cotizados supera
--          el promedio general de todos los proyectos registrados". Tablas:
--          Proyecto, Cotización, Detalle_Cotización. Ligado al CORE "Proyecto"
--          (Tabla 2) que valoriza el trabajo aceptado por el cliente.
-- =====================================================================
WITH total_por_proyecto AS
(
    SELECT  p.id_proyecto,
            p.codigo        AS codigo_proyecto,
            p.nombre        AS nombre_proyecto,
            p.estado        AS estado_proyecto,
            SUM(dc.subtotal_soles) AS total_servicios_soles
    FROM    dbo.Proyecto               AS p
    JOIN    dbo.Cotizacion             AS c  ON c.id_cotizacion   = p.id_cotizacion
    JOIN    dbo.vw_DetalleCotizacion   AS dc ON dc.id_cotizacion = c.id_cotizacion
    GROUP BY p.id_proyecto, p.codigo, p.nombre, p.estado
)
SELECT  codigo_proyecto,
        nombre_proyecto,
        estado_proyecto,
        total_servicios_soles,
        (SELECT AVG(total_servicios_soles) FROM total_por_proyecto) AS promedio_general_soles
FROM    total_por_proyecto tpp
WHERE   tpp.total_servicios_soles >
        (SELECT AVG(total_servicios_soles) FROM total_por_proyecto)
ORDER BY tpp.total_servicios_soles DESC;
GO


-- =====================================================================
-- CONSULTA 8 -- Proveedores con más de 3 órdenes de compra con ingresos
-- ---------------------------------------------------------------------
-- QUÉ HACE: Identifica los proveedores que tienen más de 3 órdenes de compra con
--          al menos una nota de ingreso registrada en el almacén (es decir,
--          órdenes que efectivamente llegaron a recepción). Muestra el RUC, la
--          razón social, el número de órdenes de compra recibidas y el monto
--          total pactado en esas órdenes. Es útil para evaluar el cumplimiento
--          de proveedores internacionales.
-- TIPO:    Agrupación + HAVING (COUNT(DISTINCT) > 3) + JOIN múltiple con EXISTS
--          para verificar que la orden de compra tenga notas de ingreso.
-- REQUERIMIENTO: Requerimiento de Consulta N°8 (Tabla 3):
--          "Identificar los Proveedores que tienen más de 3 Órdenes de Compra
--          con ingresos registrados en almacén". Tablas: Proveedor,
--          Orden_Compra, Detalle_Orden_Compra, Detalle_Ingreso. Ligado al
--          CORE "Orden de Compra" y "Nota de Ingreso" (Tabla 2).
-- REQUIERE POBLACIÓN DE: Proveedor, OrdenCompra, DetalleOrdenCompra,
--          NotaIngreso. Ninguna de estas tablas está poblada por
--          01_poblacion.sql, por lo que la consulta devolverá 0 filas (solo
--          encabezados) hasta que las llenes. Necesitas al menos un proveedor
--          con más de 3 órdenes de compra que tengan nota de ingreso.
-- =====================================================================
SELECT  pr.ruc,
        pr.razon_social,
        COUNT(DISTINCT oc.id_orden_compra)                    AS ordenes_compra_recibidas,
        SUM(doc.cantidad_solicitada * doc.precio_pactado)     AS monto_total_pactado_soles
FROM    dbo.Proveedor           AS pr
JOIN    dbo.OrdenCompra          AS oc  ON oc.id_proveedor     = pr.id_proveedor
JOIN    dbo.DetalleOrdenCompra   AS doc ON doc.id_orden_compra = oc.id_orden_compra
WHERE   EXISTS (
            SELECT 1
            FROM   dbo.NotaIngreso  AS ni
            WHERE  ni.id_orden_compra = oc.id_orden_compra
         )
GROUP BY pr.ruc, pr.razon_social
HAVING  COUNT(DISTINCT oc.id_orden_compra) > 3
ORDER BY ordenes_compra_recibidas DESC,
        monto_total_pactado_soles DESC;
GO


-- =====================================================================
-- CONSULTA 9 -- Vista: pagos por destajo acumulados por operario
-- ---------------------------------------------------------------------
-- QUÉ HACE: Crea una vista (vw_PagoDestajoOperario) que resume el monto total
--          acumulado a pagar por destajo a cada operario, según las tareas que
--          tiene asignadas en las órdenes de trabajo. Para cada operario suma el
--          destajo (cantidad_ml * tarifa_ml) de las tareas terminadas o en
--          proceso, indicando además cuántas tareas tiene asignadas y en qué
--          estado están. La vista queda disponible para consultas posteriores del
--          área de planilla.
-- TIPO:    Vista (CREATE VIEW) con JOIN entre Trabajador, Operario y
--          DetalleOrdenTrabajo + agregaciones (SUM, COUNT) + filtro por estado.
-- REQUERIMIENTO: Requerimiento de Consulta N°9 (Tabla 3):
--          "Crear una Vista que resuma el total acumulado de pagos por destajo de
--          cada Operario según las tareas que tiene asignadas en las Órdenes de
--          Trabajo". Tablas: Trabajador, Operario, Detalle_Orden_Trabajo. Ligado
--          al CORE "Asignación de Trabajo (Detalle de Orden de Trabajo)".
-- REQUIERE POBLACIÓN DE: Trabajador, Operario, OrdenTrabajo,
--          DetalleOrdenTrabajo. Ninguna de estas tablas está poblada por
--          01_poblacion.sql. La VISTA se crea sin problema (no da error), pero
--          al consultarla devolverá 0 filas (solo encabezados) hasta que llenes
--          las tablas de personal y órdenes de trabajo.
-- =====================================================================
IF OBJECT_ID(N'dbo.vw_PagoDestajoOperario', N'V') IS NOT NULL
    DROP VIEW dbo.vw_PagoDestajoOperario;
GO
CREATE VIEW dbo.vw_PagoDestajoOperario AS
SELECT  o.id_trabajador,
        t.nombres + ' ' + t.apellidos                 AS operario,
        ISNULL(o.especialidad, 'Sin especialidad')   AS especialidad,
        o.tarifa_ml                                   AS tarifa_ml_base,
        COUNT(d.id_detalle_ot)                        AS tareas_asignadas,
        SUM(CASE WHEN d.estado_avance = 'TERMINADO'  THEN 1 ELSE 0 END) AS tareas_terminadas,
        SUM(CASE WHEN d.estado_avance = 'EN_PROCESO' THEN 1 ELSE 0 END) AS tareas_en_proceso,
        SUM(CASE WHEN d.estado_avance = 'PENDIENTE'  THEN 1 ELSE 0 END) AS tareas_pendientes,
        SUM(ISNULL(d.cantidad_ml, 0) * ISNULL(d.tarifa_ml, o.tarifa_ml))
                                                       AS monto_destajo_acumulado
FROM    dbo.Operario            AS o
JOIN    dbo.Trabajador          AS t  ON t.id_trabajador = o.id_trabajador
LEFT JOIN dbo.DetalleOrdenTrabajo AS d ON d.id_trabajador = o.id_trabajador
GROUP BY o.id_trabajador, t.nombres, t.apellidos, o.especialidad, o.tarifa_ml;
GO

-- Consulta de la vista creada (muestra el resultado):
SELECT  id_trabajador,
        operario,
        especialidad,
        tareas_asignadas,
        tareas_terminadas,
        tareas_en_proceso,
        tareas_pendientes,
        monto_destajo_acumulado
FROM    dbo.vw_PagoDestajoOperario
ORDER BY monto_destajo_acumulado DESC;
GO


-- =====================================================================
-- CONSULTA 10 -- Planchas completas que generaron más de 2 retazos
-- ---------------------------------------------------------------------
-- QUÉ HACE: Lista las planchas completas a partir de las cuales se han generado
--          más de 2 planchas-retazo reaprovechables. Asocia cada retazo a su
--          plancha de origen (mismo tipo_piedra y color) usando una subconsulta
--          correlacionada que cuenta cuántos retazos comparten ese origen y los
--          filtra con HAVING > 2. Es clave para analizar el aprovechamiento del
--          material y el proceso de reingreso de retazos en taller.
-- TIPO:    Subconsulta Correlacionada + GROUP BY + HAVING (COUNT > 2) + JOIN
--          entre PlanchaCompleta, PlanchaPiedra (origen) y PlanchaRetazo.
-- REQUERIMIENTO: Requerimiento de Consulta N°10 (Tabla 3):
--          "Listar las Planchas_Completas a partir de las cuales se han generado
--          más de 2 Planchas_Retazo reaprovechables". Tablas: Plancha_Completa,
--          Plancha_Retazo. Ligado al CORE "Reingreso de Retazos" (Tabla 2).
--          Nota: el modelo físico no guarda un FK explícito de retazo a plancha
--          de origen, por lo que la correlación se hace por tipo_piedra + color,
--          que es la firma de variedad que identifica el material de origen.
-- REQUIERE POBLACIÓN DE: Material, PlanchaPiedra, PlanchaCompleta,
--          PlanchaRetazo. Ninguna de estas tablas está poblada por
--          01_poblacion.sql, por lo que la consulta devolverá 0 filas (solo
--          encabezados) hasta que las llenes. Necesitas al menos una plancha
--          completa con más de 2 retazos del mismo tipo_piedra + color.
-- =====================================================================
SELECT  pc.id_material,
        m.codigo                                           AS codigo_plancha_origen,
        m.nombre                                           AS material_origen,
        pp_origen.tipo_piedra,
        pp_origen.color,
        pc.largo,
        pc.ancho,
        pc.cantidad_planchas                               AS stock_planchas_completas,
        (SELECT COUNT(*)
         FROM   dbo.PlanchaPiedra AS pp_r
         JOIN   dbo.PlanchaRetazo AS pr_r ON pr_r.id_material = pp_r.id_material
         WHERE  pp_r.tipo_piedra = pp_origen.tipo_piedra
           AND  pp_r.color       = pp_origen.color)          AS retazos_generados
FROM    dbo.PlanchaCompleta AS pc
JOIN    dbo.PlanchaPiedra   AS pp_origen ON pp_origen.id_material = pc.id_material
JOIN    dbo.Material        AS m         ON m.id_material = pc.id_material
WHERE   (SELECT COUNT(*)
        FROM   dbo.PlanchaPiedra AS pp_r
        JOIN   dbo.PlanchaRetazo AS pr_r ON pr_r.id_material = pp_r.id_material
        WHERE  pp_r.tipo_piedra = pp_origen.tipo_piedra
          AND  pp_r.color       = pp_origen.color) > 2
ORDER BY retazos_generados DESC,
        m.codigo;
GO


-- =====================================================================
-- CONSULTA 11 -- Ranking de servicios más cotizados (top por ingreso)
-- ---------------------------------------------------------------------
-- QUÉ HACE: Genera un ranking de los 10 servicios técnicos más cotizados
--          según el monto total (en soles) que aportan en los detalles de
--          cotización aprobadas o pendientes, mostrando el código y nombre del
--          servicio, cuántas líneas de cotización lo incluyen, el total de
--          cantidad cotizada y el monto acumulado en soles. Usa la función de
--          ventana ROW_NUMBER() para rankear y la vista vw_DetalleCotizacion
--          para convertir USD a PEN.
-- TIPO:    Funciones de ventana (ROW_NUMBER() OVER (ORDER BY ...)) +
--          CTE + JOIN con vista + filtro por estado de cotización + TOP.
-- REQUERIMIENTO: Ligado al CRUD "Servicio" (Tabla 1) y al proceso general de
--          "Catálogo de Labores Técnicas" (Sección 2.2.1 - 5): "Utilizar dicho
--          catálogo como base para el detalle de las cotizaciones". Apoya el
--          análisis comercial de qué labores técnicas son las más demandadas.
-- =====================================================================
WITH servicios_cotizados AS
(
    SELECT  s.id_servicio,
            s.codigo,
            s.nombre,
            COUNT(dc.id_detalle_cot)        AS lineas_cotizadas,
            SUM(dc.cantidad)                AS cantidad_total_cotizada,
            SUM(dc.subtotal_soles)         AS monto_total_soles
    FROM    dbo.Servicio             AS s
    JOIN    dbo.DetalleCotizacion    AS d  ON d.id_servicio = s.id_servicio
    JOIN    dbo.vw_DetalleCotizacion AS dc ON dc.id_detalle_cot = d.id_detalle_cot
    JOIN    dbo.Cotizacion           AS c  ON c.id_cotizacion = d.id_cotizacion
    WHERE   c.estado IN ('APROBADA','PENDIENTE')
    GROUP BY s.id_servicio, s.codigo, s.nombre
),
ranking AS
(
    SELECT  *,
            ROW_NUMBER() OVER (ORDER BY monto_total_soles DESC) AS posicion
    FROM    servicios_cotizados
)
SELECT  posicion,
        codigo,
        nombre,
        lineas_cotizadas,
        cantidad_total_cotizada,
        monto_total_soles
FROM    ranking
WHERE   posicion <= 10
ORDER BY posicion;
GO


-- =====================================================================
-- CONSULTA 12 -- Saldo pendiente por orden de venta (contrato)
-- ---------------------------------------------------------------------
-- QUÉ HACE: Para cada cotización convertida en proyecto y orden de venta, muestra
--          el resumen del contrato: subtotal en soles, descuento, total contratado,
--          adelanto pactado (50%-70%), monto pagado a la fecha y saldo pendiente.
--          Se apoya en la vista del sistema vw_Contrato_Resumen y filtra sólo las
--          cotizaciones en estado 'APROBADA' que tienen orden de venta vigente.
--          Permite al área de cobranzas controlar los saldos por cobrar.
-- TIPO:    JOIN con vista (vw_Contrato_Resumen) + JOIN con OrdenVenta + filtro
--          por estado + columna calculada (porcentaje de avance de pago).
-- REQUERIMIENTO: Ligado al CORE "Pago" (Tabla 2) y al proceso general de "Pago"
--          (Sección 2.2.1 - 1): "Registrar los pagos por partes (adelanto del
--          50%-70% para iniciar el corte del material y saldo final tras la
--          conformidad del cliente) asociados a una Orden de Venta vigente".
-- =====================================================================
SELECT  cr.id_cotizacion,
        cr.codigo                    AS codigo_cotizacion,
        cr.subtotal_soles,
        cr.descuento_soles,
        cr.total_soles,
        cr.adelanto_pactado_soles,
        cr.pagado_soles,
        cr.saldo_soles,
        ov.id_ordenventa,
        ov.estado                    AS estado_orden_venta,
        CASE
            WHEN cr.total_soles = 0 THEN 0
            ELSE CAST(cr.pagado_soles * 100.0 / cr.total_soles AS DECIMAL(5,2))
        END                          AS porcentaje_pagado
FROM    dbo.vw_Contrato_Resumen AS cr
JOIN    dbo.Proyecto            AS p  ON p.id_cotizacion = cr.id_cotizacion
JOIN    dbo.OrdenVenta          AS ov ON ov.id_proyecto  = p.id_proyecto
WHERE   cr.saldo_soles > 0
  AND   ov.estado <> 'ANULADA'
ORDER BY cr.saldo_soles DESC;
GO


-- =====================================================================
-- CONSULTA 13 -- Operarios sin tareas asignadas en órdenes activas
-- ---------------------------------------------------------------------
-- QUÉ HACE: Identifica a los operarios que actualmente NO tienen tareas
--          asignadas en órdenes de trabajo en ejecución (PENDIENTE o EN_PROCESO),
--          es decir, personal de taller disponible para ser asignado a nuevos
--          trabajos. Usa un LEFT JOIN con un filtro adicional en el ON (sólo
--          tareas de órdenes activas) y la condición IS NULL en el WHERE para
--          quedarse con los operarios sin coincidencias. Incluye su especialidad
--          y tarifa para facilitar la asignación.
-- TIPO:    LEFT JOIN con filtro en la cláusula ON + IS NULL (anti-join) +
--          subconsulta en el ON para traer sólo tareas de órdenes activas.
-- REQUERIMIENTO: Ligado al CORE "Asignación de Trabajo (Detalle de Orden de
--          Trabajo)" (Tabla 2) y al proceso general de "Administración de
--          Personal y Asignación de Trabajos" (Sección 2.2.1 - 4): "Asignar
--          operarios a las tareas de cada orden de trabajo y calcular su
--          remuneración por destajo". Apoya la planificación de la mano de
--          obra en taller y campo.
-- REQUIERE POBLACIÓN DE: Trabajador, Operario, OrdenTrabajo,
--          DetalleOrdenTrabajo. Ninguna de estas tablas está poblada por
--          01_poblacion.sql, por lo que la consulta devolverá 0 filas (solo
--          encabezados) hasta que las llenes. Con que registres operarios sin
--          tareas asignadas verás filas (es un anti-join).
-- =====================================================================
SELECT  o.id_trabajador,
        t.nombres + ' ' + t.apellidos                 AS operario,
        ISNULL(o.especialidad, 'Sin especialidad')    AS especialidad,
        o.tarifa_ml                                   AS tarifa_ml
FROM    dbo.Operario   AS o
JOIN    dbo.Trabajador AS t  ON t.id_trabajador = o.id_trabajador
LEFT JOIN dbo.DetalleOrdenTrabajo AS dot
        ON  dot.id_trabajador = o.id_trabajador
        AND EXISTS (
                SELECT 1
                FROM   dbo.OrdenTrabajo AS ot
                WHERE  ot.id_orden_trabajo = dot.id_orden_trabajo
                  AND  ot.estado_ejecucion IN ('PENDIENTE','EN_PROCESO')
            )
WHERE   dot.id_detalle_ot IS NULL
ORDER BY t.apellidos, t.nombres;
GO


-- =====================================================================
-- CONSULTA 14 -- Stock vs consumo: insumos con stock por debajo del consumo
--          acumulado del último mes (riesgo de desabastecimiento)
-- ---------------------------------------------------------------------
-- QUÉ HACE: Para cada insumo (resinas, discos de corte, pegamentos, selladores)
--          compara el stock actual con la cantidad total consumida en salidas de
--          material durante los últimos 30 días, e indica cuántos días de stock
--          quedan si el ritmo de consumo se mantiene. Marca los insumos con menos
--          de 15 días de stock como "REPOSICIÓN URGENTE" para alertar al área de
--          abastecimiento. Es un reporte de control de inventario.
-- TIPO:    LEFT JOIN con agregación en subconsulta (consumo 30 días) +
--          CASE para clasificar el nivel de alerta + expresión DATEDIFF.
-- REQUERIMIENTO: Ligado al proceso general de "Control de Inventario y
--          Almacenamiento por Caballetes" (Sección 2.2.1 - 3) y al CORE
--          "Consumo de Material" (Tabla 2): "registrar uno o varios consumos de
--          Material (...) por cada tarea de la Orden de Trabajo, guardando fecha
--          y cantidad usada, y actualizando el stock disponible". Apoya la
--          decisión de cuándo emitir nuevas órdenes de compra.
-- REQUIERE POBLACIÓN DE: Material, Insumo, AsignacionUbicacion,
--          SalidaMaterial. Ninguna de estas tablas está poblada por
--          01_poblacion.sql, por lo que la consulta devolverá 0 filas (solo
--          encabezados) hasta que las llenes. La fecha de corte del consumo
--          usa @fecha_corte (por defecto GETDATE()); ajústala al rango de tus
--          salidas de material si no cae en él.
-- =====================================================================
DECLARE @fecha_corte DATE = CAST(GETDATE() AS DATE);  -- cámbiala a la fecha de tus salidas de material

WITH consumo_30d AS
(
    SELECT  au.id_material,
            SUM(sm.cantidad_salida) AS cantidad_consumida_30d
    FROM    dbo.SalidaMaterial      AS sm
    JOIN    dbo.AsignacionUbicacion AS au ON au.id_asignacion = sm.id_asignacion
    WHERE   sm.fecha_salida >= DATEADD(day, -30, @fecha_corte)
      AND   sm.fecha_salida <= @fecha_corte
    GROUP BY au.id_material
)
SELECT  m.codigo,
        m.nombre,
        i.stock_actual,
        i.unidad_medida,
        ISNULL(c.cantidad_consumida_30d, 0)      AS consumo_30_dias,
        CASE
            WHEN ISNULL(c.cantidad_consumida_30d, 0) = 0 THEN NULL
            ELSE CAST(i.stock_actual / (c.cantidad_consumida_30d / 30.0) AS DECIMAL(6,1))
        END                          AS dias_stock_restantes,
        CASE
            WHEN ISNULL(c.cantidad_consumida_30d, 0) = 0 THEN 'SIN CONSUMO'
            WHEN i.stock_actual / (c.cantidad_consumida_30d / 30.0) < 15
                THEN 'REPOSICIÓN URGENTE'
            ELSE 'STOCK SUFICIENTE'
        END                          AS estado_abastecimiento
FROM    dbo.Insumo   AS i
JOIN    dbo.Material AS m ON m.id_material = i.id_material
LEFT JOIN consumo_30d AS c ON c.id_material = i.id_material
ORDER BY dias_stock_restantes ASC;
GO


-- =====================================================================
-- CONSULTA 15 -- Reporte de ventas mensuales por tipo de cliente
-- ---------------------------------------------------------------------
-- QUÉ HACE: Construye un reporte de ventas por mes y por tipo de cliente
--          (Natural / Jurídico), mostrando la cantidad de órdenes de venta
--          cerradas, el monto total recaudado en soles (convirtiendo USD con el
--          tipo de cambio de cada cotización) y el ticket promedio. Agrupa por
--          tipo de cliente (Natural / Jurídico), año y mes. Sirve para analizar
--          la estacionalidad de las ventas y el peso de cada segmento de cliente
--          en los ingresos.
-- TIPO:    CTE + GROUP BY compuesto (tipo_cliente, año, mes) + conversión de
--          moneda con CASE + agregaciones (COUNT DISTINCT, SUM, AVG) sobre
--          múltiples JOIN.
-- REQUERIMIENTO: Ligado al proceso general "Proceso Comercial: Preproyectos,
--          Cotizaciones y Ventas" (Sección 2.2.1 - 1) y al objetivo específico del
--          proyecto: "Generar reportes o consultas que permitan obtener
--          información relevante para apoyar la gestión de Piedras Castillo".
--          Responde directamente al problema central de "dificultades para
--          analizar las ventas y el movimiento de los productos" (Sección 2.1).
-- NOTA: El requerimiento del reporte es sobre órdenes "cerradas". En
--          01_poblacion.sql todas las órdenes de venta están en estado
--          'ABIERTA', por eso la consulta devuelve 0 filas con el valor por
--          defecto (@estado_orden = 'CERRADA'). Cambia la variable a 'ABIERTA'
--          (o a NULL para incluir todos los estados) si quieres ver resultados
--          con la data actual.
-- =====================================================================
DECLARE @estado_orden VARCHAR(15) = 'CERRADA';  -- cambiar a 'ABIERTA' para ver datos con 01_poblacion.sql

WITH ventas_base AS
(
    SELECT  CASE
                WHEN cn.id_cliente IS NOT NULL THEN 'NATURAL'
                ELSE 'JURIDICO'
            END                                                AS tipo_cliente,
            YEAR(ov.fecha_venta)                               AS anio,
            MONTH(ov.fecha_venta)                              AS mes,
            ov.id_ordenventa,
            SUM(CASE WHEN pg.moneda = 'USD'
                     THEN pg.monto * c.tipo_cambio
                     ELSE pg.monto
                END)                                           AS monto_soles
    FROM    dbo.OrdenVenta      AS ov
    JOIN    dbo.Proyecto        AS p  ON p.id_proyecto    = ov.id_proyecto
    JOIN    dbo.Cotizacion      AS c  ON c.id_cotizacion  = p.id_cotizacion
    JOIN    dbo.Preproyecto     AS pp ON pp.id_preproyecto = c.id_preproyecto
    JOIN    dbo.Cliente         AS cl ON cl.id_cliente     = pp.id_cliente
    LEFT JOIN dbo.ClienteNatural  AS cn ON cn.id_cliente = cl.id_cliente
    LEFT JOIN dbo.ClienteJuridico AS cj ON cj.id_cliente = cl.id_cliente
    JOIN    dbo.PagoVenta       AS pg ON pg.id_ordenventa = ov.id_ordenventa
    WHERE   (@estado_orden IS NULL OR ov.estado = @estado_orden)
    GROUP BY cn.id_cliente,
            YEAR(ov.fecha_venta),
            MONTH(ov.fecha_venta),
            ov.id_ordenventa
)
SELECT  tipo_cliente,
        anio,
        mes,
        COUNT(DISTINCT id_ordenventa)                  AS ordenes_cerradas,
        SUM(monto_soles)                               AS monto_total_soles,
        CAST(SUM(monto_soles) / COUNT(DISTINCT id_ordenventa) AS DECIMAL(12,2))
                                                       AS ticket_promedio_soles
FROM    ventas_base
GROUP BY tipo_cliente, anio, mes
ORDER BY anio, mes, tipo_cliente;
GO


-- =====================================================================
-- FIN DEL ARCHIVO DE CONSULTAS AVANZADAS
-- ---------------------------------------------------------------------
-- Resumen de cobertura de requerimientos del proyecto (Tabla 3):
--   Consulta  1 -> Requerimiento de Consulta N°1 (clientes con cotizaciones pendientes)
--   Consulta  2 -> Requerimiento de Consulta N°2 (trabajador-operario)
--   Consulta  3 -> Requerimiento de Consulta N°3 (planchas por caballete)
--   Consulta  4 -> Requerimiento de Consulta N°4 (notas de ingreso por rango de fechas)
--   Consulta  5 -> Requerimiento de Consulta N°5 (planchas sinterizadas disponibles)
--   Consulta  6 -> Requerimiento de Consulta N°6 (recaudación por orden de venta / trimestre)
--   Consulta  7 -> Requerimiento de Consulta N°7 (proyectos sobre el promedio)
--   Consulta  8 -> Requerimiento de Consulta N°8 (proveedores con >3 órdenes con ingresos)
--   Consulta  9 -> Requerimiento de Consulta N°9 (vista pago destajo por operario)
--   Consulta 10 -> Requerimiento de Consulta N°10 (planchas completas con >2 retazos)
--   Consultas 11-15 -> ampliaciones sobre COREs y procesos generales (Sección 2.2.1)
--
-- RESULTADO ESPERADO con la data de 01_poblacion.sql (solo proceso comercial):
--   Devuelven filas tal cual:      Consultas 7, 11, 12
--   Devuelven filas cambiando la variable de filtro por defecto:
--       Consulta 1  -> cambiar @estado_cotizacion a 'APROBADA'
--       Consulta 6  -> ajustar @fecha_hasta al rango de pagos (p.ej. '2026-10-31')
--       Consulta 15 -> cambiar @estado_orden a 'ABIERTA'
--   Devuelven 0 filas hasta poblar tablas de abastecimiento / inventario / personal:
--       Consultas 2, 3, 4, 5, 8, 9, 10, 13, 14
-- =====================================================================
