from contextlib import asynccontextmanager

from fastapi import FastAPI

from controllers.health import router as health_router
from controllers.parking import router as parking_router
from db.connection import pool


@asynccontextmanager
async def lifespan(app: FastAPI):
    pool.open()
    yield
    pool.close()


app = FastAPI(title="LottaGo API", lifespan=lifespan)
app.include_router(health_router)
app.include_router(parking_router)
