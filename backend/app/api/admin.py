from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
import uuid

from app.core.database import get_db
from app.core.dependencies import require_role
from app.services.verification_service import verify_request, reject_request

router = APIRouter(prefix="/api/admin", tags=["admin"])


@router.post("/requests/{request_id}/verify")
def verify(
    request_id: uuid.UUID,
    urgency: str,
    db: Session = Depends(get_db),
    current_user=Depends(require_role("admin")),
):
    return verify_request(db, request_id, urgency, current_user.id)


@router.post("/requests/{request_id}/reject")
def reject(
    request_id: uuid.UUID,
    db: Session = Depends(get_db),
    current_user=Depends(require_role("admin")),
):
    return reject_request(db, request_id, current_user.id)
