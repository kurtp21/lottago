from fastapi.testclient import TestClient

from main import app

client = TestClient(app)

def test_rejects_bad_latitude():
    r = client.post("/parking/search", json={"lat": 500, "lon": -106.67, "radius_m": 500})
    assert r.status_code == 422