/*

    Creacion de tablas segun el diagrama y modelo fisico
     
 */


 --elimina la base de datos si ya estaba creada
USE master;
GO

IF DB_ID(N'UStayDB') IS NOT NULL
BEGIN
    ALTER DATABASE UStayDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE UStayDB;
END
GO
--crear y usar
CREATE DATABASE UStayDB;
GO

USE UStayDB;
GO

/* 
   SECCIÓN 1: TABLAS CATÁLOGO (8 TABLAS)
  */

CREATE TABLE dbo.tipo_inmueble (
    id_tipo_inmueble TINYINT IDENTITY(1,1) NOT NULL,
    nombre           VARCHAR(20)           NOT NULL,
    CONSTRAINT pk_tipo_inmueble        PRIMARY KEY (id_tipo_inmueble),
    CONSTRAINT uq_tipo_inmueble_nombre UNIQUE (nombre)
);
GO

CREATE TABLE dbo.tipo_habitacion (
    id_tipo_habitacion TINYINT IDENTITY(1,1) NOT NULL,
    nombre             VARCHAR(15)           NOT NULL,
    CONSTRAINT pk_tipo_habitacion        PRIMARY KEY (id_tipo_habitacion),
    CONSTRAINT uq_tipo_habitacion_nombre UNIQUE (nombre)
);
GO

CREATE TABLE dbo.estado_habitacion (
    id_estado_habitacion TINYINT IDENTITY(1,1) NOT NULL,
    nombre               VARCHAR(15)           NOT NULL,
    CONSTRAINT pk_estado_habitacion        PRIMARY KEY (id_estado_habitacion),
    CONSTRAINT uq_estado_habitacion_nombre UNIQUE (nombre)
);
GO

CREATE TABLE dbo.estado_solicitud (
    id_estado_solicitud TINYINT IDENTITY(1,1) NOT NULL,
    nombre              VARCHAR(15)           NOT NULL,
    CONSTRAINT pk_estado_solicitud        PRIMARY KEY (id_estado_solicitud),
    CONSTRAINT uq_estado_solicitud_nombre UNIQUE (nombre)
);
GO

CREATE TABLE dbo.estado_contrato (
    id_estado_contrato TINYINT IDENTITY(1,1) NOT NULL,
    nombre             VARCHAR(15)           NOT NULL,
    CONSTRAINT pk_estado_contrato        PRIMARY KEY (id_estado_contrato),
    CONSTRAINT uq_estado_contrato_nombre UNIQUE (nombre)
);
GO

CREATE TABLE dbo.metodo_pago (
    id_metodo_pago TINYINT IDENTITY(1,1) NOT NULL,
    nombre         VARCHAR(20)           NOT NULL,
    CONSTRAINT pk_metodo_pago        PRIMARY KEY (id_metodo_pago),
    CONSTRAINT uq_metodo_pago_nombre UNIQUE (nombre)
);
GO

CREATE TABLE dbo.estado_pago (
    id_estado_pago TINYINT IDENTITY(1,1) NOT NULL,
    nombre         VARCHAR(15)           NOT NULL,
    CONSTRAINT pk_estado_pago        PRIMARY KEY (id_estado_pago),
    CONSTRAINT uq_estado_pago_nombre UNIQUE (nombre)
);
GO

CREATE TABLE dbo.tipo_resenia (
    id_tipo_resenia TINYINT IDENTITY(1,1) NOT NULL,
    nombre          VARCHAR(30)           NOT NULL,
    CONSTRAINT pk_tipo_resenia        PRIMARY KEY (id_tipo_resenia),
    CONSTRAINT uq_tipo_resenia_nombre UNIQUE (nombre)
);
GO

/* 
   SECCIÓN 2: ENTIDADES PRINCIPALES Y TABLA INTERMEDIA (12 TABLAS)
  */

CREATE TABLE dbo.distrito (
    id_distrito INT IDENTITY(1,1) NOT NULL,
    nombre      VARCHAR(60)       NOT NULL,
    CONSTRAINT pk_distrito        PRIMARY KEY (id_distrito),
    CONSTRAINT uq_distrito_nombre UNIQUE (nombre)
);
GO

