-- =====================================================================
-- Piedras Castillo: diseño físico SQL Server 2025 (generado desde spec.py)
-- Convenciones: tablas PascalCase, columnas snake_case, PK_/FK_/UQ_/CK_/DF_/IX_ prefijos.
-- Montos en DECIMAL(12,2); cantidades DECIMAL(10,2); dni/ruc como texto de longitud fija.
-- =====================================================================
IF DB_ID(N'PiedrasCastillo') IS NULL CREATE DATABASE PiedrasCastillo;
GO
USE PiedrasCastillo;
GO

CREATE TABLE dbo.Cliente (
    id_cliente INT IDENTITY(1,1) NOT NULL,
    direccion NVARCHAR(200) NULL,
    email VARCHAR(120) NULL,
    telefono VARCHAR(15) NULL,
    CONSTRAINT PK_Cliente PRIMARY KEY CLUSTERED (id_cliente)
);
GO

CREATE TABLE dbo.ClienteNatural (
    id_cliente INT NOT NULL,
    dni CHAR(8) NULL,
    tratamiento NVARCHAR(10) NULL,
    nombres NVARCHAR(100) NOT NULL,
    apellidos NVARCHAR(100) NOT NULL,
    CONSTRAINT PK_ClienteNatural PRIMARY KEY CLUSTERED (id_cliente),
    CONSTRAINT FK_ClienteNatural_Cliente_id_cliente FOREIGN KEY (id_cliente) REFERENCES dbo.Cliente (id_cliente),
    CONSTRAINT CK_ClienteNatural_dni CHECK (LEN(dni) = 8 AND dni NOT LIKE '%[^0-9]%')
);
GO

CREATE TABLE dbo.ClienteJuridico (
    id_cliente INT NOT NULL,
    ruc CHAR(11) NOT NULL,
    razon_social NVARCHAR(150) NOT NULL,
    representante_legal NVARCHAR(150) NULL,
    CONSTRAINT PK_ClienteJuridico PRIMARY KEY CLUSTERED (id_cliente),
    CONSTRAINT FK_ClienteJuridico_Cliente_id_cliente FOREIGN KEY (id_cliente) REFERENCES dbo.Cliente (id_cliente),
    CONSTRAINT UQ_ClienteJuridico_ruc UNIQUE (ruc),
    CONSTRAINT CK_ClienteJuridico_ruc CHECK (LEN(ruc) = 11 AND ruc NOT LIKE '%[^0-9]%' AND ruc LIKE '[12]%')
);
GO

CREATE TABLE dbo.Preproyecto (
    id_preproyecto INT IDENTITY(1,1) NOT NULL,
    codigo VARCHAR(20) NOT NULL,
    descripcion NVARCHAR(300) NULL,
    medidas_estimadas NVARCHAR(100) NULL,
    fecha_solicitud DATE NOT NULL,
    estado VARCHAR(15) NOT NULL,
    id_cliente INT NOT NULL,
    CONSTRAINT PK_Preproyecto PRIMARY KEY CLUSTERED (id_preproyecto),
    CONSTRAINT FK_Preproyecto_Cliente_id_cliente FOREIGN KEY (id_cliente) REFERENCES dbo.Cliente (id_cliente),
    CONSTRAINT UQ_Preproyecto_codigo UNIQUE (codigo),
    CONSTRAINT CK_Preproyecto_estado CHECK (estado IN ('REGISTRADO','COTIZADO','DESCARTADO'))
);
GO

CREATE TABLE dbo.Servicio (
    id_servicio INT IDENTITY(1,1) NOT NULL,
    codigo VARCHAR(20) NOT NULL,
    nombre NVARCHAR(150) NOT NULL,
    precio_referencial DECIMAL(12,2) NULL,
    unidad_medida VARCHAR(10) NOT NULL,
    moneda_referencial CHAR(3) NOT NULL CONSTRAINT DF_Servicio_moneda_referencial DEFAULT ('PEN'),
    CONSTRAINT PK_Servicio PRIMARY KEY CLUSTERED (id_servicio),
    CONSTRAINT UQ_Servicio_codigo UNIQUE (codigo),
    CONSTRAINT CK_Servicio_precio_referencial CHECK (precio_referencial IS NULL OR precio_referencial >= 0),
    CONSTRAINT CK_Servicio_unidad_medida CHECK (unidad_medida IN ('ML','UNIDAD','M2')),
    CONSTRAINT CK_Servicio_moneda_referencial CHECK (moneda_referencial IN ('PEN','USD'))
);
GO

