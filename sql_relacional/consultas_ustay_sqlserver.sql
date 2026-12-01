USE UStayDB;
GO

/* =====================================================================
   PARTE 1: DEFINICIÓN DE OBJETOS (EJECUTAR UNA SOLA VEZ)
   ===================================================================== */

-- B1. Solis Collachagua, Brayan: Trigger histórico de precios (AFTER UPDATE)
CREATE TRIGGER trg_habitacion_historial_precio
ON habitacion
AFTER UPDATE
AS
BEGIN
    IF UPDATE(precio_mensual)
    BEGIN
        INSERT INTO historial_precio_habitacion (id_habitacion, precio_anterior, precio_nuevo)
        SELECT d.id_habitacion, d.precio_mensual, i.precio_mensual
        FROM deleted d
        INNER JOIN inserted i ON d.id_habitacion = i.id_habitacion
        WHERE d.precio_mensual <> i.precio_mensual
    END
END
GO

-- B2. Solis Collachagua, Brayan: Función escalar de costo real mensual
CREATE FUNCTION dbo.fn_costo_real_mensual (@id_habitacion INT)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @costo_total DECIMAL(10,2)

    SELECT @costo_total = h.precio_mensual + ISNULL((
        SELECT SUM(hs.costo_adicional)
        FROM habitacion_servicio hs
        WHERE hs.id_habitacion = h.id_habitacion
          AND hs.incluido_en_precio = 0
    ), 0)
    FROM habitacion h
    WHERE h.id_habitacion = @id_habitacion

    RETURN ISNULL(@costo_total, 0)
END
GO

-- B3. Solis Collachagua, Brayan: Reporte de distritos más caros que el promedio general (HAVING + Subconsulta + TRY/CATCH)
CREATE PROCEDURE dbo.sp_reporte_distritos_caros
AS
BEGIN
    BEGIN TRY
        SELECT d.nombre AS distrito,
               COUNT(h.id_habitacion) AS total_habitaciones,
               CAST(AVG(h.precio_mensual) AS DECIMAL(8,2)) AS precio_promedio_distrito,
               (SELECT CAST(AVG(precio_mensual) AS DECIMAL(8,2)) FROM habitacion) AS promedio_general
        FROM distrito d
        INNER JOIN propiedad p ON d.id_distrito = p.id_distrito
        INNER JOIN habitacion h ON p.id_propiedad = h.id_propiedad
        GROUP BY d.nombre
        HAVING AVG(h.precio_mensual) > (SELECT AVG(precio_mensual) FROM habitacion)
        ORDER BY precio_promedio_distrito DESC
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS ErrorMensaje
    END CATCH
END
GO

-- D1. Sotelo Armas, Diana: Búsqueda parametrizada de habitaciones disponibles
CREATE PROCEDURE dbo.sp_buscar_habitaciones
    @id_distrito INT = NULL,
    @precio_max DECIMAL(8,2) = NULL,
    @bano_propio BIT = NULL
AS
BEGIN
    BEGIN TRY
        IF @precio_max IS NOT NULL AND @precio_max <= 0
        BEGIN
            SELECT 'El precio máximo debe ser mayor que cero.' AS Mensaje
            RETURN
        END

        SELECT h.id_habitacion, d.nombre AS distrito, p.direccion, th.nombre AS tipo_habitacion,
               h.bano_propio, h.area_m2, h.precio_mensual,
               pr.nombres + ' ' + pr.apellidos AS propietario, pr.verificado
        FROM habitacion h
        INNER JOIN propiedad p ON h.id_propiedad = p.id_propiedad
        INNER JOIN distrito d ON p.id_distrito = d.id_distrito
        INNER JOIN tipo_habitacion th ON h.id_tipo_habitacion = th.id_tipo_habitacion
        INNER JOIN estado_habitacion eh ON h.id_estado_habitacion = eh.id_estado_habitacion
        INNER JOIN propietario pr ON p.id_propietario = pr.id_propietario
        WHERE eh.nombre = 'Disponible'
          AND (@id_distrito IS NULL OR p.id_distrito = @id_distrito)
          AND (@precio_max IS NULL OR h.precio_mensual <= @precio_max)
          AND (@bano_propio IS NULL OR h.bano_propio = @bano_propio)
        ORDER BY h.precio_mensual ASC
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS ErrorMensaje
    END CATCH
