import os
from pathlib import Path

import psycopg
from dotenv import load_dotenv
from psycopg.rows import dict_row

load_dotenv(Path(__file__).resolve().parents[2] / ".env")


def get_conn():
    with psycopg.connect(
        host=os.getenv("DB_HOST", "127.0.0.1"),
        port=int(os.getenv("DB_PORT", "5433")),
        user=os.getenv("DB_USER", "parkadmin"),
        password=os.environ["DB_PASSWORD"],
        dbname=os.getenv("DB_NAME", "lottago"),
        sslmode=os.getenv("DB_SSLMODE", "prefer"),
        row_factory=dict_row,
    ) as conn:
        yield conn