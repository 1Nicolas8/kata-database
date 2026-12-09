-- Validaciones del esquema. Se ejecutan en una transacción que se revierte al final.
-- Uso: psql -v ON_ERROR_STOP=1 -d <base> -f validaciones/validar_esquema.sql

BEGIN;

-- Catálogos cargados
DO $$
BEGIN
    ASSERT (SELECT count(*) FROM roles) = 2, 'roles debe tener 2 registros';
    ASSERT (SELECT count(*) FROM estados_asignacion) = 3, 'estados_asignacion debe tener 3 registros';
    ASSERT (SELECT count(*) FROM estados_envio) = 4, 'estados_envio debe tener 4 registros';
    ASSERT (SELECT count(*) FROM lenguajes WHERE activo) = 3, 'debe haber 3 lenguajes activos';
END $$;

-- Datos base para las pruebas
INSERT INTO usuarios (id_usuario, id_rol, nombre, correo, hash_contrasena) VALUES
    ('00000000-0000-0000-0000-000000000001', 1, 'Admin', 'admin@ejemplo.com', 'hash'),
    ('00000000-0000-0000-0000-000000000002', 2, 'Candidato', 'candidato@ejemplo.com', 'hash');

INSERT INTO evaluaciones (id_evaluacion, nombre, descripcion, tiempo_limite_min, cantidad_preguntas, creado_por) VALUES
    ('00000000-0000-0000-0000-000000000010', 'Con envíos', 'Evaluación con envíos', 60, 1, '00000000-0000-0000-0000-000000000001'),
    ('00000000-0000-0000-0000-000000000011', 'Sin envíos', 'Evaluación sin envíos', 60, 1, '00000000-0000-0000-0000-000000000001');

INSERT INTO preguntas (id_pregunta, id_evaluacion, titulo, descripcion, puntaje, orden) VALUES
    ('00000000-0000-0000-0000-000000000020', '00000000-0000-0000-0000-000000000010', 'Máximo', 'Retornar el máximo', 10, 1),
    ('00000000-0000-0000-0000-000000000021', '00000000-0000-0000-0000-000000000011', 'Mínimo', 'Retornar el mínimo', 10, 1);

INSERT INTO casos_prueba (id_pregunta, entrada, salida_esperada, orden) VALUES
    ('00000000-0000-0000-0000-000000000021', '[3,5,1]', '1', 1);

INSERT INTO asignaciones (id_asignacion, id_evaluacion, id_candidato, id_estado) VALUES
    ('00000000-0000-0000-0000-000000000030', '00000000-0000-0000-0000-000000000010', '00000000-0000-0000-0000-000000000002', 2),
    ('00000000-0000-0000-0000-000000000031', '00000000-0000-0000-0000-000000000011', '00000000-0000-0000-0000-000000000002', 1);

INSERT INTO envios (id_asignacion, id_pregunta, id_lenguaje, id_estado, codigo_fuente, casos_exitosos, casos_totales, puntaje_obtenido) VALUES
    ('00000000-0000-0000-0000-000000000030', '00000000-0000-0000-0000-000000000020', 3, 1, 'print(8)', 1, 1, 10);

-- El correo es único sin distinguir mayúsculas
DO $$
BEGIN
    INSERT INTO usuarios (id_rol, nombre, correo, hash_contrasena)
    VALUES (2, 'Duplicado', 'ADMIN@ejemplo.com', 'hash');
    RAISE EXCEPTION 'se permitió un correo duplicado';
EXCEPTION WHEN unique_violation THEN NULL;
END $$;

-- El tiempo límite debe ser mayor a cero
DO $$
BEGIN
    INSERT INTO evaluaciones (nombre, descripcion, tiempo_limite_min, cantidad_preguntas, creado_por)
    VALUES ('Inválida', 'Tiempo cero', 0, 1, '00000000-0000-0000-0000-000000000001');
    RAISE EXCEPTION 'se permitió un tiempo límite de cero';
EXCEPTION WHEN check_violation THEN NULL;
END $$;

-- Un candidato no puede tener la misma evaluación asignada dos veces
DO $$
BEGIN
    INSERT INTO asignaciones (id_evaluacion, id_candidato, id_estado)
    VALUES ('00000000-0000-0000-0000-000000000010', '00000000-0000-0000-0000-000000000002', 1);
    RAISE EXCEPTION 'se permitió una asignación duplicada';
EXCEPTION WHEN unique_violation THEN NULL;
END $$;

-- Los casos exitosos no pueden superar a los casos totales
DO $$
BEGIN
    INSERT INTO envios (id_asignacion, id_pregunta, id_lenguaje, id_estado, codigo_fuente, casos_exitosos, casos_totales, puntaje_obtenido)
    VALUES ('00000000-0000-0000-0000-000000000030', '00000000-0000-0000-0000-000000000020', 3, 1, 'x', 2, 1, 0);
    RAISE EXCEPTION 'se permitieron más casos exitosos que totales';
EXCEPTION WHEN check_violation THEN NULL;
END $$;

-- RN-008: una evaluación con envíos no se puede eliminar
DO $$
BEGIN
    DELETE FROM evaluaciones WHERE id_evaluacion = '00000000-0000-0000-0000-000000000010';
    RAISE EXCEPTION 'se eliminó una evaluación con envíos';
EXCEPTION WHEN foreign_key_violation THEN NULL;
END $$;

-- Una evaluación sin envíos se elimina junto con sus preguntas, casos y asignaciones
DO $$
BEGIN
    DELETE FROM evaluaciones WHERE id_evaluacion = '00000000-0000-0000-0000-000000000011';
    ASSERT NOT EXISTS (SELECT 1 FROM preguntas WHERE id_evaluacion = '00000000-0000-0000-0000-000000000011'),
        'quedaron preguntas huérfanas';
    ASSERT NOT EXISTS (SELECT 1 FROM asignaciones WHERE id_evaluacion = '00000000-0000-0000-0000-000000000011'),
        'quedaron asignaciones huérfanas';
    ASSERT NOT EXISTS (SELECT 1 FROM casos_prueba WHERE id_pregunta = '00000000-0000-0000-0000-000000000021'),
        'quedaron casos de prueba huérfanos';
END $$;

-- La plantilla de código es opcional y no puede superar los 20 000 caracteres
DO $$
DECLARE
    v_pregunta UUID;
BEGIN
    SELECT id_pregunta INTO v_pregunta FROM preguntas LIMIT 1;
    IF v_pregunta IS NULL THEN
        RETURN;
    END IF;
    INSERT INTO pregunta_lenguajes (id_pregunta, id_lenguaje, plantilla_codigo) VALUES (v_pregunta, 1, repeat('x', 20001));
    RAISE EXCEPTION 'se aceptó una plantilla de más de 20 000 caracteres';
EXCEPTION WHEN check_violation THEN NULL;
END $$;

-- Cada asignación guarda cuándo el candidato aceptó el aviso de grabación y el enlace a su grabación
DO $$
BEGIN
    ASSERT (SELECT count(*) FROM information_schema.columns
            WHERE table_name = 'asignaciones'
              AND column_name IN ('fecha_aceptacion_grabacion', 'url_grabacion')) = 2,
        'faltan las columnas de grabación en asignaciones';
END $$;

\echo 'Validaciones del esquema: OK'

ROLLBACK;
