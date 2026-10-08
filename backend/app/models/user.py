"""
The User table. role determines which app screens a person sees:
'affected', 'volunteer', 'ngo', or 'admin'.
This is the file Member 1's login/register screens and Member 3's
mobile User model both need to match exactly (agree on field names
with them on Day 1).
"""
import uuid
from sqlalchemy import Column, String, Boolean, DateTime
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.sql import func

from app.core.database import Base


class User(Base):
    __tablename__ = "users"

    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    name = Column(String, nullable=False)
    phone_number = Column(String, unique=True, nullable=False, index=True)
    email = Column(String, unique=True, nullable=True)
    password_hash = Column(String, nullable=False)
    role = Column(String, nullable=False)  # affected | volunteer | ngo | admin
    preferred_language = Column(String, default="en")  # en | ta | hi ...
    is_active = Column(Boolean, default=True)
    created_at = Column(DateTime(timezone=True), server_default=func.now())
