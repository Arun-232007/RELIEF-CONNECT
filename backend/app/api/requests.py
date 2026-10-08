"""
The most important router in the whole backend — every role touches
this. Member 1's affected-person screens call POST /api/requests.
Member 1's volunteer screens + Member 5's admin/NGO screens call
GET /api/requests (with filters) and PATCH for status changes.
"""
from fastapi import APIRouter, Depends, File, UploadFile
from sqlalchemy.orm import Session
from typing import Optional, List
import uuid

from app.core.database import get_db
from app.core.dependencies import get_current_user
from app.schemas.request import CreateRequestPayload, UpdateStatusPayload, RequestOut, RequestPhotoOut
from app.services.request_service import create_request, list_requests, update_request_status, save_request_photo
from app.models.user import User

router = APIRouter(prefix="/api/requests", tags=["requests"])


@router.post("", response_model=RequestOut)
def submit_request(
    payload: CreateRequestPayload,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    return create_request(db, payload, reported_by=current_user.id)


@router.get("", response_model=List[RequestOut])
def get_requests(
    status: Optional[str] = None,
    category: Optional[str] = None,
    db: Session = Depends(get_db),
):
    return list_requests(db, status=status, category=category)


@router.patch("/{request_id}/status", response_model=RequestOut)
def change_status(
    request_id: uuid.UUID,
    payload: UpdateStatusPayload,
    db: Session = Depends(get_db),
):
    return update_request_status(db, request_id, payload.status, payload.urgency)


@router.post("/{request_id}/photo", response_model=RequestPhotoOut)
def upload_request_photo(
    request_id: uuid.UUID,
    file: UploadFile = File(...),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """Attach a photo to an existing request. Saved to local disk for the
    hackathon (see settings.UPLOAD_DIR) and served back out under /uploads/.
    Accepts one photo per call -- call again to attach more than one."""
    return save_request_photo(db, request_id, file)
