from fastapi import APIRouter

from .routes import auth, health, measurements, models, predict, reports, users

api_router = APIRouter(prefix="/api/v1")
for r in (auth, users, measurements, reports, models, predict, health):
    api_router.include_router(r.router)
