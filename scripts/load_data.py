"""Load the theLook CSV files into PostgreSQL."""
import csv
import os
from pathlib import Path

import psycopg
from dotenv import load_dotenv

ROOT = Path(__file__).resolve().parent.parent
load_dotenv(ROOT / ".env")

# (table, {table column: CSV column}). Parents come before children.
TABLES = [
    ("users", {c: c for c in ["id", "first_name", "last_name", "email",
                              "state", "city", "country", "created_at"]}),
    ("products", {c: c for c in ["id", "name", "category", "brand",
                                 "department", "retail_price", "cost"]}),
    ("orders", {"id": "order_id", "user_id": "user_id",
                "status": "status", "created_at": "created_at"}),
    ("order_items", {c: c for c in ["id", "order_id", "product_id", "status",
                                    "sale_price", "returned_at"]}),
]

COUNTRY_FIXES = {
    "Brasil": "Brazil",
    "Deutschland": "Germany",
    "España": "Spain",
}

def clean_row(table, row):
    """Fix known data problems. The raw CSV files stay unchanged."""
    if table == "products" and not row["name"].strip():
        row["name"] = f"Unknown product {row['id']}"

    if table == "users" and row["country"] in COUNTRY_FIXES:
        row["country"] = COUNTRY_FIXES[row["country"]]
    return row


def load_table(cur, table, columns):
    path = ROOT / "data" / f"{table}.csv"
    sql = f"COPY {table} ({', '.join(columns)}) FROM STDIN"
    count = 0
    with open(path, newline="", encoding="utf-8") as file, cur.copy(sql) as copy:
        for row in csv.DictReader(file):
            row = clean_row(table, row)
            # An empty CSV cell means "no value", so send NULL
            copy.write_row([row[source] or None for source in columns.values()])
            count += 1
    return count


def main():
    # One transaction: if anything fails, nothing is half-loaded
    with psycopg.connect(
        host="localhost",
        port=os.getenv("POSTGRES_PORT", "5432"),
        user=os.environ["POSTGRES_USER"],
        password=os.environ["POSTGRES_PASSWORD"],
        dbname=os.environ["POSTGRES_DB"],
    ) as conn, conn.cursor() as cur:
        cur.execute("TRUNCATE order_items, orders, products, users")
        for table, columns in TABLES:
            count = load_table(cur, table, columns)
            cur.execute(f"SELECT COUNT(*) FROM {table}")
            in_db = cur.fetchone()[0]
            print(f"{table}: {count} rows in CSV, {in_db} in database")


if __name__ == "__main__":
    main()