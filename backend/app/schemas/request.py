"""
This is the contract every frontend member needs to match exactly.
CreateRequestPayload = what the mobile app sends when submitting a
request (online, or from the offline queue once it syncs).
RequestOut = what every screen (volunteer list, admin review, map,
NGO dashboard) receives back.
"""
from pydantic import BaseModel
from typing import Optional
import uuid
import datetime


class CreateRequestPayload(BaseModel):
    category: str                      # food | water | medicine | rescue | shelter | transport
    description: Optional[str] = None
    latitude: Optional[float] = None
    longitude: Optional[float] = None
    pincode: Optional[str] = None
    photo_url: Optional[str] = None
    source: str = "app"                # app | sms


class UpdateStatusPayload(BaseModel):
    status: str                        # pending | verified | assigned | in_progress | resolved | rejected
    urgency: Optional[str] = None


class RequestOut(BaseModel):
    id: uuid.UUID
    reported_by: Optional[uuid.UUID]
    category: str
    description: Optional[str]
    latitude: Optional[float]
    longitude: Optional[float]
    pincode: Optional[str]
    photo_url: Optional[str]
    status: str
    urgency: str
    source: str
    is_duplicate_of: Optional[uuid.UUID]
    created_at: datetime.datetime

    class Config:
        from_attributes = True


class RequestPhotoOut(BaseModel):
    id: uuid.UUID
    request_id: uuid.UUID
    photo_url: str
    uploaded_at: datetime.datetime

    class Config:
        from_attributes = True