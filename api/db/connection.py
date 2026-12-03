import os
from pathlib import Path

from dotenv import load_dotenv
from psycopg.conninfo import make_conninfo
from psycopg.rows import dict_row
from psycopg_pool import ConnectionPool

load_dotenv(Path(__file__).resolve().parents[2] / ".env")

pool = ConnectionPool(
    conninfo=make_conninfo(
        host=os.getenv("DB_HOST", "127.0.0.1"),
        port=int(os.getenv("DB_PORT", "5433")),
        user=os.getenv("DB_USER", "parkadmin"),
        password=os.environ["DB_PASSWORD"],
        dbname=os.getenv("DB_NAME", "lottago"),
        sslmode=os.getenv("DB_SSLMODE", "prefer"),
    ),
    min_size=int(os.getenv("DB_POOL_MIN", "2")),
    max_size=int(os.getenv("DB_POOL_MAX", "10")),
    kwargs={"row_factory": dict_row},
    open=False,
)


def get_conn():
    with pool.connection() as conn:
        yield conn