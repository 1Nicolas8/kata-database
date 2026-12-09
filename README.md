# kata-database

> Documentación central del proyecto: **[kata-documentation](https://github.com/1Nicolas8/kata-documentation)**

Versionamiento del esquema PostgreSQL de la Plataforma de Evaluación Técnica. Las migraciones se ejecutan con [Flyway](https://documentation.red-gate.com/flyway), que registra en la tabla `flyway_schema_history` qué scripts se aplicaron en cada ambiente.

## Estructura

```
migraciones/
└── Kata_AAAA_MM_DD/          Una carpeta por entrega
    ├── ddl/                  Estructura: tablas, índices y restricciones
    └── dml/                  Datos: catálogos y cargas iniciales
validaciones/
└── validar_esquema.sql       Pruebas del esquema (se revierten al terminar)
flyway.toml                   Configuración de Flyway, sin credenciales
```

## Convención de nombres

```
V<NNN>__<descripcion>.sql
```

- `NNN` es un número consecutivo único en todo el repositorio. Flyway ordena y registra las migraciones por esa versión, por lo que no puede repetirse entre carpetas; la fecha de la entrega está en el nombre de la carpeta.
- Dentro de una entrega, las migraciones DDL se numeran antes que las DML, para que la estructura exista antes de cargar datos.
- Una migración aplicada en un ambiente compartido no se modifica: los cambios posteriores se hacen con una nueva migración.

## Requisitos

- Docker
- PostgreSQL 18

## Ejecución local

La conexión se define con variables de entorno:

| Variable | Ejemplo |
|---|---|
| `FLYWAY_URL` | `jdbc:postgresql://host.docker.internal:5432/kata_local` |
| `FLYWAY_USER` | usuario de la base de datos |
| `FLYWAY_PASSWORD` | contraseña del usuario |

```bash
createdb kata_local

docker run --rm \
  -e FLYWAY_URL -e FLYWAY_USER -e FLYWAY_PASSWORD \
  -v "$PWD:/flyway/project" -w /flyway/project \
  flyway/flyway:11.20.3 -configFiles=flyway.toml migrate

psql -v ON_ERROR_STOP=1 -d kata_local -f validaciones/validar_esquema.sql
```

Comandos útiles de Flyway: `info` (estado de las migraciones), `validate` (verifica que los scripts aplicados no hayan cambiado) y `migrate` (aplica las pendientes).
