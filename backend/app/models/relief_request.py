"""
The core table of the entire app. Every screen in every member's
work (affected person's form, volunteer's task list, NGO dashboard,
admin review, map pins) is really just a filtered view of this table.
Get this schema locked with the team before anyone builds screens
against it.
"""
import uuid
from sqlalchemy import Column, String, Float, DateTime, ForeignKey, Text
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.sql import func

from app.core.database import Base


class ReliefRequest(Base):
    __tablename__ = "relief_requests"

    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    reported_by = Column(UUID(as_uuid=True), ForeignKey("users.id"), nullable=True)
    # nullable because SMS-sourced requests may not map to a registered user

    category = Column(String, nullable=False)   # food | water | medicine | rescue | shelter | transport
    description = Column(Text, nullable=True)

    latitude = Column(Float, nullable=True)
    longitude = Column(Float, nullable=True)
    pincode = Column(String, nullable=True)      # fallback when no GPS (e.g. SMS-sourced)

    photo_url = Column(String, nullable=True)

    status = Column(String, default="pending")   # pending | verified | assigned | in_progress | resolved | rejected
    urgency = Column(String, default="medium")   # low | medium | high
    source = Column(String, default="app")       # app | sms

    is_duplicate_of = Column(UUID(as_uuid=True), ForeignKey("relief_requests.id"), nullable=True)

    created_at = Column(DateTime(timezone=True), server_default=func.now())
    synced_at = Column(DateTime(timezone=True), nullable=True)
