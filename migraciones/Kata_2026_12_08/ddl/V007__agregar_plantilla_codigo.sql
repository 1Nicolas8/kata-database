-- Código inicial que el administrador define para cada lenguaje permitido de una pregunta.
-- Si es NULL, el candidato recibe una plantilla genérica del lenguaje.
ALTER TABLE pregunta_lenguajes
    ADD COLUMN plantilla_codigo TEXT,
    ADD CONSTRAINT ck_pregunta_lenguajes_plantilla CHECK (plantilla_codigo IS NULL OR char_length(plantilla_codigo) <= 20000);