END
GO

-- D2. Sotelo Armas, Diana: Reporte de reputación de propietarios verificados (HAVING + Subconsulta IN + TRY/CATCH)
CREATE PROCEDURE dbo.sp_reputacion_propietarios
    @calificacion_minima DECIMAL(3,2) = 4.0
AS
BEGIN
    BEGIN TRY
        SELECT pr.id_propietario,
               pr.nombres + ' ' + pr.apellidos AS propietario,
               COUNT(r.id_resenia) AS total_resenias,
               CAST(AVG(CAST(r.calificacion AS DECIMAL(4,2))) AS DECIMAL(4,2)) AS promedio_calificacion
        FROM propietario pr
        INNER JOIN propiedad p ON pr.id_propietario = p.id_propietario
        INNER JOIN habitacion h ON p.id_propiedad = h.id_propiedad
        INNER JOIN solicitud_alquiler s ON h.id_habitacion = s.id_habitacion
        INNER JOIN contrato c ON s.id_solicitud = c.id_solicitud
        INNER JOIN resenia r ON c.id_contrato = r.id_contrato
        INNER JOIN tipo_resenia tr ON r.id_tipo_resenia = tr.id_tipo_resenia
        WHERE tr.nombre IN ('Sobre la habitación', 'Sobre el propietario')
          AND pr.id_propietario IN (SELECT id_propietario FROM propietario WHERE verificado = 1)
        GROUP BY pr.id_propietario, pr.nombres, pr.apellidos
        HAVING AVG(CAST(r.calificacion AS DECIMAL(4,2))) >= @calificacion_minima
        ORDER BY promedio_calificacion DESC
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS ErrorMensaje
    END CATCH
END
GO

-- D3. Sotelo Armas, Diana: Vista consolidada de oferta de habitaciones disponibles
CREATE VIEW dbo.vw_oferta_habitaciones
AS
SELECT h.id_habitacion,
       d.nombre AS distrito,
       p.direccion,
       th.nombre AS tipo_habitacion,
       h.precio_mensual,
       dbo.fn_costo_real_mensual(h.id_habitacion) AS costo_real_mensual,
       ISNULL((SELECT CAST(AVG(CAST(r.calificacion AS DECIMAL(4,2))) AS DECIMAL(4,2))
               FROM solicitud_alquiler sa
               INNER JOIN contrato c ON sa.id_solicitud = c.id_solicitud
               INNER JOIN resenia r ON c.id_contrato = r.id_contrato
               WHERE sa.id_habitacion = h.id_habitacion), 0) AS calificacion_promedio
FROM habitacion h
INNER JOIN propiedad p ON h.id_propiedad = p.id_propiedad
INNER JOIN distrito d ON p.id_distrito = d.id_distrito
INNER JOIN tipo_habitacion th ON h.id_tipo_habitacion = th.id_tipo_habitacion
INNER JOIN estado_habitacion eh ON h.id_estado_habitacion = eh.id_estado_habitacion
WHERE eh.nombre = 'Disponible'
GO

-- J1. Lescano Luna, Jharinara: Registro validado de solicitud de alquiler (Transacción + TRY/CATCH)
CREATE PROCEDURE dbo.sp_registrar_solicitud
    @id_estudiante INT,
    @id_habitacion INT
