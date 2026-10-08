"""Static map layer data — relief_centres shown on the disaster map (Member 4)."""
import uuid
from sqlalchemy import Column, String, Float, Integer
from sqlalchemy.dialects.postgresql import UUID
from app.core.database import Base


class ReliefCentre(Base):
    __tablename__ = "relief_centres"

    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    name = Column(String, nullable=False)
    latitude = Column(Float, nullable=False)
    longitude = Column(Float, nullable=False)
    capacity = Column(Integer, nullable=True)
    contact_number = Column(String, nullable=True)
