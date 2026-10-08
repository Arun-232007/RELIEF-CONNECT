"""Roads marked impassable — drawn on the map (Member 4) so volunteers/NGOs route around them."""
import uuid
from sqlalchemy import Column, String, Text
from sqlalchemy.dialects.postgresql import UUID
from app.core.database import Base


class BlockedRoad(Base):
    __tablename__ = "blocked_roads"

    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    road_name = Column(String, nullable=False)
    reason = Column(Text, nullable=True)
    geojson_path = Column(Text, nullable=True)  # store road shape as GeoJSON string