CREATE TABLE dbo.universidad (
    id_universidad INT IDENTITY(1,1) NOT NULL,
    nombre         VARCHAR(120)      NOT NULL,
    id_distrito    INT               NOT NULL,
    CONSTRAINT pk_universidad          PRIMARY KEY (id_universidad),
    CONSTRAINT uq_universidad_nombre   UNIQUE (nombre),
    CONSTRAINT fk_universidad_distrito FOREIGN KEY (id_distrito)
        REFERENCES dbo.distrito (id_distrito)
);
GO

CREATE TABLE dbo.estudiante (
    id_estudiante  INT IDENTITY(1,1) NOT NULL,
    dni            CHAR(8)           NOT NULL,
    nombres        VARCHAR(80)       NOT NULL,
    apellidos      VARCHAR(80)       NOT NULL,
    correo         VARCHAR(120)      NOT NULL,
    telefono       VARCHAR(15)       NOT NULL,
    fecha_registro DATETIME2(0)      NOT NULL CONSTRAINT df_estudiante_fecha DEFAULT SYSDATETIME(),
    id_universidad INT               NOT NULL,
    CONSTRAINT pk_estudiante             PRIMARY KEY (id_estudiante),
    CONSTRAINT uq_estudiante_dni         UNIQUE (dni),
    CONSTRAINT uq_estudiante_correo      UNIQUE (correo),
    CONSTRAINT ck_estudiante_dni         CHECK (dni LIKE '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'),
    CONSTRAINT ck_estudiante_correo      CHECK (correo LIKE '%_@__%.__%'),
    CONSTRAINT fk_estudiante_universidad FOREIGN KEY (id_universidad)
        REFERENCES dbo.universidad (id_universidad)
);
GO

CREATE TABLE dbo.propietario (
    id_propietario INT IDENTITY(1,1) NOT NULL,
    dni            CHAR(8)           NOT NULL,
    nombres        VARCHAR(80)       NOT NULL,
    apellidos      VARCHAR(80)       NOT NULL,
    correo         VARCHAR(120)      NOT NULL,
    telefono       VARCHAR(15)       NOT NULL,
    fecha_registro DATETIME2(0)      NOT NULL CONSTRAINT df_propietario_fecha DEFAULT SYSDATETIME(),
    verificado     BIT               NOT NULL CONSTRAINT df_propietario_verificado DEFAULT 0,
    CONSTRAINT pk_propietario        PRIMARY KEY (id_propietario),
    CONSTRAINT uq_propietario_dni    UNIQUE (dni),
    CONSTRAINT uq_propietario_correo UNIQUE (correo),
    CONSTRAINT ck_propietario_dni    CHECK (dni LIKE '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'),
    CONSTRAINT ck_propietario_correo CHECK (correo LIKE '%_@__%.__%')
);
GO

CREATE TABLE dbo.propiedad (
    id_propiedad     INT IDENTITY(1,1) NOT NULL,
    id_propietario   INT               NOT NULL,
    id_distrito      INT               NOT NULL,
    id_tipo_inmueble TINYINT           NOT NULL,
    direccion        VARCHAR(200)      NOT NULL,
    descripcion      VARCHAR(500)      NULL,
    verificada       BIT               NOT NULL CONSTRAINT df_propiedad_verificada DEFAULT 0,
    CONSTRAINT pk_propiedad               PRIMARY KEY (id_propiedad),
    CONSTRAINT fk_propiedad_propietario   FOREIGN KEY (id_propietario)
        REFERENCES dbo.propietario (id_propietario),
    CONSTRAINT fk_propiedad_distrito      FOREIGN KEY (id_distrito)
        REFERENCES dbo.distrito (id_distrito),
    CONSTRAINT fk_propiedad_tipo_inmueble FOREIGN KEY (id_tipo_inmueble)
        REFERENCES dbo.tipo_inmueble (id_tipo_inmueble)
);
GO

CREATE TABLE dbo.habitacion (
    id_habitacion        INT IDENTITY(1,1) NOT NULL,
    id_propiedad         INT               NOT NULL,
    id_tipo_habitacion   TINYINT           NOT NULL,
    bano_propio          BIT               NOT NULL CONSTRAINT df_habitacion_bano DEFAULT 0,
    area_m2              DECIMAL(5,2)      NULL,
    precio_mensual       DECIMAL(8,2)      NOT NULL,
    id_estado_habitacion TINYINT           NOT NULL CONSTRAINT df_habitacion_estado DEFAULT 1,
    CONSTRAINT pk_habitacion                 PRIMARY KEY (id_habitacion),
    CONSTRAINT ck_habitacion_area            CHECK (area_m2 IS NULL OR area_m2 > 0),
    CONSTRAINT ck_habitacion_precio          CHECK (precio_mensual > 0),
    CONSTRAINT fk_habitacion_propiedad       FOREIGN KEY (id_propiedad)
        REFERENCES dbo.propiedad (id_propiedad),
    CONSTRAINT fk_habitacion_tipo_habitacion FOREIGN KEY (id_tipo_habitacion)
        REFERENCES dbo.tipo_habitacion (id_tipo_habitacion),
    CONSTRAINT fk_habitacion_estado          FOREIGN KEY (id_estado_habitacion)
        REFERENCES dbo.estado_habitacion (id_estado_habitacion)
);
GO

