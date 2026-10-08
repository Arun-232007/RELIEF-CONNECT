"""NGO dashboard reads live requests via the shared /api/requests
endpoint with filters -- this file is for anything NGO-specific
(resource allocation summary) beyond that."""
from fastapi import APIRouter, Depends
from sqlalchemy import func
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.models.relief_request import ReliefRequest

router = APIRouter(prefix="/api/ngos", tags=["ngos"])


@router.get("/summary")
def resource_summary(db: Session = Depends(get_db)):
    """Aggregate request counts for the NGO dashboard charts: totals by
    category, by status, and by urgency, plus a grand total. Cheap to
    compute with three GROUP BY queries rather than pulling every row
    into Python."""
    by_category = dict(
        db.query(ReliefRequest.category, func.count(ReliefRequest.id))
        .group_by(ReliefRequest.category)
        .all()
    )
    by_status = dict(
        db.query(ReliefRequest.status, func.count(ReliefRequest.id))
        .group_by(ReliefRequest.status)
        .all()
    )
    by_urgency = dict(
        db.query(ReliefRequest.urgency, func.count(ReliefRequest.id))
        .group_by(ReliefRequest.urgency)
        .all()
    )
    total = db.query(func.count(ReliefRequest.id)).scalar() or 0

    return {
        "total_requests": total,
        "by_category": by_category,
        "by_status": by_status,
        "by_urgency": by_urgency,
    }
