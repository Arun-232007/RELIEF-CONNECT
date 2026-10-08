"""Server-side record of what got synced from which device and when —
useful for debugging Member 3's offline sync engine when something
doesn't arrive as expected."""
import uuid
from sqlalchemy import Column, String, DateTime, Integer
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.sql import func
from app.core.database import Base


class SyncLog(Base):
    __tablename__ = "sync_logs"

    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    device_id = Column(String, nullable=False)
    records_synced = Column(Integer, default=0)
    synced_at = Column(DateTime(timezone=True), server_default=func.now())