CREATE TABLE dbo.Variedad (
    id_variedad INT IDENTITY(1,1) NOT NULL,
    tipo_piedra VARCHAR(40) NOT NULL,
    color NVARCHAR(80) NOT NULL,
    CONSTRAINT PK_Variedad PRIMARY KEY CLUSTERED (id_variedad),
    CONSTRAINT UQ_Variedad_tipo_piedra_color UNIQUE (tipo_piedra, color),
    CONSTRAINT CK_Variedad_tipo_piedra CHECK (tipo_piedra IN ('CUARZO','GRANITO','PIEDRA SINTERIZADA','MARMOL'))
);
GO

CREATE TABLE dbo.Cotizacion (
    id_cotizacion INT IDENTITY(1,1) NOT NULL,
    codigo VARCHAR(10) NOT NULL,
    fecha_cotizacion DATE NOT NULL,
    validez_dias INT NULL,
    estado VARCHAR(15) NOT NULL,
    id_preproyecto INT NULL,
    tipo_cambio DECIMAL(6,4) NULL,
    descuento DECIMAL(12,2) NOT NULL CONSTRAINT DF_Cotizacion_descuento DEFAULT (0),
    porcentaje_adelanto DECIMAL(5,2) NOT NULL CONSTRAINT DF_Cotizacion_porcentaje_adelanto DEFAULT (70),
    CONSTRAINT PK_Cotizacion PRIMARY KEY CLUSTERED (id_cotizacion),
    CONSTRAINT FK_Cotizacion_Preproyecto_id_preproyecto FOREIGN KEY (id_preproyecto) REFERENCES dbo.Preproyecto (id_preproyecto),
    CONSTRAINT UQ_Cotizacion_codigo UNIQUE (codigo),
    CONSTRAINT CK_Cotizacion_codigo CHECK (codigo LIKE '[0-9][0-9][0-9][0-9]-20[0-9][0-9]'),
    CONSTRAINT CK_Cotizacion_validez_dias CHECK (validez_dias IS NULL OR validez_dias > 0),
    CONSTRAINT CK_Cotizacion_estado CHECK (estado IN ('PENDIENTE','APROBADA','RECHAZADA','VENCIDA')),
    CONSTRAINT CK_Cotizacion_tipo_cambio CHECK (tipo_cambio IS NULL OR tipo_cambio > 0),
    CONSTRAINT CK_Cotizacion_descuento CHECK (descuento >= 0),
    CONSTRAINT CK_Cotizacion_porcentaje_adelanto CHECK (porcentaje_adelanto BETWEEN 0 AND 100)
);
GO

CREATE TABLE dbo.DetalleCotizacion (
    id_detalle_cot INT IDENTITY(1,1) NOT NULL,
    id_cotizacion INT NOT NULL,
    linea TINYINT NOT NULL,
    id_servicio INT NOT NULL,
    id_variedad INT NULL,
    cantidad DECIMAL(10,2) NOT NULL,
    moneda CHAR(3) NOT NULL CONSTRAINT DF_DetalleCotizacion_moneda DEFAULT ('PEN'),
    precio_aplicado DECIMAL(12,2) NOT NULL,
    CONSTRAINT PK_DetalleCotizacion PRIMARY KEY CLUSTERED (id_detalle_cot),
    CONSTRAINT FK_DetalleCotizacion_Cotizacion_id_cotizacion FOREIGN KEY (id_cotizacion) REFERENCES dbo.Cotizacion (id_cotizacion),
    CONSTRAINT FK_DetalleCotizacion_Servicio_id_servicio FOREIGN KEY (id_servicio) REFERENCES dbo.Servicio (id_servicio),
    CONSTRAINT FK_DetalleCotizacion_Variedad_id_variedad FOREIGN KEY (id_variedad) REFERENCES dbo.Variedad (id_variedad),
    CONSTRAINT UQ_DetalleCotizacion_cotizacion_linea UNIQUE (id_cotizacion, linea),
    CONSTRAINT CK_DetalleCotizacion_linea CHECK (linea > 0),
    CONSTRAINT CK_DetalleCotizacion_cantidad CHECK (cantidad > 0),
    CONSTRAINT CK_DetalleCotizacion_moneda CHECK (moneda IN ('PEN','USD')),
    CONSTRAINT CK_DetalleCotizacion_precio_aplicado CHECK (precio_aplicado >= 0)
);
GO

