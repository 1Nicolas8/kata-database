CREATE TABLE envios (
    id_envio           UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
    id_asignacion      UUID         NOT NULL REFERENCES asignaciones (id_asignacion),
    id_pregunta        UUID         NOT NULL REFERENCES preguntas (id_pregunta),
    id_lenguaje        SMALLINT     NOT NULL REFERENCES lenguajes (id_lenguaje),
    id_estado          SMALLINT     NOT NULL REFERENCES estados_envio (id_estado),
    codigo_fuente      TEXT         NOT NULL,
    salida_compilacion TEXT,
    casos_exitosos     SMALLINT     NOT NULL CHECK (casos_exitosos >= 0),
    casos_totales      SMALLINT     NOT NULL CHECK (casos_totales >= 0),
    puntaje_obtenido   NUMERIC(6,2) NOT NULL CHECK (puntaje_obtenido >= 0),
    fecha_envio        TIMESTAMPTZ  NOT NULL DEFAULT now(),
    CONSTRAINT ck_envios_casos CHECK (casos_exitosos <= casos_totales)
);

CREATE INDEX ix_envios_ultimo ON envios (id_asignacion, id_pregunta, fecha_envio DESC);

CREATE TABLE resultados_casos (
    id_envio        UUID    NOT NULL REFERENCES envios (id_envio) ON DELETE CASCADE,
    id_caso         UUID    NOT NULL REFERENCES casos_prueba (id_caso),
    exitoso         BOOLEAN NOT NULL,
    salida_obtenida TEXT,
    error           TEXT,
    tiempo_ms       INTEGER CHECK (tiempo_ms >= 0),
    PRIMARY KEY (id_envio, id_caso)
);
