CREATE TABLE roles (
    id_rol SMALLINT PRIMARY KEY,
    nombre VARCHAR(60) NOT NULL
);

CREATE TABLE lenguajes (
    id_lenguaje SMALLINT PRIMARY KEY,
    nombre      VARCHAR(40) NOT NULL,
    version     VARCHAR(20) NOT NULL,
    plantilla   TEXT        NOT NULL,
    activo      BOOLEAN     NOT NULL DEFAULT TRUE
);

CREATE TABLE estados_asignacion (
    id_estado SMALLINT PRIMARY KEY,
    nombre    VARCHAR(40) NOT NULL
);

CREATE TABLE estados_envio (
    id_estado SMALLINT PRIMARY KEY,
    nombre    VARCHAR(60) NOT NULL
);
