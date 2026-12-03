from typing import Literal

from fastapi import APIRouter, Depends
from pydantic import BaseModel, ConfigDict, Field

from db.connection import get_conn
from models import parking

router = APIRouter()


class SearchRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")
    lat: float = Field(ge=-90, le=90)
    lon: float = Field(ge=-180, le=180)
    radius_m: Literal[500, 2000, 5000]


class Lot(BaseModel):
    id: int
    name: str | None
    lat: float
    lon: float
    distance_m: float


@router.post("/parking/search", response_model=list[Lot])
def search(req: SearchRequest, conn=Depends(get_conn)):
    return parking.find_nearby(conn, req.lat, req.lon, req.radius_m)