CREATE TABLE dbo.Proyecto (
    id_proyecto INT IDENTITY(1,1) NOT NULL,
    codigo VARCHAR(10) NOT NULL,
    nombre NVARCHAR(150) NULL,
    direccion_obra NVARCHAR(200) NOT NULL,
    fecha_aprobacion DATE NULL,
    presupuesto_total DECIMAL(12,2) NULL,
    estado VARCHAR(15) NOT NULL,
    id_cotizacion INT NOT NULL,
    CONSTRAINT PK_Proyecto PRIMARY KEY CLUSTERED (id_proyecto),
    CONSTRAINT FK_Proyecto_Cotizacion_id_cotizacion FOREIGN KEY (id_cotizacion) REFERENCES dbo.Cotizacion (id_cotizacion),
    CONSTRAINT UQ_Proyecto_codigo UNIQUE (codigo),
    CONSTRAINT UQ_Proyecto_id_cotizacion UNIQUE (id_cotizacion),
    CONSTRAINT CK_Proyecto_presupuesto_total CHECK (presupuesto_total IS NULL OR presupuesto_total >= 0),
    CONSTRAINT CK_Proyecto_estado CHECK (estado IN ('ACTIVO','CERRADO','CANCELADO'))
);
GO

CREATE TABLE dbo.Trabajador (
    id_trabajador INT IDENTITY(1,1) NOT NULL,
    num_doc VARCHAR(12) NOT NULL,
    nombres NVARCHAR(100) NOT NULL,
    apellidos NVARCHAR(100) NOT NULL,
    fecha_ingreso DATE NULL,
    telefono VARCHAR(15) NULL,
    email VARCHAR(120) NULL,
    CONSTRAINT PK_Trabajador PRIMARY KEY CLUSTERED (id_trabajador),
    CONSTRAINT UQ_Trabajador_num_doc UNIQUE (num_doc)
);
GO

CREATE TABLE dbo.Empleado (
    id_trabajador INT NOT NULL,
    cargo NVARCHAR(60) NOT NULL,
    sueldo_mensual DECIMAL(10,2) NULL,
    CONSTRAINT PK_Empleado PRIMARY KEY CLUSTERED (id_trabajador),
    CONSTRAINT FK_Empleado_Trabajador_id_trabajador FOREIGN KEY (id_trabajador) REFERENCES dbo.Trabajador (id_trabajador),
    CONSTRAINT CK_Empleado_sueldo_mensual CHECK (sueldo_mensual IS NULL OR sueldo_mensual >= 0)
);
GO

CREATE TABLE dbo.Vendedor (
    id_vendedor INT IDENTITY(1,1) NOT NULL,
    nombres NVARCHAR(100) NOT NULL,
    apellidos NVARCHAR(100) NOT NULL,
    dni CHAR(8) NULL,
    CONSTRAINT PK_Vendedor PRIMARY KEY CLUSTERED (id_vendedor),
    CONSTRAINT CK_Vendedor_dni CHECK (LEN(dni) = 8 AND dni NOT LIKE '%[^0-9]%')
);
GO

CREATE TABLE dbo.OrdenVenta (
    id_ordenventa INT IDENTITY(1,1) NOT NULL,
    fecha_venta DATE NOT NULL,
    fecha_cierre DATE NULL,
    estado VARCHAR(15) NOT NULL,
    id_proyecto INT NOT NULL,
    id_vendedor INT NULL,
    CONSTRAINT PK_OrdenVenta PRIMARY KEY CLUSTERED (id_ordenventa),
    CONSTRAINT FK_OrdenVenta_Proyecto_id_proyecto FOREIGN KEY (id_proyecto) REFERENCES dbo.Proyecto (id_proyecto),
    CONSTRAINT FK_OrdenVenta_Vendedor_id_vendedor FOREIGN KEY (id_vendedor) REFERENCES dbo.Vendedor (id_vendedor),
    CONSTRAINT UQ_OrdenVenta_id_proyecto UNIQUE (id_proyecto),
    CONSTRAINT CK_OrdenVenta_estado CHECK (estado IN ('ABIERTA','CERRADA','ANULADA'))
);
GO

CREATE TABLE dbo.PagoVenta (
    id_pagoventa INT IDENTITY(1,1) NOT NULL,
    id_ordenventa INT NOT NULL,
    numero_pago TINYINT NOT NULL,
    monto DECIMAL(12,2) NOT NULL,
    moneda CHAR(3) NOT NULL CONSTRAINT DF_PagoVenta_moneda DEFAULT ('PEN'),
    metodo VARCHAR(15) NOT NULL,
    concepto NVARCHAR(100) NULL,
    fecha_pago DATE NOT NULL,
    CONSTRAINT PK_PagoVenta PRIMARY KEY CLUSTERED (id_pagoventa),
    CONSTRAINT FK_PagoVenta_OrdenVenta_id_ordenventa FOREIGN KEY (id_ordenventa) REFERENCES dbo.OrdenVenta (id_ordenventa),
    CONSTRAINT UQ_PagoVenta_venta_numero UNIQUE (id_ordenventa, numero_pago),
    CONSTRAINT CK_PagoVenta_numero_pago CHECK (numero_pago > 0),
    CONSTRAINT CK_PagoVenta_monto CHECK (monto > 0),
    CONSTRAINT CK_PagoVenta_moneda CHECK (moneda IN ('PEN','USD')),
    CONSTRAINT CK_PagoVenta_metodo CHECK (metodo IN ('EFECTIVO','TRANSFERENCIA','YAPE','TARJETA','DEPOSITO'))
);
GO

