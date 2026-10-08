"""Admin-facing verification actions live here, separate from the
generic status update in request_service.py, so admin-only business
rules (e.g. logging who verified what) stay in one place."""
from sqlalchemy.orm import Session
import uuid

from app.services.request_service import update_request_status


def verify_request(db: Session, request_id: uuid.UUID, urgency: str, verified_by: uuid.UUID):
    return update_request_status(db, request_id, status="verified", urgency=urgency)


def reject_request(db: Session, request_id: uuid.UUID, rejected_by: uuid.UUID):
    return update_request_status(db, request_id, status="rejected")
