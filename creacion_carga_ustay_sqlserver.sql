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

