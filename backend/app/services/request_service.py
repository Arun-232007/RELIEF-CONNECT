from sqlalchemy.orm import Session
from typing import Optional
import os
import uuid

from fastapi import HTTPException, UploadFile

from app.core.config import settings
from app.models.relief_request import ReliefRequest
from app.models.request_photo import RequestPhoto
from app.schemas.request import CreateRequestPayload
from app.services.duplicate_service import find_possible_duplicate
from app.services.notification_service import notify_nearby_volunteers

ALLOWED_PHOTO_TYPES = {"image/jpeg", "image/png", "image/webp", "image/heic"}


def create_request(db: Session, payload: CreateRequestPayload, reported_by: Optional[uuid.UUID]) -> ReliefRequest:
    request = ReliefRequest(
        reported_by=reported_by,
        category=payload.category,
        description=payload.description,
        latitude=payload.latitude,
        longitude=payload.longitude,
        pincode=payload.pincode,
        photo_url=payload.photo_url,
        source=payload.source,
    )

    # Flag likely duplicates immediately so admins see it during verification
    duplicate = find_possible_duplicate(db, request)
    if duplicate:
        request.is_duplicate_of = duplicate.id

    db.add(request)
    db.commit()
    db.refresh(request)
    return request


def list_requests(db: Session, status: Optional[str] = None, category: Optional[str] = None):
    query = db.query(ReliefRequest)
    if status:
        query = query.filter(ReliefRequest.status == status)
    if category:
        query = query.filter(ReliefRequest.category == category)
    return query.order_by(ReliefRequest.created_at.desc()).all()


def update_request_status(db: Session, request_id: uuid.UUID, status: str, urgency: Optional[str] = None):
    request = db.query(ReliefRequest).filter(ReliefRequest.id == request_id).first()
    if not request:
        # BUGFIX: previously returned None here. Since the route declares
        # response_model=RequestOut (not Optional), FastAPI would try to
        # validate None against RequestOut and raise a 500
        # ResponseValidationError instead of a clean 404. Raise explicitly
        # so callers (admin verify/reject, PATCH status) get a proper 404.
        raise HTTPException(status_code=404, detail="Request not found")
    request.status = status
    if urgency:
        request.urgency = urgency
    db.commit()
    db.refresh(request)

    if status == "verified":
        notify_nearby_volunteers(db, request)

    return request


def save_request_photo(db: Session, request_id: uuid.UUID, file: UploadFile) -> RequestPhoto:
    """Saves an uploaded photo to local disk and attaches it to a request.
    Local-disk storage is fine for the hackathon; swap this for an S3/Cloud
    Storage client before any real deployment (see settings.UPLOAD_DIR)."""
    request = db.query(ReliefRequest).filter(ReliefRequest.id == request_id).first()
    if not request:
        raise HTTPException(status_code=404, detail="Request not found")

    if file.content_type not in ALLOWED_PHOTO_TYPES:
        raise HTTPException(
            status_code=400,
            detail=f"Unsupported file type '{file.content_type}'. Allowed: {', '.join(sorted(ALLOWED_PHOTO_TYPES))}",
        )

    max_bytes = settings.MAX_UPLOAD_SIZE_MB * 1024 * 1024
    contents = file.file.read()
    if len(contents) > max_bytes:
        raise HTTPException(
            status_code=400,
            detail=f"File too large. Max size is {settings.MAX_UPLOAD_SIZE_MB}MB.",
        )

    extension = os.path.splitext(file.filename or "")[1] or ".jpg"
    filename = f"{uuid.uuid4()}{extension}"
    filepath = os.path.join(settings.UPLOAD_DIR, filename)

    os.makedirs(settings.UPLOAD_DIR, exist_ok=True)
    with open(filepath, "wb") as f:
        f.write(contents)

    photo_url = f"/uploads/{filename}"

    photo = RequestPhoto(request_id=request.id, photo_url=photo_url)
    db.add(photo)

    # Keep the request's primary photo_url in sync if it didn't have one yet
    # -- most screens read photo_url straight off the request, not the
    # request_photos table.
    if not request.photo_url:
        request.photo_url = photo_url

    db.commit()
    db.refresh(photo)
    return photo
