-- La sesión de resolución se graba con aviso previo: se registra cuándo el candidato aceptó el aviso
-- y, cuando existe, el enlace a la grabación en la herramienta de observabilidad.
ALTER TABLE asignaciones
    ADD COLUMN fecha_aceptacion_grabacion TIMESTAMPTZ,
    ADD COLUMN url_grabacion VARCHAR(500);