AS
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION

        IF NOT EXISTS (
            SELECT 1 FROM habitacion h
            INNER JOIN estado_habitacion eh ON h.id_estado_habitacion = eh.id_estado_habitacion
            WHERE h.id_habitacion = @id_habitacion AND eh.nombre = 'Disponible'
        )
        BEGIN
            ROLLBACK TRANSACTION
            SELECT 'La habitación no se encuentra disponible.' AS Mensaje
            RETURN
        END

        IF EXISTS (
            SELECT 1 FROM solicitud_alquiler sa
            INNER JOIN estado_solicitud es ON sa.id_estado_solicitud = es.id_estado_solicitud
            WHERE sa.id_estudiante = @id_estudiante AND sa.id_habitacion = @id_habitacion AND es.nombre = 'Pendiente'
        )
        BEGIN
            ROLLBACK TRANSACTION
            SELECT 'Ya existe una solicitud pendiente para esta habitación.' AS Mensaje
            RETURN
        END

        INSERT INTO solicitud_alquiler (id_estudiante, id_habitacion, id_estado_solicitud)
        VALUES (@id_estudiante, @id_habitacion, 1)

        COMMIT TRANSACTION
        SELECT 'Solicitud registrada correctamente.' AS Mensaje
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION
        SELECT ERROR_MESSAGE() AS ErrorMensaje
    END CATCH
END
GO

-- J3. Lescano Luna, Jharinara: Registro validado de pago mensual (TRY/CATCH)
CREATE PROCEDURE dbo.sp_registrar_pago
    @id_contrato INT,
    @monto DECIMAL(8,2),
    @id_metodo_pago TINYINT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (
            SELECT 1 FROM contrato c
            INNER JOIN estado_contrato ec ON c.id_estado_contrato = ec.id_estado_contrato
            WHERE c.id_contrato = @id_contrato AND ec.nombre = 'Activo'
        )
        BEGIN
            SELECT 'El contrato no existe o no está activo.' AS Mensaje
            RETURN
        END

        IF @monto <= 0
        BEGIN
            SELECT 'El monto del pago debe ser mayor que cero.' AS Mensaje
            RETURN
        END

        INSERT INTO pago (id_contrato, monto, id_metodo_pago, id_estado_pago)
        VALUES (@id_contrato, @monto, @id_metodo_pago, 1)

        SELECT 'Pago registrado correctamente.' AS Mensaje
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS ErrorMensaje
    END CATCH
END
GO

-- L1. Primo Osorio, Leonardo: Aprobación de solicitud y generación de contrato (Transacción + TRY/CATCH)
CREATE PROCEDURE dbo.sp_aprobar_solicitud
    @id_solicitud INT,
    @fecha_inicio DATE,
    @duracion_meses SMALLINT
AS
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION

        DECLARE @id_habitacion INT, @precio DECIMAL(8,2)

        SELECT @id_habitacion = sa.id_habitacion, @precio = h.precio_mensual
        FROM solicitud_alquiler sa
        INNER JOIN habitacion h ON sa.id_habitacion = h.id_habitacion
        INNER JOIN estado_solicitud es ON sa.id_estado_solicitud = es.id_estado_solicitud
        WHERE sa.id_solicitud = @id_solicitud AND es.nombre = 'Pendiente'

        IF @id_habitacion IS NULL
        BEGIN
            ROLLBACK TRANSACTION
            SELECT 'La solicitud no existe o no está en estado Pendiente.' AS Mensaje
            RETURN
        END

        UPDATE solicitud_alquiler SET id_estado_solicitud = 2 WHERE id_solicitud = @id_solicitud

        INSERT INTO contrato (id_solicitud, fecha_inicio, duracion_meses, monto_mensual, id_estado_contrato)
        VALUES (@id_solicitud, @fecha_inicio, @duracion_meses, @precio, 1)

        UPDATE habitacion SET id_estado_habitacion = 2 WHERE id_habitacion = @id_habitacion

        UPDATE solicitud_alquiler
        SET id_estado_solicitud = 3
        WHERE id_habitacion = @id_habitacion AND id_solicitud <> @id_solicitud AND id_estado_solicitud = 1

        COMMIT TRANSACTION
        SELECT 'Solicitud aprobada y contrato generado.' AS Mensaje
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION
        SELECT ERROR_MESSAGE() AS ErrorMensaje
    END CATCH
