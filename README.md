# Seguimiento de participación · Univirtual

[Página publicada](https://whineyparsley06.github.io/Proyecto-Estudiantes/) · Prueba técnica del Área de Sistemas de Univirtual.

La aplicación muestra las matrículas con más de 14 días sin acceso o sin primer ingreso y permite filtrar por curso. Usa datos simulados: 8 cursos, 60 estudiantes y 134 matrículas, con corte al **15 de noviembre de 2026**.

## Ejecución local y datos

Con Python instalado, ejecuta desde la raíz del repositorio:

```powershell
python -m http.server 5500 --bind 127.0.0.1
```

Abre http://127.0.0.1:5500. La web consulta Supabase y requiere Internet; no necesita compilarse ni instalar dependencias para visualizarla.

Para reproducir la base en un proyecto vacío, ejecuta `sql/01_esquema.sql`, instala `python -m pip install -r requirements.txt` y ejecuta `python scripts/cargar_csv.py` con la conexión PostgreSQL en la variable `SUPABASE_DB_URL`. Obtén `cursos.csv`, `estudiantes.csv` y `matriculas.csv` del aula y colócalos en la raíz si no están en tu copia. Después ejecuta `sql/02_acceso_web.sql`. La guía completa está en [scripts/INSTRUCCIONES.md](scripts/INSTRUCCIONES.md). Las consultas están en `sql/consultas/`; sus resultados y el análisis de calidad, en `resultados/`.

## Despliegue y decisiones

El sitio se publica con GitHub Pages mediante `.github/workflows/static.yml`, ejecutado al subir cambios a `main` o manualmente desde Actions. En Settings → Pages se seleccionó GitHub Actions. `config.js` contiene la URL y la clave publicable de Supabase; la contraseña y las claves secretas no se incluyen en el navegador.

Elegí PostgreSQL en Supabase para consultar una base alojada y HTML, CSS y JavaScript para mantener la página sencilla. La vista `estudiantes_inactivos` respeta RLS y permisos por columnas: permite lectura de la información necesaria, sin escritura ni acceso público a las notas.

Se usa el corte fijo del enunciado. «Más de 14 días» significa `> 14`; cuando nunca hubo acceso, los días quedan en NULL. Los promedios excluyen notas NULL. El riesgo se calcula por matrícula y usa como denominador los matriculados de cada curso. El resumen conserva los cursos vacíos. Los posibles duplicados se documentan sin fusionar identidades automáticamente.

## Dificultades, verificación e IA

La configuración del despliegue y los permisos de lectura requirió más ajustes. Con más tiempo añadiría paginación y pruebas automáticas de las consultas y la interfaz.

Usé ChatGPT para preparar el esquema, el cargador, las consultas, la interfaz y esta documentación, y como apoyo para configurar el despliegue. Se ejecutaron las consultas en PostgreSQL, se comprobaron los totales 8/60/134 y las 47 matrículas inactivas, se verificaron los permisos del rol anónimo y se revisó la sintaxis de JavaScript y Python. La página también se revisó localmente antes de publicarla.

**Tiempo dedicado:** aproximadamente 3 horas.
