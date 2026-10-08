"""
App entry point. Run locally with:
    uvicorn app.main:app --reload

Every router from api/ gets registered here — this is the one file
you touch when a whole new feature area (not just an endpoint) gets added.
"""
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
import os

from app.core.config import settings
from app.core.database import Base, engine
from app.api import auth, requests, volunteers, ngos, admin, locations, alerts, notifications, sync

# Creates tables from models/ if they don't exist yet.
# For anything beyond the hackathon, use Alembic migrations instead (see
# app/migrations/ and the "Migrations" section in README.md).
Base.metadata.create_all(bind=engine)

# Local folder uploaded request photos are saved to (see api/requests.py).
os.makedirs(settings.UPLOAD_DIR, exist_ok=True)

app = FastAPI(title="ReliefConnect API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # tighten this before any real deployment
    allow_methods=["*"],
    allow_headers=["*"],
)

# Serves uploaded photos back out at /uploads/<filename> so photo_url values
# are directly usable as <img src> in the mobile app.
app.mount("/uploads", StaticFiles(directory=settings.UPLOAD_DIR), name="uploads")

app.include_router(auth.router)
app.include_router(requests.router)
app.include_router(volunteers.router)
app.include_router(ngos.router)
app.include_router(admin.router)
app.include_router(locations.router)
app.include_router(alerts.router)
app.include_router(notifications.router)
app.include_router(sync.router)


@app.get("/")
def health_check():
    return {"status": "ReliefConnect API running"}
