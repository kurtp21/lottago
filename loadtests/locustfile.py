import random
import os
from locust import HttpUser, task, between

# Points spread around central Saskatoon
POINTS = [(52.1332, -106.6702), (52.1579, -106.6500),
          (52.1100, -106.6900), (52.1450, -106.7200)]
RADIUS = int(os.getenv("RADIUS", "2000")) # change per experiment: 500, 2000 or 5000


class ParkingUser(HttpUser):
    wait_time = between(0.5, 1.5)

    @task(10)
    def search(self):
        lat, lon = random.choice(POINTS)
        self.client.post("/parking/search",
                         json={"lat": lat, "lon": lon, "radius_m": RADIUS})

    @task(1)
    def health(self):
        self.client.get("/health")