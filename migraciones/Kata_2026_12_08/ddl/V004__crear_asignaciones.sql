CREATE TABLE asignaciones (
    id_asignacion    UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    id_evaluacion    UUID        NOT NULL REFERENCES evaluaciones (id_evaluacion) ON DELETE CASCADE,
    id_candidato     UUID        NOT NULL REFERENCES usuarios (id_usuario),
    id_estado        SMALLINT    NOT NULL REFERENCES estados_asignacion (id_estado),
    fecha_asignacion TIMESTAMPTZ NOT NULL DEFAULT now(),
    fecha_inicio     TIMESTAMPTZ,
    fecha_fin        TIMESTAMPTZ,
    CONSTRAINT uq_asignaciones_candidato UNIQUE (id_evaluacion, id_candidato),
    CONSTRAINT ck_asignaciones_fechas CHECK (fecha_fin IS NULL OR fecha_fin >= fecha_inicio)
);

CREATE INDEX ix_asignaciones_candidato ON asignaciones (id_candidato);