CREATE TABLE dbo.servicio (
    id_servicio INT IDENTITY(1,1) NOT NULL,
    nombre      VARCHAR(50)       NOT NULL,
    CONSTRAINT pk_servicio        PRIMARY KEY (id_servicio),
    CONSTRAINT uq_servicio_nombre UNIQUE (nombre)
);
GO

CREATE TABLE dbo.habitacion_servicio (
    id_habitacion      INT          NOT NULL,
    id_servicio        INT          NOT NULL,
    incluido_en_precio BIT          NOT NULL CONSTRAINT df_hab_serv_incluido DEFAULT 1,
    costo_adicional    DECIMAL(8,2) NULL,
    CONSTRAINT pk_habitacion_servicio PRIMARY KEY (id_habitacion, id_servicio),
    CONSTRAINT ck_hab_serv_costo      CHECK (
        (incluido_en_precio = 1 AND costo_adicional IS NULL)
        OR (incluido_en_precio = 0 AND costo_adicional IS NOT NULL AND costo_adicional > 0)
    ),
    CONSTRAINT fk_hab_serv_habitacion FOREIGN KEY (id_habitacion)
        REFERENCES dbo.habitacion (id_habitacion),
    CONSTRAINT fk_hab_serv_servicio   FOREIGN KEY (id_servicio)
        REFERENCES dbo.servicio (id_servicio)
);
GO

CREATE TABLE dbo.solicitud_alquiler (
    id_solicitud        INT IDENTITY(1,1) NOT NULL,
    id_estudiante       INT               NOT NULL,
    id_habitacion       INT               NOT NULL,
    fecha_solicitud     DATETIME2(0)      NOT NULL CONSTRAINT df_solicitud_fecha DEFAULT SYSDATETIME(),
    id_estado_solicitud TINYINT           NOT NULL CONSTRAINT df_solicitud_estado DEFAULT 1,
    CONSTRAINT pk_solicitud_alquiler       PRIMARY KEY (id_solicitud),
    CONSTRAINT fk_solicitud_estudiante     FOREIGN KEY (id_estudiante)
        REFERENCES dbo.estudiante (id_estudiante),
    CONSTRAINT fk_solicitud_habitacion     FOREIGN KEY (id_habitacion)
        REFERENCES dbo.habitacion (id_habitacion),
    CONSTRAINT fk_solicitud_estado         FOREIGN KEY (id_estado_solicitud)
        REFERENCES dbo.estado_solicitud (id_estado_solicitud)
);
GO

CREATE TABLE dbo.contrato (
    id_contrato        INT IDENTITY(1,1) NOT NULL,
    id_solicitud       INT               NOT NULL,
    fecha_inicio       DATE              NOT NULL,
    duracion_meses     SMALLINT          NOT NULL,
    monto_mensual      DECIMAL(8,2)      NOT NULL,
    id_estado_contrato TINYINT           NOT NULL CONSTRAINT df_contrato_estado DEFAULT 1,
    CONSTRAINT pk_contrato           PRIMARY KEY (id_contrato),
    CONSTRAINT uq_contrato_solicitud UNIQUE (id_solicitud),
    CONSTRAINT ck_contrato_duracion  CHECK (duracion_meses > 0),
    CONSTRAINT ck_contrato_monto     CHECK (monto_mensual > 0),
    CONSTRAINT fk_contrato_solicitud FOREIGN KEY (id_solicitud)
        REFERENCES dbo.solicitud_alquiler (id_solicitud),
    CONSTRAINT fk_contrato_estado    FOREIGN KEY (id_estado_contrato)
        REFERENCES dbo.estado_contrato (id_estado_contrato)
);
GO

