-- Esquema relacional para la prueba de selección de Univirtual.
-- Los CSV de origen son datos simulados proporcionados para el ejercicio.

CREATE TABLE public.cursos (
    id_curso INTEGER PRIMARY KEY,
    codigo TEXT NOT NULL UNIQUE,
    nombre TEXT NOT NULL,
    programa TEXT NOT NULL,
    docente TEXT NOT NULL
);

CREATE TABLE public.estudiantes (
    id_estudiante INTEGER PRIMARY KEY,
    nombres TEXT NOT NULL,
    apellidos TEXT NOT NULL,
    correo TEXT NOT NULL,
    ciudad TEXT NOT NULL
);

CREATE TABLE public.matriculas (
    id_matricula INTEGER PRIMARY KEY,
    id_estudiante INTEGER NOT NULL REFERENCES public.estudiantes (id_estudiante),
    id_curso INTEGER NOT NULL REFERENCES public.cursos (id_curso),
    fecha_matricula DATE NOT NULL,
    ultimo_acceso DATE,
    nota_actual NUMERIC(3, 1)
);

CREATE INDEX matriculas_id_estudiante_idx ON public.matriculas (id_estudiante);
CREATE INDEX matriculas_id_curso_idx ON public.matriculas (id_curso);

ALTER TABLE public.cursos ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.estudiantes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.matriculas ENABLE ROW LEVEL SECURITY;

-- No se expone acceso directo a las tablas. La web recibirá solo los permisos
-- de lectura necesarios cuando se prepare la consulta de la prueba.
REVOKE ALL ON TABLE public.cursos, public.estudiantes, public.matriculas
    FROM anon, authenticated;

COMMENT ON TABLE public.cursos IS 'Cursos incluidos en los CSV simulados de la prueba.';
COMMENT ON TABLE public.estudiantes IS 'Estudiantes incluidos en los CSV simulados de la prueba.';
COMMENT ON TABLE public.matriculas IS 'Matrículas, accesos y notas incluidos en los CSV simulados.';
