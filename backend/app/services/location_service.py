"""Read-only lookups for map layers (Member 4 consumes these via /api/locations)."""
from sqlalchemy.orm import Session
from app.models.shelter import Shelter
from app.models.hospital import Hospital
from app.models.relief_centre import ReliefCentre
from app.models.blocked_road import BlockedRoad
from app.models.affected_zone import AffectedZone


def get_all_map_layers(db: Session) -> dict:
    return {
        "shelters": db.query(Shelter).all(),
        "hospitals": db.query(Hospital).all(),
        "relief_centres": db.query(ReliefCentre).all(),
        "blocked_roads": db.query(BlockedRoad).all(),
        "affected_zones": db.query(AffectedZone).all(),
    }