CREATE TABLE dbo.pago (
    id_pago        INT IDENTITY(1,1) NOT NULL,
    id_contrato    INT               NOT NULL,
    fecha_pago     DATETIME2(0)      NOT NULL CONSTRAINT df_pago_fecha DEFAULT SYSDATETIME(),
    monto          DECIMAL(8,2)      NOT NULL,
    id_metodo_pago TINYINT           NOT NULL,
    id_estado_pago TINYINT           NOT NULL CONSTRAINT df_pago_estado DEFAULT 1,
    CONSTRAINT pk_pago          PRIMARY KEY (id_pago),
    CONSTRAINT ck_pago_monto    CHECK (monto > 0),
    CONSTRAINT fk_pago_contrato FOREIGN KEY (id_contrato)
        REFERENCES dbo.contrato (id_contrato),
    CONSTRAINT fk_pago_metodo   FOREIGN KEY (id_metodo_pago)
        REFERENCES dbo.metodo_pago (id_metodo_pago),
    CONSTRAINT fk_pago_estado   FOREIGN KEY (id_estado_pago)
        REFERENCES dbo.estado_pago (id_estado_pago)
);
GO

CREATE TABLE dbo.resenia (
    id_resenia      INT IDENTITY(1,1) NOT NULL,
    id_contrato     INT               NOT NULL,
    id_tipo_resenia TINYINT           NOT NULL,
    calificacion    TINYINT           NOT NULL,
    comentario      VARCHAR(500)      NULL,
    fecha           DATETIME2(0)      NOT NULL CONSTRAINT df_resenia_fecha DEFAULT SYSDATETIME(),
    CONSTRAINT pk_resenia               PRIMARY KEY (id_resenia),
    CONSTRAINT uq_resenia_contrato_tipo UNIQUE (id_contrato, id_tipo_resenia),
    CONSTRAINT ck_resenia_calificacion  CHECK (calificacion BETWEEN 1 AND 5),
    CONSTRAINT fk_resenia_contrato      FOREIGN KEY (id_contrato)
        REFERENCES dbo.contrato (id_contrato),
    CONSTRAINT fk_resenia_tipo          FOREIGN KEY (id_tipo_resenia)
        REFERENCES dbo.tipo_resenia (id_tipo_resenia)
);
GO

-- 3.1 Catálogos
INSERT INTO dbo.tipo_inmueble (nombre) VALUES
    ('Casa'),           -- 1
    ('Departamento');   -- 2

INSERT INTO dbo.tipo_habitacion (nombre) VALUES
    ('Individual'),     -- 1
    ('Compartida');     -- 2

INSERT INTO dbo.estado_habitacion (nombre) VALUES
    ('Disponible'),     -- 1
    ('Ocupada'),        -- 2
    ('Inactiva');       -- 3

INSERT INTO dbo.estado_solicitud (nombre) VALUES
    ('Pendiente'),      -- 1
    ('Aprobada'),       -- 2
    ('Rechazada'),      -- 3
    ('Cancelada');      -- 4

INSERT INTO dbo.estado_contrato (nombre) VALUES
    ('Activo'),         -- 1
    ('Finalizado'),     -- 2
    ('Cancelado');      -- 3

INSERT INTO dbo.metodo_pago (nombre) VALUES
    ('Transferencia'),  -- 1
    ('Yape'),           -- 2
    ('Plin'),           -- 3
    ('Tarjeta'),        -- 4
    ('Efectivo');       -- 5

INSERT INTO dbo.estado_pago (nombre) VALUES
    ('Pendiente'),      -- 1
    ('Confirmado'),     -- 2
    ('Rechazado');      -- 3

INSERT INTO dbo.tipo_resenia (nombre) VALUES
    ('Sobre la habitación'),   -- 1
    ('Sobre el propietario'),  -- 2
    ('Sobre el estudiante');   -- 3
GO

-- 3.2 Distritos
INSERT INTO dbo.distrito (nombre) VALUES
    ('San Miguel'),         -- 1
    ('Santiago de Surco'),  -- 2
    ('Pueblo Libre'),       -- 3
    ('La Molina');          -- 4
GO

-- 3.3 Universidades 
INSERT INTO dbo.universidad (nombre, id_distrito) VALUES
    ('UPC - Campus San Miguel', 1), -- 1
    ('UPC - Campus Monterrico', 2), -- 2
    ('PUCP',                    1), -- 3
    ('Universidad de Lima',     2), -- 4
    ('UNMSM',                   3); -- 5
