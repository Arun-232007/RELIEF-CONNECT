from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
import uuid

from app.core.database import get_db
from app.core.dependencies import get_current_user
from app.services.assignment_service import accept_task, complete_task
from app.models.user import User
from app.schemas.assignment import AssignmentOut

router = APIRouter(prefix="/api/volunteers", tags=["volunteers"])


@router.post("/requests/{request_id}/accept", response_model=AssignmentOut)
def accept(request_id: uuid.UUID, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)):
    return accept_task(db, request_id, current_user.id)


@router.post("/assignments/{assignment_id}/complete", response_model=AssignmentOut)
def complete(assignment_id: uuid.UUID, db: Session = Depends(get_db)):
    return complete_task(db, assignment_id)