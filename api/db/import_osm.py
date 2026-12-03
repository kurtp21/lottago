import json
import os
from pathlib import Path

import psycopg
from dotenv import load_dotenv

load_dotenv(Path(__file__).resolve().parents[2] / ".env")

data = json.loads((Path(__file__).parent / "saskatoon_parking.json").read_text())

rows = []
for e in data["elements"]:
    if e["type"] == "node":
        pid, lat, lon = e["id"], e["lat"], e["lon"]
    elif e["type"] == "way" and "center" in e:
        pid, lat, lon = -e["id"], e["center"]["lat"], e["center"]["lon"]
    else:
        continue
    rows.append((pid, e.get("tags", {}).get("name"), lon, lat))

with psycopg.connect(
    host=os.getenv("DB_HOST", "127.0.0.1"),
    port=int(os.getenv("DB_PORT", "5433")),
    user=os.getenv("DB_USER", "parkadmin"),
    password=os.environ["DB_PASSWORD"],
    dbname=os.getenv("DB_NAME", "lottago"),
) as conn:
    with conn.cursor() as cur:
        cur.executemany(
            """INSERT INTO parking (id, name, geom)
               VALUES (%s, %s, ST_MakePoint(%s, %s)::geography)
               ON CONFLICT (id) DO NOTHING""",
            rows,
        )

print(f"processed {len(rows)} lots")