"""Carga los CSV de la prueba en las tablas creadas por sql/01_esquema.sql.

Requiere la variable de entorno SUPABASE_DB_URL y el paquete psycopg.
No normaliza los datos de origen para conservar las anomalías que deben
identificarse en la revisión de calidad de datos.
"""

import csv
import os
from datetime import date
from decimal import Decimal
from pathlib import Path

import psycopg


ROOT = Path(__file__).resolve().parents[1]

TABLES = (
    ("cursos", "cursos.csv", "id_curso", ("id_curso", "codigo", "nombre", "programa", "docente")),
    (
        "estudiantes",
        "estudiantes.csv",
        "id_estudiante",
        ("id_estudiante", "nombres", "apellidos", "correo", "ciudad"),
    ),
    (
        "matriculas",
        "matriculas.csv",
        "id_matricula",
        (
            "id_matricula",
            "id_estudiante",
            "id_curso",
            "fecha_matricula",
            "ultimo_acceso",
            "nota_actual",
        ),
    ),
)


def convert(column: str, value: str):
    if value == "":
        return None
    if column.startswith("id_"):
        return int(value)
    if column in {"fecha_matricula", "ultimo_acceso"}:
        return date.fromisoformat(value)
    if column == "nota_actual":
        return Decimal(value)
    return value


def read_rows(csv_path: Path, columns: tuple[str, ...]):
    with csv_path.open("r", encoding="utf-8-sig", newline="") as source:
        return [
            tuple(convert(column, row[column]) for column in columns)
            for row in csv.DictReader(source)
        ]


def main() -> None:
    database_url = os.environ.get("SUPABASE_DB_URL")
    if not database_url:
        raise SystemExit("Define SUPABASE_DB_URL con la conexión PostgreSQL de Supabase.")

    with psycopg.connect(database_url) as connection:
        with connection.cursor() as cursor:
            for table, filename, primary_key, columns in TABLES:
                rows = read_rows(ROOT / filename, columns)
                column_sql = ", ".join(columns)
                placeholders = ", ".join(["%s"] * len(columns))
                updates = ", ".join(
                    f"{column} = EXCLUDED.{column}"
                    for column in columns
                    if column != primary_key
                )
                statement = (
                    f"INSERT INTO public.{table} ({column_sql}) "
                    f"VALUES ({placeholders}) "
                    f"ON CONFLICT ({primary_key}) DO UPDATE SET {updates}"
                )
                cursor.executemany(statement, rows)
                print(f"{table}: {len(rows)} filas cargadas")


if __name__ == "__main__":
    main()