CREATE TABLE dbo.Comprobante (
    id_comprobante INT IDENTITY(1,1) NOT NULL,
    id_pagoventa INT NOT NULL,
    tipo_comprobante VARCHAR(10) NOT NULL,
    num_recibo VARCHAR(20) NOT NULL,
    CONSTRAINT PK_Comprobante PRIMARY KEY CLUSTERED (id_comprobante),
    CONSTRAINT FK_Comprobante_PagoVenta_id_pagoventa FOREIGN KEY (id_pagoventa) REFERENCES dbo.PagoVenta (id_pagoventa),
    CONSTRAINT UQ_Comprobante_id_pagoventa UNIQUE (id_pagoventa),
    CONSTRAINT UQ_Comprobante_num_recibo UNIQUE (num_recibo),
    CONSTRAINT CK_Comprobante_tipo_comprobante CHECK (tipo_comprobante IN ('BOLETA','FACTURA'))
);
GO

CREATE TABLE dbo.OrdenTrabajo (
    id_orden_trabajo INT IDENTITY(1,1) NOT NULL,
    codigo_ot VARCHAR(20) NOT NULL,
    fecha_inicio_real DATE NULL,
    fecha_final_estimada DATE NULL,
    estado_ejecucion VARCHAR(15) NOT NULL,
    id_proyecto INT NOT NULL,
    CONSTRAINT PK_OrdenTrabajo PRIMARY KEY CLUSTERED (id_orden_trabajo),
    CONSTRAINT FK_OrdenTrabajo_Proyecto_id_proyecto FOREIGN KEY (id_proyecto) REFERENCES dbo.Proyecto (id_proyecto),
    CONSTRAINT UQ_OrdenTrabajo_codigo_ot UNIQUE (codigo_ot),
    CONSTRAINT CK_OrdenTrabajo_fecha_final_estimada CHECK (fecha_final_estimada IS NULL OR fecha_inicio_real IS NULL OR fecha_final_estimada >= fecha_inicio_real),
    CONSTRAINT CK_OrdenTrabajo_estado_ejecucion CHECK (estado_ejecucion IN ('PENDIENTE','EN_PROCESO','TERMINADA'))
);
GO

CREATE TABLE dbo.Operario (
    id_trabajador INT NOT NULL,
    especialidad NVARCHAR(60) NULL,
    tarifa_ml DECIMAL(10,2) NULL,
    CONSTRAINT PK_Operario PRIMARY KEY CLUSTERED (id_trabajador),
    CONSTRAINT FK_Operario_Trabajador_id_trabajador FOREIGN KEY (id_trabajador) REFERENCES dbo.Trabajador (id_trabajador),
    CONSTRAINT CK_Operario_tarifa_ml CHECK (tarifa_ml IS NULL OR tarifa_ml >= 0)
);
GO

CREATE TABLE dbo.DetalleOrdenTrabajo (
    id_detalle_ot INT IDENTITY(1,1) NOT NULL,
    id_orden_trabajo INT NOT NULL,
    id_trabajador INT NOT NULL,
    tarea NVARCHAR(200) NOT NULL,
    cantidad_ml DECIMAL(10,2) NULL,
    tarifa_ml DECIMAL(10,2) NULL,
    estado_avance VARCHAR(15) NOT NULL,
    fecha_inicio DATE NULL,
    fecha_fin DATE NULL,
    CONSTRAINT PK_DetalleOrdenTrabajo PRIMARY KEY CLUSTERED (id_detalle_ot),
    CONSTRAINT FK_DetalleOrdenTrabajo_OrdenTrabajo_id_orden_trabajo FOREIGN KEY (id_orden_trabajo) REFERENCES dbo.OrdenTrabajo (id_orden_trabajo),
    CONSTRAINT FK_DetalleOrdenTrabajo_Operario_id_trabajador FOREIGN KEY (id_trabajador) REFERENCES dbo.Operario (id_trabajador),
    CONSTRAINT CK_DetalleOrdenTrabajo_cantidad_ml CHECK (cantidad_ml IS NULL OR cantidad_ml >= 0),
    CONSTRAINT CK_DetalleOrdenTrabajo_tarifa_ml CHECK (tarifa_ml IS NULL OR tarifa_ml >= 0),
    CONSTRAINT CK_DetalleOrdenTrabajo_estado_avance CHECK (estado_avance IN ('PENDIENTE','EN_PROCESO','TERMINADO')),
    CONSTRAINT CK_DetalleOrdenTrabajo_fecha_fin CHECK (fecha_fin IS NULL OR fecha_inicio IS NULL OR fecha_fin >= fecha_inicio)
);
GO

