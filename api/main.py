from fastapi import FastAPI

from controllers.health import router as health_router
from controllers.parking import router as parking_router

app = FastAPI(title="LottaGo API")
app.include_router(health_router)
app.include_router(parking_router)