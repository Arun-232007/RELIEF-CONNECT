from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.services.location_service import get_all_map_layers

router = APIRouter(prefix="/api/locations", tags=["locations"])


@router.get("")
def all_layers(db: Session = Depends(get_db)):
    return get_all_map_layers(db)