CREATE TABLE dbo.Material (
    id_material INT IDENTITY(1,1) NOT NULL,
    codigo VARCHAR(20) NOT NULL,
    nombre NVARCHAR(100) NOT NULL,
    CONSTRAINT PK_Material PRIMARY KEY CLUSTERED (id_material),
    CONSTRAINT UQ_Material_codigo UNIQUE (codigo)
);
GO

CREATE TABLE dbo.PlanchaPiedra (
    id_material INT NOT NULL,
    grosor_mm DECIMAL(5,1) NULL,
    tipo_piedra VARCHAR(40) NULL,
    color NVARCHAR(80) NULL,
    estado VARCHAR(15) NULL,
    CONSTRAINT PK_PlanchaPiedra PRIMARY KEY CLUSTERED (id_material),
    CONSTRAINT FK_PlanchaPiedra_Material_id_material FOREIGN KEY (id_material) REFERENCES dbo.Material (id_material),
    CONSTRAINT CK_PlanchaPiedra_grosor_mm CHECK (grosor_mm IS NULL OR grosor_mm > 0),
    CONSTRAINT CK_PlanchaPiedra_estado CHECK (estado IS NULL OR estado IN ('DISPONIBLE','RESERVADO','AGOTADO'))
);
GO

CREATE TABLE dbo.PlanchaCompleta (
    id_material INT NOT NULL,
    largo DECIMAL(8,2) NULL,
    ancho DECIMAL(8,2) NULL,
    cantidad_planchas INT NOT NULL,
    CONSTRAINT PK_PlanchaCompleta PRIMARY KEY CLUSTERED (id_material),
    CONSTRAINT FK_PlanchaCompleta_PlanchaPiedra_id_material FOREIGN KEY (id_material) REFERENCES dbo.PlanchaPiedra (id_material),
    CONSTRAINT CK_PlanchaCompleta_largo CHECK (largo IS NULL OR largo > 0),
    CONSTRAINT CK_PlanchaCompleta_ancho CHECK (ancho IS NULL OR ancho > 0),
    CONSTRAINT CK_PlanchaCompleta_cantidad_planchas CHECK (cantidad_planchas >= 0)
);
GO

CREATE TABLE dbo.PlanchaRetazo (
    id_material INT NOT NULL,
    cod_retazo VARCHAR(20) NOT NULL,
    area_m2 DECIMAL(8,2) NOT NULL,
    fecha_generacion DATE NOT NULL,
    CONSTRAINT PK_PlanchaRetazo PRIMARY KEY CLUSTERED (id_material),
    CONSTRAINT FK_PlanchaRetazo_PlanchaPiedra_id_material FOREIGN KEY (id_material) REFERENCES dbo.PlanchaPiedra (id_material),
    CONSTRAINT UQ_PlanchaRetazo_cod_retazo UNIQUE (cod_retazo),
    CONSTRAINT CK_PlanchaRetazo_area_m2 CHECK (area_m2 > 0)
);
GO

CREATE TABLE dbo.Insumo (
    id_material INT NOT NULL,
    stock_actual DECIMAL(10,2) NOT NULL,
    unidad_medida VARCHAR(10) NOT NULL,
    CONSTRAINT PK_Insumo PRIMARY KEY CLUSTERED (id_material),
    CONSTRAINT FK_Insumo_Material_id_material FOREIGN KEY (id_material) REFERENCES dbo.Material (id_material),
    CONSTRAINT CK_Insumo_stock_actual CHECK (stock_actual >= 0)
);
GO

CREATE TABLE dbo.Caballete (
    id_caballete INT IDENTITY(1,1) NOT NULL,
    codigo VARCHAR(20) NOT NULL,
    CONSTRAINT PK_Caballete PRIMARY KEY CLUSTERED (id_caballete),
    CONSTRAINT UQ_Caballete_codigo UNIQUE (codigo)
);
GO

