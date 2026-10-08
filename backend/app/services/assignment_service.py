from sqlalchemy.orm import Session
from fastapi import HTTPException
import uuid

from app.models.assignment import Assignment
from app.models.relief_request import ReliefRequest


def accept_task(db: Session, request_id: uuid.UUID, volunteer_id: uuid.UUID) -> Assignment:
    # BUGFIX: previously the Assignment row was created before checking
    # whether the request existed. Since Assignment.request_id is a
    # non-nullable FK to relief_requests.id, accepting a bogus/typo'd
    # request_id used to fall through to an unhandled IntegrityError (500)
    # at commit time instead of a clean 404. Validate first.
    request = db.query(ReliefRequest).filter(ReliefRequest.id == request_id).first()
    if not request:
        raise HTTPException(status_code=404, detail="Request not found")

    assignment = Assignment(request_id=request_id, volunteer_id=volunteer_id, status="accepted")
    db.add(assignment)
    request.status = "assigned"

    db.commit()
    db.refresh(assignment)
    return assignment


def complete_task(db: Session, assignment_id: uuid.UUID):
    from datetime import datetime
    assignment = db.query(Assignment).filter(Assignment.id == assignment_id).first()
    if not assignment:
        # BUGFIX: previously returned None, which FastAPI tried to validate
        # against response_model=AssignmentOut and raised a 500 instead of
        # a 404. See same fix pattern in request_service.update_request_status.
        raise HTTPException(status_code=404, detail="Assignment not found")
    assignment.status = "completed"
    assignment.completed_at = datetime.utcnow()

    request = db.query(ReliefRequest).filter(ReliefRequest.id == assignment.request_id).first()
    if request:
        request.status = "resolved"

    db.commit()
    db.refresh(assignment)
    return assignment
