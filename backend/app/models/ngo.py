"""Extra profile info for users with role='ngo' — org name, resources they manage."""
import uuid
from sqlalchemy import Column, String
from sqlalchemy.dialects.postgresql import UUID
from app.core.database import Base


class NgoProfile(Base):
    __tablename__ = "ngo_profiles"

    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    user_id = Column(UUID(as_uuid=True), nullable=False, unique=True)
    organization_name = Column(String, nullable=False)
    registration_number = Column(String, nullable=True)
