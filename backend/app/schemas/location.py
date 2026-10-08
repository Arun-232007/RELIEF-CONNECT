from pydantic import BaseModel


class LocationOut(BaseModel):
    name: str
    latitude: float
    longitude: float
