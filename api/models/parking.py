SQL = """
SELECT id, name,
       ST_Y(geom::geometry) AS lat,
       ST_X(geom::geometry) AS lon,
       ST_Distance(geom, ST_MakePoint(%(lon)s, %(lat)s)::geography) AS distance_m
FROM parking
WHERE ST_DWithin(geom, ST_MakePoint(%(lon)s, %(lat)s)::geography, %(radius)s)
ORDER BY distance_m
LIMIT 50
"""


def find_nearby(conn, lat, lon, radius_m):
    with conn.cursor() as cur:
        cur.execute(SQL, {"lat": lat, "lon": lon, "radius": radius_m})
        return cur.fetchall()