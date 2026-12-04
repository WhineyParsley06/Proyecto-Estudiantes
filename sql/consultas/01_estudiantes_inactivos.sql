-- Corte fijo del enunciado: 15 de noviembre de 2026.
-- Si nunca ingresó, días sin ingresar queda NULL; no existe último acceso.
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
   OR DATE '2026-11-15' - m.ultimo_acceso > 14
ORDER BY c.id_curso, e.apellidos, e.nombres, m.id_matricula;
