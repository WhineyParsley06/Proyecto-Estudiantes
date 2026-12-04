-- Datos ficticios: acceso público exclusivamente de lectura.
ALTER TABLE public.cursos ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.estudiantes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.matriculas ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.cursos, public.estudiantes, public.matriculas FROM anon, authenticated;
GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT SELECT (id_curso, codigo, nombre) ON public.cursos TO anon, authenticated;
GRANT SELECT (id_estudiante, nombres, apellidos, correo) ON public.estudiantes TO anon, authenticated;
GRANT SELECT (id_matricula, id_estudiante, id_curso, ultimo_acceso) ON public.matriculas TO anon, authenticated;
CREATE POLICY lectura_cursos_web ON public.cursos FOR SELECT TO anon, authenticated USING (true);
CREATE POLICY lectura_estudiantes_web ON public.estudiantes FOR SELECT TO anon, authenticated USING (true);
CREATE POLICY lectura_matriculas_web ON public.matriculas FOR SELECT TO anon, authenticated
USING (ultimo_acceso IS NULL OR DATE '2026-11-15' - ultimo_acceso > 14);
CREATE VIEW public.estudiantes_inactivos WITH (security_invoker = true) AS
SELECT m.id_matricula, e.id_estudiante,
       e.nombres || ' ' || e.apellidos AS nombre,
       e.correo, c.id_curso, c.codigo, c.nombre AS curso,
       m.ultimo_acceso,
       DATE '2026-11-15' - m.ultimo_acceso AS dias_sin_ingresar,
       m.ultimo_acceso IS NULL AS nunca_ingreso
FROM public.matriculas m
JOIN public.estudiantes e ON e.id_estudiante = m.id_estudiante
JOIN public.cursos c ON c.id_curso = m.id_curso
WHERE m.ultimo_acceso IS NULL
   OR DATE '2026-11-15' - m.ultimo_acceso > 14;
REVOKE ALL ON public.estudiantes_inactivos FROM anon, authenticated;
GRANT SELECT ON public.estudiantes_inactivos TO anon, authenticated;
NOTIFY pgrst, 'reload schema';
