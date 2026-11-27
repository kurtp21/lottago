from fastapi import FastAPI

from controllers.health import router as health_router

app = FastAPI(title="LottaGo API")
app.include_router(health_router)