END
GO

-- L2. Primo Osorio, Leonardo: Reporte de puntualidad de inquilinos (CURSOR + IF-ELSE + TRY/CATCH)
CREATE PROCEDURE dbo.sp_reporte_puntualidad
AS
BEGIN
    BEGIN TRY
        DECLARE @id_estudiante INT,
                @estudiante VARCHAR(165),
                @pagos_confirmados INT,
                @pagos_rechazados INT,
                @total_pagado DECIMAL(10,2),
                @clasificacion VARCHAR(30)

        CREATE TABLE #ResumenPuntualidad (
            id_estudiante INT,
            estudiante VARCHAR(165),
            pagos_confirmados INT,
            pagos_rechazados INT,
            total_pagado DECIMAL(10,2),
            clasificacion VARCHAR(30)
        )

        DECLARE cur_puntualidad CURSOR FOR
            SELECT e.id_estudiante,
                   e.nombres + ' ' + e.apellidos,
                   SUM(CASE WHEN ep.nombre = 'Confirmado' THEN 1 ELSE 0 END),
                   SUM(CASE WHEN ep.nombre = 'Rechazado' THEN 1 ELSE 0 END),
                   ISNULL(SUM(CASE WHEN ep.nombre = 'Confirmado' THEN pg.monto ELSE 0 END), 0)
            FROM estudiante e
            INNER JOIN solicitud_alquiler sa ON e.id_estudiante = sa.id_estudiante
            INNER JOIN contrato c ON sa.id_solicitud = c.id_solicitud
            INNER JOIN pago pg ON c.id_contrato = pg.id_contrato
            INNER JOIN estado_pago ep ON pg.id_estado_pago = ep.id_estado_pago
            GROUP BY e.id_estudiante, e.nombres, e.apellidos

        OPEN cur_puntualidad
        FETCH NEXT FROM cur_puntualidad INTO @id_estudiante, @estudiante, @pagos_confirmados, @pagos_rechazados, @total_pagado

        WHILE @@FETCH_STATUS = 0
        BEGIN
            IF @pagos_rechazados = 0 AND @pagos_confirmados >= 4
                SET @clasificacion = 'Inquilino Excelente'
            ELSE IF @pagos_rechazados = 0 AND @pagos_confirmados >= 1
                SET @clasificacion = 'Inquilino Puntual'
            ELSE
                SET @clasificacion = 'Inquilino con Observaciones'

            INSERT INTO #ResumenPuntualidad
            VALUES (@id_estudiante, @estudiante, @pagos_confirmados, @pagos_rechazados, @total_pagado, @clasificacion)

            FETCH NEXT FROM cur_puntualidad INTO @id_estudiante, @estudiante, @pagos_confirmados, @pagos_rechazados, @total_pagado
        END

        CLOSE cur_puntualidad
        DEALLOCATE cur_puntualidad

        SELECT * FROM #ResumenPuntualidad ORDER BY pagos_confirmados DESC
        DROP TABLE #ResumenPuntualidad
    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('global', 'cur_puntualidad') >= 0
        BEGIN
            CLOSE cur_puntualidad
            DEALLOCATE cur_puntualidad
        END
        SELECT ERROR_MESSAGE() AS ErrorMensaje
    END CATCH
END
GO

-- L3. Primo Osorio, Leonardo: Trigger de control para reseñas solo en contratos finalizados (AFTER INSERT)
CREATE TRIGGER trg_resenia_control
ON resenia
AFTER INSERT
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM inserted i
        INNER JOIN contrato c ON i.id_contrato = c.id_contrato
        INNER JOIN estado_contrato ec ON c.id_estado_contrato = ec.id_estado_contrato
        WHERE ec.nombre <> 'Finalizado'
    )
    BEGIN
        ROLLBACK TRANSACTION
        PRINT 'Solo se permiten reseñas sobre contratos en estado Finalizado.'
    END