CREATE TABLE dbo.AsignacionUbicacion (
    id_asignacion INT IDENTITY(1,1) NOT NULL,
    id_caballete INT NOT NULL,
    id_material INT NOT NULL,
    cantidad_ubicada DECIMAL(10,2) NOT NULL,
    fecha_asignacion DATE NOT NULL,
    CONSTRAINT PK_AsignacionUbicacion PRIMARY KEY CLUSTERED (id_asignacion),
    CONSTRAINT FK_AsignacionUbicacion_Caballete_id_caballete FOREIGN KEY (id_caballete) REFERENCES dbo.Caballete (id_caballete),
    CONSTRAINT FK_AsignacionUbicacion_Material_id_material FOREIGN KEY (id_material) REFERENCES dbo.Material (id_material),
    CONSTRAINT CK_AsignacionUbicacion_cantidad_ubicada CHECK (cantidad_ubicada > 0)
);
GO

CREATE TABLE dbo.SalidaMaterial (
    id_salida INT IDENTITY(1,1) NOT NULL,
    id_detalle_ot INT NOT NULL,
    id_asignacion INT NOT NULL,
    cantidad_salida DECIMAL(10,2) NOT NULL,
    fecha_salida DATE NOT NULL,
    CONSTRAINT PK_SalidaMaterial PRIMARY KEY CLUSTERED (id_salida),
    CONSTRAINT FK_SalidaMaterial_DetalleOrdenTrabajo_id_detalle_ot FOREIGN KEY (id_detalle_ot) REFERENCES dbo.DetalleOrdenTrabajo (id_detalle_ot),
    CONSTRAINT FK_SalidaMaterial_AsignacionUbicacion_id_asignacion FOREIGN KEY (id_asignacion) REFERENCES dbo.AsignacionUbicacion (id_asignacion),
    CONSTRAINT CK_SalidaMaterial_cantidad_salida CHECK (cantidad_salida > 0)
);
GO

CREATE TABLE dbo.NotaReingreso (
    id_nota_reingreso INT IDENTITY(1,1) NOT NULL,
    num_nota VARCHAR(20) NOT NULL,
    fecha_reingreso DATE NOT NULL,
    observacion NVARCHAR(300) NULL,
    id_orden_trabajo INT NOT NULL,
    CONSTRAINT PK_NotaReingreso PRIMARY KEY CLUSTERED (id_nota_reingreso),
    CONSTRAINT FK_NotaReingreso_OrdenTrabajo_id_orden_trabajo FOREIGN KEY (id_orden_trabajo) REFERENCES dbo.OrdenTrabajo (id_orden_trabajo),
    CONSTRAINT UQ_NotaReingreso_num_nota UNIQUE (num_nota)
);
GO

CREATE TABLE dbo.DetalleReingreso (
    id_detalle_reingreso INT IDENTITY(1,1) NOT NULL,
    id_nota_reingreso INT NOT NULL,
    id_material INT NOT NULL,
    area_merma_m2 DECIMAL(8,2) NULL,
    CONSTRAINT PK_DetalleReingreso PRIMARY KEY CLUSTERED (id_detalle_reingreso),
    CONSTRAINT FK_DetalleReingreso_NotaReingreso_id_nota_reingreso FOREIGN KEY (id_nota_reingreso) REFERENCES dbo.NotaReingreso (id_nota_reingreso),
    CONSTRAINT FK_DetalleReingreso_PlanchaRetazo_id_material FOREIGN KEY (id_material) REFERENCES dbo.PlanchaRetazo (id_material),
    CONSTRAINT UQ_DetalleReingreso_id_material UNIQUE (id_material),
    CONSTRAINT CK_DetalleReingreso_area_merma_m2 CHECK (area_merma_m2 IS NULL OR area_merma_m2 >= 0)
);
GO

CREATE TABLE dbo.Proveedor (
    id_proveedor INT IDENTITY(1,1) NOT NULL,
    ruc CHAR(11) NOT NULL,
    razon_social NVARCHAR(150) NOT NULL,
    contacto NVARCHAR(100) NULL,
    telefono VARCHAR(15) NULL,
    email VARCHAR(120) NULL,
    CONSTRAINT PK_Proveedor PRIMARY KEY CLUSTERED (id_proveedor),
    CONSTRAINT UQ_Proveedor_ruc UNIQUE (ruc),
    CONSTRAINT CK_Proveedor_ruc CHECK (LEN(ruc) = 11 AND ruc NOT LIKE '%[^0-9]%')
);
GO

CREATE TABLE dbo.OrdenCompra (
    id_orden_compra INT IDENTITY(1,1) NOT NULL,
    codigo_oc VARCHAR(20) NOT NULL,
    fecha_emision DATE NOT NULL,
    estado VARCHAR(15) NOT NULL,
    id_proveedor INT NOT NULL,
    CONSTRAINT PK_OrdenCompra PRIMARY KEY CLUSTERED (id_orden_compra),
    CONSTRAINT FK_OrdenCompra_Proveedor_id_proveedor FOREIGN KEY (id_proveedor) REFERENCES dbo.Proveedor (id_proveedor),
    CONSTRAINT UQ_OrdenCompra_codigo_oc UNIQUE (codigo_oc),
    CONSTRAINT CK_OrdenCompra_estado CHECK (estado IN ('EMITIDA','RECIBIDA','ANULADA'))
);
GO

