"""Polygon regions marked as affected/danger zones, drawn on the map (Member 4)."""
import uuid
from sqlalchemy import Column, String, Text
from sqlalchemy.dialects.postgresql import UUID
from app.core.database import Base


class AffectedZone(Base):
    __tablename__ = "affected_zones"

    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    zone_name = Column(String, nullable=False)
    severity = Column(String, default="medium")
    geojson_path = Column(Text, nullable=True)
