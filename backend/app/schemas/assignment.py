from pydantic import BaseModel
import uuid
import datetime
from typing import Optional


class AssignmentOut(BaseModel):
    id: uuid.UUID
    request_id: uuid.UUID
    volunteer_id: uuid.UUID
    status: str
    accepted_at: datetime.datetime
    completed_at: Optional[datetime.datetime] = None

    class Config:
        from_attributes = True