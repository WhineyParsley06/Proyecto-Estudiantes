# Resultados de las consultas

Fecha de corte: 15 de noviembre de 2026. Datos simulados del ejercicio.

- Inactividad: 47 matrículas corresponden a cursos sin acceso en más de 14 días o sin ningún acceso registrado. Una persona puede aparecer en varios cursos.
- Todos los cursos aparecen en el resumen, incluido Introducción a Python, con cero matrículas. El promedio sin calificaciones es NULL.
- Riesgo: Analítica de Datos 63,64 % (14/22), Diseño Instruccional 62,50 % (10/16) y Bases de Datos I 58,82 % (10/17).

## Decisiones

Se usa la fecha fija del enunciado, no la fecha actual. Más de 14 días significa estrictamente > 14. Los días sin ingresar son NULL cuando nunca hubo acceso; la web debe mostrar "Nunca ingresó".

El promedio excluye las notas NULL. Una nota ausente no se interpreta como cero ni como nota inferior a 3,0. El riesgo se evalúa por matrícula: nota menor de 3,0 O inactividad O nunca haber ingresado. Los casos que cumplen varias condiciones se cuentan una sola vez. El denominador es el número de matrículas del curso. Los empates en el ranking se resuelven por ID de curso.

Los IDs originales se conservan. No se fusionan registros sin confirmar identidad.

## Calidad de datos

La consulta 04 compara el correo original con LOWER(BTRIM(correo)) y agrupa los correos normalizados para detectar posibles duplicados:

- Estudiante 59: espacios y mayúsculas en el correo; coincide tras normalización con el ID 5, y ambos tienen el mismo nombre.
- Estudiante 60: mayúscula inicial en el correo; coincide tras normalización con el ID 18, y ambos tienen el mismo nombre.

Se recomienda confirmar identidad, normalizar correos y, si se confirma duplicidad, consolidar las matrículas antes de eliminar registros. Los duplicados potenciales pueden afectar conteos de personas; esta entrega conserva los IDs para no alterar la fuente.

También se revisaron formatos de correo, matrículas repetidas de un estudiante en un curso, notas fuera de 0 a 5, fechas inconsistentes y referencias inexistentes. No aparecieron hallazgos adicionales en estas comprobaciones. Las notas y accesos vacíos están contemplados en el enunciado, por lo que no se clasifican automáticamente como errores.

## Acceso web configurado

sql/02_acceso_web.sql se aplicó después de la autorización explícita para mostrar públicamente los nombres, correos, cursos y últimos accesos de los datos simulados. Se comprobó que el rol anon puede consultar 47 matrículas inactivas y no tiene permisos para insertar, actualizar, borrar ni leer notas.

El script configura una vista estudiantes_inactivos con security_invoker=true y políticas de SELECT. Las matrículas visibles son únicamente las inactivas, con acceso por columnas que excluye notas y fecha de matrícula. Cursos y estudiantes tienen lectura de las columnas necesarias. Se revocan permisos de escritura. La vista vuelve a consultar los datos al leerla.

Se incluyen las consultas SQL, los resultados y las decisiones adoptadas para la prueba.