END
GO

-- R1. Rojas Tomas, Leonard: Historial de cumplimiento del inquilino (Subconsultas correlacionadas + TRY/CATCH)
CREATE PROCEDURE dbo.sp_historial_inquilino
    @id_estudiante INT
AS
BEGIN
    BEGIN TRY
        SELECT e.id_estudiante,
               e.nombres + ' ' + e.apellidos AS estudiante,
               u.nombre AS universidad,
               (SELECT COUNT(*)
                FROM solicitud_alquiler sa
                INNER JOIN contrato c ON sa.id_solicitud = c.id_solicitud
                WHERE sa.id_estudiante = e.id_estudiante) AS contratos_totales,
               (SELECT COUNT(*)
                FROM solicitud_alquiler sa
                INNER JOIN contrato c ON sa.id_solicitud = c.id_solicitud
                INNER JOIN pago pg ON c.id_contrato = pg.id_contrato
                INNER JOIN estado_pago ep ON pg.id_estado_pago = ep.id_estado_pago
                WHERE sa.id_estudiante = e.id_estudiante AND ep.nombre = 'Confirmado') AS pagos_confirmados,
               ISNULL((SELECT CAST(AVG(CAST(r.calificacion AS DECIMAL(4,2))) AS DECIMAL(4,2))
                       FROM solicitud_alquiler sa
                       INNER JOIN contrato c ON sa.id_solicitud = c.id_solicitud
                       INNER JOIN resenia r ON c.id_contrato = r.id_contrato
                       INNER JOIN tipo_resenia tr ON r.id_tipo_resenia = tr.id_tipo_resenia
                       WHERE sa.id_estudiante = e.id_estudiante AND tr.nombre = 'Sobre el estudiante'), 0) AS calificacion_como_inquilino
        FROM estudiante e
        INNER JOIN universidad u ON e.id_universidad = u.id_universidad
        WHERE e.id_estudiante = @id_estudiante
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS ErrorMensaje
    END CATCH
END
GO

-- R2. Rojas Tomas, Leonard: Reporte de ingresos confirmados por propietario y año (HAVING + Subconsulta + TRY/CATCH)
CREATE PROCEDURE dbo.sp_ingresos_propietarios
    @anio INT
AS
BEGIN
    BEGIN TRY
        SELECT pr.id_propietario,
               pr.nombres + ' ' + pr.apellidos AS propietario,
               COUNT(pg.id_pago) AS pagos_confirmados,
               SUM(pg.monto) AS ingreso_total
        FROM propietario pr
        INNER JOIN propiedad p ON pr.id_propietario = p.id_propietario
        INNER JOIN habitacion h ON p.id_propiedad = h.id_propiedad
        INNER JOIN solicitud_alquiler sa ON h.id_habitacion = sa.id_habitacion
        INNER JOIN contrato c ON sa.id_solicitud = c.id_solicitud
        INNER JOIN pago pg ON c.id_contrato = pg.id_contrato
        INNER JOIN estado_pago ep ON pg.id_estado_pago = ep.id_estado_pago
        WHERE ep.nombre = 'Confirmado'
          AND YEAR(pg.fecha_pago) = @anio
        GROUP BY pr.id_propietario, pr.nombres, pr.apellidos
        HAVING SUM(pg.monto) >= (
            SELECT AVG(monto) FROM pago WHERE id_estado_pago = 2
        )
        ORDER BY ingreso_total DESC
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS ErrorMensaje
    END CATCH
END
GO


/* =====================================================================
   PARTE 2: EJECUCIÓN DE LAS 15 CONSULTAS (SOMBREAR UNA A UNA PARA CAPTURA)
   ===================================================================== */

-- B1. Trigger histórico de precios (Brayan)
UPDATE habitacion SET precio_mensual = 780.00 WHERE id_habitacion = 1;
SELECT * FROM historial_precio_habitacion;
GO

