CREATE TABLE evaluaciones (
    id_evaluacion      UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
    nombre             VARCHAR(150) NOT NULL,
    descripcion        TEXT         NOT NULL,
    tiempo_limite_min  SMALLINT     NOT NULL CHECK (tiempo_limite_min > 0),
    cantidad_preguntas SMALLINT     NOT NULL CHECK (cantidad_preguntas > 0),
    activo             BOOLEAN      NOT NULL DEFAULT TRUE,
    creado_por         UUID         NOT NULL REFERENCES usuarios (id_usuario),
    fecha_creacion     TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE TABLE preguntas (
    id_pregunta   UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
    id_evaluacion UUID         NOT NULL REFERENCES evaluaciones (id_evaluacion) ON DELETE CASCADE,
    titulo        VARCHAR(150) NOT NULL,
    descripcion   TEXT         NOT NULL,
    puntaje       SMALLINT     NOT NULL CHECK (puntaje > 0),
    orden         SMALLINT     NOT NULL CHECK (orden > 0),
    CONSTRAINT uq_preguntas_orden UNIQUE (id_evaluacion, orden)
);

CREATE TABLE casos_prueba (
    id_caso         UUID     PRIMARY KEY DEFAULT gen_random_uuid(),
    id_pregunta     UUID     NOT NULL REFERENCES preguntas (id_pregunta) ON DELETE CASCADE,
    entrada         TEXT     NOT NULL DEFAULT '',
    salida_esperada TEXT     NOT NULL,
    es_oculto       BOOLEAN  NOT NULL DEFAULT FALSE,
    orden           SMALLINT NOT NULL CHECK (orden > 0),
    CONSTRAINT uq_casos_prueba_orden UNIQUE (id_pregunta, orden)
);

CREATE TABLE pregunta_lenguajes (
    id_pregunta UUID        NOT NULL REFERENCES preguntas (id_pregunta) ON DELETE CASCADE,
    id_lenguaje SMALLINT    NOT NULL REFERENCES lenguajes (id_lenguaje),
    PRIMARY KEY (id_pregunta, id_lenguaje)
);
