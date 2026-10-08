"""
Extra profile info for users with role='volunteer' — what they can
offer (boat, medical training, vehicle, food supplies) so assignment_service.py
can match tasks by capability, not just distance.
"""
import uuid
from sqlalchemy import Column, String, ARRAY
from sqlalchemy.dialects.postgresql import UUID
from app.core.database import Base


class VolunteerProfile(Base):
    __tablename__ = "volunteer_profiles"

    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    user_id = Column(UUID(as_uuid=True), nullable=False, unique=True)
    skills = Column(ARRAY(String), default=list)       # e.g. ['medical', 'driving']
    resources = Column(ARRAY(String), default=list)    # e.g. ['boat', 'vehicle']
    current_latitude = Column(String, nullable=True)
    current_longitude = Column(String, nullable=True)