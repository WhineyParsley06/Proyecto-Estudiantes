# Crear las tablas y cargar los CSV

Estos pasos reproducen la carga en PostgreSQL. Los CSV originales están en la raíz del proyecto y contienen 8 cursos, 60 estudiantes y 134 matrículas simuladas.

La base actual de Supabase ya está cargada. Para reproducir el proceso desde cero, usa una base nueva o vacía: el esquema inicial crea tablas que todavía no deben existir.

1. Ejecuta `sql/01_esquema.sql` en el editor SQL del nuevo proyecto de Supabase. Crea las tres tablas, las relaciones y los índices. Inicialmente deja cerrado el acceso público.
2. Desde la raíz del repositorio, instala la dependencia:

   ```powershell
   python -m pip install -r requirements.txt
   ```

3. En Supabase, abre **Connect** y copia la conexión PostgreSQL del proyecto. Usa una conexión compatible con tu red; el pooler en modo sesión puede usarse cuando la conexión directa requiere IPv6.
4. Guarda la conexión en la variable `SUPABASE_DB_URL` de tu terminal. Debe incluir la contraseña correcta y SSL (`sslmode=require`). No la escribas en los archivos ni la subas al repositorio. En PowerShell puedes introducirla sin que aparezca en el historial de comandos:

   ```powershell
   $conexionSegura = Read-Host 'Pega la conexión PostgreSQL completa' -AsSecureString
   $env:SUPABASE_DB_URL = [System.Net.NetworkCredential]::new('', $conexionSegura).Password
   python scripts/cargar_csv.py
   Remove-Item Env:SUPABASE_DB_URL
   ```

5. Si también quieres habilitar la página en ese nuevo proyecto, ejecuta `sql/02_acceso_web.sql` una vez. Actualiza `config.js` con la URL y la clave publicable del nuevo proyecto.

El cargador lee los CSV en UTF-8, carga primero cursos y estudiantes y luego matrículas. Convierte las celdas vacías en NULL y conserva los valores originales de los correos para la revisión de calidad. Usa consultas parametrizadas y una transacción: un error revierte la carga completa. Al repetirlo, actualiza los registros por su ID; no elimina filas adicionales.

Para confirmar los totales en SQL:

```sql
SELECT 'cursos' AS tabla, COUNT(*) AS registros FROM public.cursos
UNION ALL
SELECT 'estudiantes', COUNT(*) FROM public.estudiantes
UNION ALL
SELECT 'matriculas', COUNT(*) FROM public.matriculas;
```

Resultados esperados: cursos 8, estudiantes 60, matrículas 134. No se requiere recargar la base existente para abrir la página web.
