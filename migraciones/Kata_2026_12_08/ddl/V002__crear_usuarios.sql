CREATE TABLE usuarios (
    id_usuario      UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
    id_rol          SMALLINT     NOT NULL REFERENCES roles (id_rol),
    nombre          VARCHAR(120) NOT NULL,
    correo          VARCHAR(254) NOT NULL,
    hash_contrasena VARCHAR(100) NOT NULL,
    activo          BOOLEAN      NOT NULL DEFAULT TRUE,
    fecha_creacion  TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX uq_usuarios_correo ON usuarios (lower(correo));
