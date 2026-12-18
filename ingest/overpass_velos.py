# pip install requests "psycopg[binary]"
import json, requests, psycopg

SOURCE = "velos"
BBOX = "48.80,2.25,48.91,2.42"   # sud, ouest, nord, est
QUERY = f'[out:json][timeout:25];node["amenity"="bicycle_rental"]({BBOX});out;'

r = requests.post(
    "https://overpass-api.de/api/interpreter",
    data={"data": QUERY},
    headers={"User-Agent": "carto-perso/0.1"},
    timeout=60,
)
r.raise_for_status()
nodes = r.json()["elements"]

rows = [
    (SOURCE, "station", n.get("tags", {}).get("name"), n["lon"], n["lat"],
     json.dumps(n.get("tags", {})))
    for n in nodes
]

with psycopg.connect("postgresql://carto:carto@localhost:5432/carto") as conn:
    with conn.cursor() as cur:
        cur.execute("DELETE FROM feature WHERE source = %s", (SOURCE,))
        cur.executemany(
            """INSERT INTO feature (source, kind, name, geom, props)
               VALUES (%s, %s, %s, ST_SetSRID(ST_MakePoint(%s, %s), 4326), %s::jsonb)""",
            rows,
        )
print(f"{len(rows)} stations importées")