GO

-- 3.4 Estudiantes 
INSERT INTO dbo.estudiante (dni, nombres, apellidos, correo, telefono, fecha_registro, id_universidad) VALUES
    ('74125891', 'Diego',     'Fernández Silva', 'a20241101@pucp.edu.pe',     '987654321', '2026-02-10 09:15:00', 3), -- 1 (PUCP)
    ('75236982', 'Valeria',   'Mendoza Cruz',    'u20251a202@upc.edu.pe',     '986543210', '2026-02-14 11:30:00', 2), -- 2 (UPC Monterrico)
    ('76347193', 'Camila',    'Torres Vargas',   '20242056@aloe.ulima.edu.pe','985432109', '2026-02-20 14:20:00', 4), -- 3 (U. Lima)
    ('71458204', 'Sebastián', 'Chipana Quispe',  'u20251b304@upc.edu.pe',     '984321098', '2026-03-05 16:45:00', 1), -- 4 (UPC San Miguel)
    ('72569315', 'Darikson',  'Gavilán Ávila',   'u20251c405@upc.edu.pe',     '983210987', '2026-07-12 10:05:00', 2), -- 5 (UPC Monterrico)
    ('73670426', 'Mateo',     'Paredes Huamán',  'mparedes@unmsm.edu.pe',     '982109876', '2026-08-01 18:10:00', 5); -- 6 (UNMSM)
GO

-- 3.5 Propietarios
INSERT INTO dbo.propietario (dni, nombres, apellidos, correo, telefono, fecha_registro, verificado) VALUES
    ('41234561', 'Luznibia', 'Sotelo Armas',    'luznibia.sotelo@gmail.com',  '991122334', '2026-01-15 10:00:00', 1), -- 1
    ('42345672', 'Oscar',    'Aburto Paredes',  'oscar.aburto@hotmail.com',   '992233445', '2026-01-18 11:20:00', 1), -- 2
    ('43456783', 'Carmen',   'Salazar Díaz',    'carmen.salazar@gmail.com',   '993344556', '2026-01-25 09:45:00', 1), -- 3
    ('44567894', 'Carlos',   'Fernández Gómez', 'cfernandez.prop@gmail.com',  '994455667', '2026-07-10 15:30:00', 0); -- 4
GO

-- 3.6 Propiedades (direcciones y distritos exactos de MongoDB)
INSERT INTO dbo.propiedad (id_propietario, id_distrito, id_tipo_inmueble, direccion, descripcion, verificada) VALUES
    (1, 1, 1, 'Av. La Marina 2450',  'Casa familiar cerca de UPC Campus San Miguel y PUCP, con ingreso independiente.', 1), -- 1 (Luznibia - San Miguel)
    (2, 2, 2, 'Av. Primavera 1820',  'Edificio seguro con vigilancia 24h a pocos minutos de UPC Campus Monterrico.',    1), -- 2 (Oscar - Surco)
    (3, 3, 1, 'Jr. Bolívar 540',     'Casa tranquila exclusiva para estudiantes, cerca de PUCP y UNMSM.',               1), -- 3 (Carmen - Pueblo Libre)
    (4, 4, 1, 'Av. La Fontana 790',  'Casa en proceso de verificación cerca de facultades en La Molina.',               0); -- 4 (Carlos - La Molina)
GO

-- 3.7 Habitaciones (IDs 1, 2, 3 y 5 idénticos a MongoDB; IDs 4, 6 y 7 sin contrato para consultas de oferta libre)
INSERT INTO dbo.habitacion (id_propiedad, id_tipo_habitacion, bano_propio, area_m2, precio_mensual, id_estado_habitacion) VALUES
    (1, 1, 1, 16.50, 750.00, 1), -- 1: San Miguel, Individual, baño propio, Disponible (MongoDB id_habitacion_sql = 1)
    (1, 1, 0, 12.00, 520.00, 2), -- 2: San Miguel, Individual, baño compartido, Ocupada (MongoDB id_habitacion_sql = 2)
    (2, 1, 1, 18.00, 980.00, 1), -- 3: Surco, Individual, baño propio, Disponible      (MongoDB id_habitacion_sql = 3)
    (2, 2, 0, 21.00, 620.00, 1), -- 4: Surco, Compartida, baño compartido, Disponible  (sin contrato)
    (3, 1, 1, 15.00, 680.00, 1), -- 5: Pueblo Libre, Individual, baño propio, Disponible (MongoDB id_habitacion_sql = 5)
    (3, 2, 0, 19.50, 480.00, 1), -- 6: Pueblo Libre, Compartida, baño compartido, Disponible (sin contrato)
    (4, 1, 1, 14.00, 700.00, 3); -- 7: La Molina, Individual, baño propio, Inactiva    (sin contrato)
