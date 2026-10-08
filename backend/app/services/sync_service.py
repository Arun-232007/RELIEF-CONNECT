"""
Server-side half of Member 3's offline sync. The mobile app POSTs a
BATCH of queued requests here once it reconnects; we loop through and
create each one, then log the sync event.
"""
from sqlalchemy.orm import Session
from typing import List
import uuid

from app.schemas.request import CreateRequestPayload
from app.services.request_service import create_request
from app.models.sync_log import SyncLog


def sync_batch(db: Session, device_id: str, payloads: List[CreateRequestPayload], user_id: uuid.UUID | None):
    created = [create_request(db, p, user_id) for p in payloads]

    db.add(SyncLog(device_id=device_id, records_synced=len(created)))
    db.commit()
    return created