CREATE TABLE dbo.DetalleOrdenCompra (
    id_detalle_oc INT IDENTITY(1,1) NOT NULL,
    id_orden_compra INT NOT NULL,
    id_material INT NOT NULL,
    cantidad_solicitada DECIMAL(10,2) NOT NULL,
    precio_pactado DECIMAL(12,2) NOT NULL,
    CONSTRAINT PK_DetalleOrdenCompra PRIMARY KEY CLUSTERED (id_detalle_oc),
    CONSTRAINT FK_DetalleOrdenCompra_OrdenCompra_id_orden_compra FOREIGN KEY (id_orden_compra) REFERENCES dbo.OrdenCompra (id_orden_compra),
    CONSTRAINT FK_DetalleOrdenCompra_Material_id_material FOREIGN KEY (id_material) REFERENCES dbo.Material (id_material),
    CONSTRAINT UQ_DetalleOrdenCompra_orden_material UNIQUE (id_orden_compra, id_material),
    CONSTRAINT CK_DetalleOrdenCompra_cantidad_solicitada CHECK (cantidad_solicitada > 0),
    CONSTRAINT CK_DetalleOrdenCompra_precio_pactado CHECK (precio_pactado >= 0)
);
GO

CREATE TABLE dbo.NotaIngreso (
    id_nota_ingreso INT IDENTITY(1,1) NOT NULL,
    num_nota VARCHAR(20) NOT NULL,
    num_contenedor VARCHAR(20) NULL,
    fecha_ingreso DATE NOT NULL,
    id_orden_compra INT NOT NULL,
    CONSTRAINT PK_NotaIngreso PRIMARY KEY CLUSTERED (id_nota_ingreso),
    CONSTRAINT FK_NotaIngreso_OrdenCompra_id_orden_compra FOREIGN KEY (id_orden_compra) REFERENCES dbo.OrdenCompra (id_orden_compra),
    CONSTRAINT UQ_NotaIngreso_num_nota UNIQUE (num_nota)
);
GO

CREATE TABLE dbo.DetalleIngreso (
    id_detalle_ingreso INT IDENTITY(1,1) NOT NULL,
    id_nota_ingreso INT NOT NULL,
    id_material INT NOT NULL,
    cantidad_ingresada DECIMAL(10,2) NOT NULL,
    precio_unitario DECIMAL(12,2) NOT NULL,
    CONSTRAINT PK_DetalleIngreso PRIMARY KEY CLUSTERED (id_detalle_ingreso),
    CONSTRAINT FK_DetalleIngreso_NotaIngreso_id_nota_ingreso FOREIGN KEY (id_nota_ingreso) REFERENCES dbo.NotaIngreso (id_nota_ingreso),
    CONSTRAINT FK_DetalleIngreso_Material_id_material FOREIGN KEY (id_material) REFERENCES dbo.Material (id_material),
    CONSTRAINT UQ_DetalleIngreso_nota_material UNIQUE (id_nota_ingreso, id_material),
    CONSTRAINT CK_DetalleIngreso_cantidad_ingresada CHECK (cantidad_ingresada > 0),
    CONSTRAINT CK_DetalleIngreso_precio_unitario CHECK (precio_unitario >= 0)
);
GO

