-- Denominador: todas las matrículas del curso. Los IDs se conservan.
-- Una nota NULL no implica riesgo por nota, pero sí puede haber inactividad.
WITH resumen AS (
    SELECT c.id_curso, c.codigo, c.nombre AS curso,
           COUNT(m.id_matricula) AS matriculados,
           COUNT(m.id_matricula) FILTER (
               WHERE m.nota_actual < 3.0
                  OR m.ultimo_acceso IS NULL
                  OR DATE '2026-11-15' - m.ultimo_acceso > 14
           ) AS en_riesgo
    FROM public.cursos c
    LEFT JOIN public.matriculas m ON m.id_curso = c.id_curso
    GROUP BY c.id_curso, c.codigo, c.nombre
)
SELECT *, ROUND(100.0 * en_riesgo / NULLIF(matriculados, 0), 2) AS porcentaje_riesgo
FROM resumen
WHERE matriculados > 0
ORDER BY porcentaje_riesgo DESC, id_curso
LIMIT 3;
