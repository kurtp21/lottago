def test_rejects_bad_latitude(client):
    r = client.post("/parking/search",
                    json={"lat": 500, "lon": -106.67, "radius_m": 500})
    assert r.status_code == 422