GO

-- 3.8 Servicios
INSERT INTO dbo.servicio (nombre) VALUES
    ('Wi-Fi'),      -- 1
    ('Agua'),       -- 2
    ('Luz'),        -- 3
    ('Lavandería'), -- 4
    ('Limpieza');   -- 5
GO

-- 3.9 Habitacion_Servicio (exactamente igual a MongoDB para habs 1, 2, 3 y 5)
INSERT INTO dbo.habitacion_servicio (id_habitacion, id_servicio, incluido_en_precio, costo_adicional) VALUES
    -- Habitación 1 (Wi-Fi y Agua incluidos; Luz 60, Lavandería 40)
    (1, 1, 1, NULL), (1, 2, 1, NULL), (1, 3, 0, 60.00), (1, 4, 0, 40.00),
    -- Habitación 2 (Wi-Fi, Agua y Luz incluidos)
    (2, 1, 1, NULL), (2, 2, 1, NULL), (2, 3, 1, NULL),
    -- Habitación 3 (Wi-Fi, Agua y Limpieza incluidos; Luz 80)
    (3, 1, 1, NULL), (3, 2, 1, NULL), (3, 3, 0, 80.00), (3, 5, 1, NULL),
    -- Habitación 4
    (4, 1, 1, NULL), (4, 2, 1, NULL), (4, 3, 1, NULL),
    -- Habitación 5 (Wi-Fi y Agua incluidos; Luz 50)
    (5, 1, 1, NULL), (5, 2, 1, NULL), (5, 3, 0, 50.00),
    -- Habitación 6
    (6, 1, 1, NULL), (6, 2, 1, NULL), (6, 3, 0, 45.00),
    -- Habitación 7
    (7, 1, 1, NULL), (7, 2, 1, NULL);
GO

-- 3.10 Solicitudes de alquiler (IDs 1, 2, 3 generan contratos 1, 2, 3 de MongoDB; ID 4 ocupa hab 2)
INSERT INTO dbo.solicitud_alquiler (id_estudiante, id_habitacion, fecha_solicitud, id_estado_solicitud) VALUES
    (3, 5, '2026-05-20 10:00:00', 2), -- 1: Camila    -> Hab 5 (Aprobada -> Contrato 1)
    (2, 3, '2026-05-05 14:30:00', 2), -- 2: Valeria   -> Hab 3 (Aprobada -> Contrato 2)
    (1, 1, '2026-03-20 09:15:00', 2), -- 3: Diego     -> Hab 1 (Aprobada -> Contrato 3)
    (4, 2, '2026-08-05 11:00:00', 2), -- 4: Sebastián -> Hab 2 (Aprobada -> Contrato 4 Activo)
    (5, 1, '2026-10-18 16:40:00', 1), -- 5: Darikson  -> Hab 1 (Pendiente)
    (6, 4, '2026-10-20 18:10:00', 1), -- 6: Mateo     -> Hab 4 (Pendiente)
    (3, 3, '2026-10-15 12:00:00', 3), -- 7: Camila    -> Hab 3 (Rechazada)
    (5, 5, '2026-10-12 09:30:00', 4); -- 8: Darikson  -> Hab 5 (Cancelada)
GO

-- 3.11 Contratos (IDs 1, 2 y 3 coinciden 100% con id_contrato_sql en MongoDB; ID 4 activo en Hab 2)
INSERT INTO dbo.contrato (id_solicitud, fecha_inicio, duracion_meses, monto_mensual, id_estado_contrato) VALUES
    (1, '2026-06-01', 4, 680.00, 2), -- 1: Camila en Hab 5 (Carmen)    - Finalizado
    (2, '2026-05-15', 4, 980.00, 2), -- 2: Valeria en Hab 3 (Oscar)    - Finalizado
    (3, '2026-04-01', 4, 750.00, 2), -- 3: Diego en Hab 1 (Luznibia)   - Finalizado
    (4, '2026-08-15', 4, 520.00, 1); -- 4: Sebastián en Hab 2 (Luznibia) - Activo