-- B2. Función escalar de costo real mensual (Brayan)
SELECT id_habitacion, precio_mensual, dbo.fn_costo_real_mensual(id_habitacion) AS costo_real_mensual
FROM habitacion;
GO

-- B3. Reporte de distritos con precio mayor al promedio general (Brayan)
EXEC dbo.sp_reporte_distritos_caros;
GO

-- D1. Búsqueda parametrizada de habitaciones disponibles (Diana)
EXEC dbo.sp_buscar_habitaciones @id_distrito = 1, @precio_max = 800.00, @bano_propio = 1;
GO

-- D2. Reporte de reputación de propietarios (Diana)
EXEC dbo.sp_reputacion_propietarios @calificacion_minima = 4.0;
GO

-- D3. Vista consolidada de oferta de habitaciones (Diana)
SELECT * FROM dbo.vw_oferta_habitaciones;
GO

-- J1. Registrar solicitud de alquiler validada (Jharinara)
EXEC dbo.sp_registrar_solicitud @id_estudiante = 1, @id_habitacion = 1;
SELECT * FROM solicitud_alquiler;
GO

-- J2. Consulta analítica: Solicitudes aprobadas por universidad (Jharinara)
SELECT u.nombre AS universidad,
       COUNT(sa.id_solicitud) AS total_solicitudes_aprobadas
FROM universidad u
INNER JOIN estudiante e ON u.id_universidad = e.id_universidad
INNER JOIN solicitud_alquiler sa ON e.id_estudiante = sa.id_estudiante
INNER JOIN estado_solicitud es ON sa.id_estado_solicitud = es.id_estado_solicitud
WHERE es.nombre = 'Aprobada'
GROUP BY u.nombre
HAVING COUNT(sa.id_solicitud) >= 1
ORDER BY total_solicitudes_aprobadas DESC;
GO

-- J3. Registrar pago validado (Jharinara)
EXEC dbo.sp_registrar_pago @id_contrato = 4, @monto = 520.00, @id_metodo_pago = 2;
SELECT * FROM pago WHERE id_contrato = 4;
GO

-- L1. Aprobación de solicitud y generación de contrato (Leonardo) -> Ejecutar al final de las capturas
EXEC dbo.sp_aprobar_solicitud @id_solicitud = 5, @fecha_inicio = '2026-12-01', @duracion_meses = 6;
SELECT * FROM contrato;
GO

-- L2. Reporte de puntualidad de inquilinos con Cursor e IF-ELSE (Leonardo)
EXEC dbo.sp_reporte_puntualidad;
GO

-- L3. Trigger de control de reseñas (Leonardo) -> Muestra el mensaje de bloqueo en contrato activo
INSERT INTO resenia (id_contrato, id_tipo_resenia, calificacion, comentario)
VALUES (4, 1, 5, 'Prueba de bloqueo en contrato activo');
GO

-- R1. Historial de cumplimiento del inquilino (Leonard)
EXEC dbo.sp_historial_inquilino @id_estudiante = 1;
GO

-- R2. Reporte de ingresos confirmados por propietario y año (Leonard)
EXEC dbo.sp_ingresos_propietarios @anio = 2026;
GO

-- R3. Consulta analítica: Habitaciones sin contrato con NOT EXISTS (Leonard)
SELECT h.id_habitacion, d.nombre AS distrito, p.direccion, h.precio_mensual
FROM habitacion h
INNER JOIN propiedad p ON h.id_propiedad = p.id_propiedad
INNER JOIN distrito d ON p.id_distrito = d.id_distrito
WHERE NOT EXISTS (
    SELECT 1
    FROM solicitud_alquiler sa
    INNER JOIN contrato c ON sa.id_solicitud = c.id_solicitud
    WHERE sa.id_habitacion = h.id_habitacion
)
ORDER BY h.precio_mensual ASC;
GO
