-- Se informan hallazgos; no se corrigen ni fusionan personas automáticamente.
WITH hallazgos AS (
    SELECT 'correo_con_espacios_o_mayusculas'::text AS tipo,
           id_estudiante::text AS registro,
           correo AS detalle
    FROM public.estudiantes
    WHERE correo <> LOWER(BTRIM(correo))
    UNION ALL
    SELECT 'posible_estudiante_duplicado', STRING_AGG(id_estudiante::text, ', ' ORDER BY id_estudiante),
           LOWER(BTRIM(correo))
    FROM public.estudiantes
    GROUP BY LOWER(BTRIM(correo))
    HAVING COUNT(*) > 1
    UNION ALL
    SELECT 'correo_formato_invalido', id_estudiante::text, correo
    FROM public.estudiantes
    WHERE BTRIM(correo) !~* '^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$'
    UNION ALL
    SELECT 'matricula_duplicada', STRING_AGG(id_matricula::text, ', ' ORDER BY id_matricula),
           'estudiante=' || id_estudiante || ', curso=' || id_curso
    FROM public.matriculas
    GROUP BY id_estudiante, id_curso
    HAVING COUNT(*) > 1
    UNION ALL
    SELECT 'nota_fuera_de_rango', id_matricula::text, nota_actual::text
    FROM public.matriculas WHERE nota_actual < 0 OR nota_actual > 5
    UNION ALL
    SELECT 'fecha_inconsistente', id_matricula::text,
           'matricula=' || fecha_matricula || ', ultimo_acceso=' || COALESCE(ultimo_acceso::text, 'NULL')
    FROM public.matriculas
    WHERE fecha_matricula > DATE '2026-11-15'
       OR ultimo_acceso > DATE '2026-11-15'
       OR ultimo_acceso < fecha_matricula
    UNION ALL
    SELECT 'referencia_inexistente', m.id_matricula::text,
           'estudiante=' || m.id_estudiante || ', curso=' || m.id_curso
    FROM public.matriculas m
    LEFT JOIN public.estudiantes e ON e.id_estudiante = m.id_estudiante
    LEFT JOIN public.cursos c ON c.id_curso = m.id_curso
    WHERE e.id_estudiante IS NULL OR c.id_curso IS NULL
)
SELECT * FROM hallazgos ORDER BY tipo, registro;
