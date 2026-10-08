"""
This is what Member 3's syncEngine on the phone calls once it detects
connectivity again — sends everything queued in the local offline
database as one batch instead of one call per request.
"""
from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from typing import List

from app.core.database import get_db
from app.core.dependencies import get_current_user
from app.schemas.request import CreateRequestPayload
from app.services.sync_service import sync_batch
from app.models.user import User

router = APIRouter(prefix="/api/sync", tags=["sync"])


@router.post("/batch")
def sync(
    device_id: str,
    payloads: List[CreateRequestPayload],
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    return sync_batch(db, device_id, payloads, current_user.id)