GO

-- 3.12 Pagos (16 registros: confirmados, 1 pendiente y 1 rechazado para pruebas de cumplimiento)
INSERT INTO dbo.pago (id_contrato, fecha_pago, monto, id_metodo_pago, id_estado_pago) VALUES
    -- Contrato 1: Camila (Carmen - S/ 680 x 4; incluye 1 pago rechazado y luego regularizado)
    (1, '2026-06-01 10:00:00', 680.00, 2, 2), -- Confirmado (Yape)
    (1, '2026-07-02 18:20:00', 680.00, 3, 3), -- Rechazado  (Plin)
    (1, '2026-07-03 09:15:00', 680.00, 2, 2), -- Confirmado (Yape)
    (1, '2026-08-01 11:30:00', 680.00, 1, 2), -- Confirmado (Transferencia)
    (1, '2026-09-01 14:10:00', 680.00, 2, 2), -- Confirmado (Yape)
    -- Contrato 2: Valeria (Oscar - S/ 980 x 4; todos confirmados)
    (2, '2026-05-15 09:00:00', 980.00, 1, 2), -- Confirmado
    (2, '2026-06-15 10:45:00', 980.00, 1, 2), -- Confirmado
    (2, '2026-07-15 12:10:00', 980.00, 4, 2), -- Confirmado
    (2, '2026-08-15 15:00:00', 980.00, 1, 2), -- Confirmado
    -- Contrato 3: Diego (Luznibia - S/ 750 x 4; todos confirmados)
    (3, '2026-04-01 08:30:00', 750.00, 2, 2), -- Confirmado
    (3, '2026-05-01 09:00:00', 750.00, 2, 2), -- Confirmado
    (3, '2026-06-01 08:50:00', 750.00, 1, 2), -- Confirmado
    (3, '2026-07-01 10:15:00', 750.00, 2, 2), -- Confirmado
    -- Contrato 4: Sebastián (Luznibia - Activo S/ 520; 2 confirmados + 1 pendiente)
    (4, '2026-08-15 11:00:00', 520.00, 3, 2), -- Confirmado
    (4, '2026-09-15 13:20:00', 520.00, 3, 2), -- Confirmado
    (4, '2026-10-16 19:40:00', 520.00, 2, 1); -- Pendiente
GO

-- Tabla auxiliar para el trigger histórico de precios (B1)
CREATE TABLE dbo.historial_precio_habitacion (
    id_historial    INT IDENTITY(1,1) NOT NULL,
    id_habitacion   INT               NOT NULL,
    precio_anterior DECIMAL(8,2)      NOT NULL,
    precio_nuevo    DECIMAL(8,2)      NOT NULL,
    fecha_cambio    DATETIME2(0)      NOT NULL CONSTRAINT df_historial_fecha DEFAULT SYSDATETIME(),
    CONSTRAINT pk_historial_precio     PRIMARY KEY (id_historial),
    CONSTRAINT fk_historial_habitacion FOREIGN KEY (id_habitacion) REFERENCES dbo.habitacion (id_habitacion)
);
GO
    
-- 3.13 Reseñas 
INSERT INTO dbo.resenia (id_contrato, id_tipo_resenia, calificacion, comentario, fecha) VALUES
  
    (3, 1, 5, 'Habitación muy limpia, iluminada y a pocos minutos caminando de la universidad.', '2026-08-04 10:30:00'),
    (3, 2, 5, 'Propietaria muy respetuosa y siempre entregó comprobantes puntualmente.',         '2026-08-04 10:35:00'),
    (2, 1, 3, 'Buena ubicación pero el Wi-Fi se desconectaba en horario nocturno.',             '2026-09-20 18:15:00'),
    (1, 1, 2, 'Las reglas de horario eran más estrictas de lo indicado en el anuncio.',         '2026-10-10 16:00:00'),
    
    (3, 3, 5, 'Diego fue un inquilino ejemplar, pagó siempre puntual y cuidó la habitación.',   '2026-08-05 14:05:00'),
    (2, 3, 4, 'Valeria cumplió con sus pagos y normas de convivencia sin inconvenientes.',      '2026-09-21 10:00:00'),
    (1, 3, 3, 'Camila tuvo un pago rechazado antes de regularizar y desacuerdos de horario.',   '2026-10-11 09:30:00');
GO
