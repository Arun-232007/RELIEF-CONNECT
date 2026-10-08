"""
Simple, explainable dedup logic (no ML needed for a hackathon):
flag a request as a possible duplicate if another request with the
SAME category, within a small distance/pincode match, was created
within the last N minutes. Good enough to demo, and easy to explain
to judges when asked "how does verification work".
"""
from sqlalchemy.orm import Session
from datetime import datetime, timedelta

from app.models.relief_request import ReliefRequest

DUPLICATE_WINDOW_MINUTES = 30


def find_possible_duplicate(db: Session, new_request: ReliefRequest):
    cutoff = datetime.utcnow() - timedelta(minutes=DUPLICATE_WINDOW_MINUTES)

    query = db.query(ReliefRequest).filter(
        ReliefRequest.category == new_request.category,
        ReliefRequest.created_at >= cutoff,
        ReliefRequest.status != "rejected",
    )

    if new_request.pincode:
        query = query.filter(ReliefRequest.pincode == new_request.pincode)

    return query.first()
