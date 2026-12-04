-- LEFT JOIN conserva incluso los cursos sin matrículas.
SELECT c.id_curso, c.codigo, c.nombre AS curso,
       COUNT(m.id_matricula) AS matriculados,
       ROUND(AVG(m.nota_actual), 2) AS nota_promedio,
       COUNT(m.id_matricula) FILTER (WHERE m.nota_actual IS NULL) AS sin_nota
FROM public.cursos c
LEFT JOIN public.matriculas m ON m.id_curso = c.id_curso
GROUP BY c.id_curso, c.codigo, c.nombre
ORDER BY c.id_curso;
