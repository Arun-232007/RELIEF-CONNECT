from pydantic import BaseModel
from typing import Optional


class CreateAlertPayload(BaseModel):
    title: str
    message: str
    severity: str = "info"
    zone: Optional[str] = None
