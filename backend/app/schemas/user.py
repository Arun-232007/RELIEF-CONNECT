from pydantic import BaseModel
import uuid


class UserOut(BaseModel):
    id: uuid.UUID
    name: str
    phone_number: str
    role: str
    preferred_language: str

    class Config:
        from_attributes = True