-- Índices sobre claves foráneas (SQL Server no los crea automáticamente)
CREATE NONCLUSTERED INDEX IX_Preproyecto_id_cliente ON dbo.Preproyecto (id_cliente);
CREATE NONCLUSTERED INDEX IX_Cotizacion_id_preproyecto ON dbo.Cotizacion (id_preproyecto);
CREATE NONCLUSTERED INDEX IX_DetalleCotizacion_id_servicio ON dbo.DetalleCotizacion (id_servicio);
CREATE NONCLUSTERED INDEX IX_DetalleCotizacion_id_variedad ON dbo.DetalleCotizacion (id_variedad);
CREATE NONCLUSTERED INDEX IX_OrdenVenta_id_vendedor ON dbo.OrdenVenta (id_vendedor);
CREATE NONCLUSTERED INDEX IX_OrdenTrabajo_id_proyecto ON dbo.OrdenTrabajo (id_proyecto);
CREATE NONCLUSTERED INDEX IX_DetalleOrdenTrabajo_id_orden_trabajo ON dbo.DetalleOrdenTrabajo (id_orden_trabajo);
CREATE NONCLUSTERED INDEX IX_DetalleOrdenTrabajo_id_trabajador ON dbo.DetalleOrdenTrabajo (id_trabajador);
CREATE NONCLUSTERED INDEX IX_AsignacionUbicacion_id_caballete ON dbo.AsignacionUbicacion (id_caballete);
CREATE NONCLUSTERED INDEX IX_AsignacionUbicacion_id_material ON dbo.AsignacionUbicacion (id_material);
CREATE NONCLUSTERED INDEX IX_SalidaMaterial_id_detalle_ot ON dbo.SalidaMaterial (id_detalle_ot);
CREATE NONCLUSTERED INDEX IX_SalidaMaterial_id_asignacion ON dbo.SalidaMaterial (id_asignacion);
CREATE NONCLUSTERED INDEX IX_NotaReingreso_id_orden_trabajo ON dbo.NotaReingreso (id_orden_trabajo);
CREATE NONCLUSTERED INDEX IX_DetalleReingreso_id_nota_reingreso ON dbo.DetalleReingreso (id_nota_reingreso);
CREATE NONCLUSTERED INDEX IX_OrdenCompra_id_proveedor ON dbo.OrdenCompra (id_proveedor);
CREATE NONCLUSTERED INDEX IX_DetalleOrdenCompra_id_material ON dbo.DetalleOrdenCompra (id_material);
CREATE NONCLUSTERED INDEX IX_NotaIngreso_id_orden_compra ON dbo.NotaIngreso (id_orden_compra);
CREATE NONCLUSTERED INDEX IX_DetalleIngreso_id_material ON dbo.DetalleIngreso (id_material);
CREATE UNIQUE NONCLUSTERED INDEX UX_ClienteNatural_dni ON dbo.ClienteNatural (dni) WHERE dni IS NOT NULL;
CREATE UNIQUE NONCLUSTERED INDEX UX_Vendedor_dni ON dbo.Vendedor (dni) WHERE dni IS NOT NULL;

GO
-- Un recibo solo puede usarse una vez; las filas sin recibo quedan fuera del índice.
GO
CREATE VIEW dbo.vw_DetalleCotizacion AS
SELECT d.id_detalle_cot, d.id_cotizacion, d.linea, d.moneda, d.cantidad, d.precio_aplicado,
       CAST(d.cantidad * d.precio_aplicado AS DECIMAL(12,2)) AS subtotal_moneda,
       CAST(CASE WHEN d.moneda = 'USD' THEN d.cantidad * d.precio_aplicado * c.tipo_cambio
                 ELSE d.cantidad * d.precio_aplicado END AS DECIMAL(12,2)) AS subtotal_soles
FROM dbo.DetalleCotizacion AS d
JOIN dbo.Cotizacion AS c ON c.id_cotizacion = d.id_cotizacion;
GO
CREATE VIEW dbo.vw_Contrato_Resumen AS
SELECT c.id_cotizacion, c.codigo,
       s.subtotal_soles AS subtotal_soles,
       c.descuento AS descuento_soles,
       CAST(s.subtotal_soles - c.descuento AS DECIMAL(12,2)) AS total_soles,
       CAST((s.subtotal_soles - c.descuento) * c.porcentaje_adelanto / 100 AS DECIMAL(12,2)) AS adelanto_pactado_soles,
       CAST(ISNULL(p.pagado_soles, 0) AS DECIMAL(12,2)) AS pagado_soles,
       CAST((s.subtotal_soles - c.descuento) - ISNULL(p.pagado_soles, 0) AS DECIMAL(12,2)) AS saldo_soles
FROM dbo.Cotizacion AS c
JOIN (SELECT id_cotizacion, SUM(subtotal_soles) AS subtotal_soles
      FROM dbo.vw_DetalleCotizacion GROUP BY id_cotizacion) AS s ON s.id_cotizacion = c.id_cotizacion
LEFT JOIN (SELECT pr.id_cotizacion,
                  SUM(CASE WHEN pg.moneda = 'USD' THEN pg.monto * cc.tipo_cambio ELSE pg.monto END) AS pagado_soles
           FROM dbo.PagoVenta AS pg
           JOIN dbo.OrdenVenta AS ov ON ov.id_ordenventa = pg.id_ordenventa
           JOIN dbo.Proyecto AS pr ON pr.id_proyecto = ov.id_proyecto
           JOIN dbo.Cotizacion AS cc ON cc.id_cotizacion = pr.id_cotizacion
           GROUP BY pr.id_cotizacion) AS p ON p.id_cotizacion = c.id_cotizacion;
GO