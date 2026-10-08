from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.dependencies import require_role
from app.schemas.alert import CreateAlertPayload
from app.services.alert_service import publish_alert, list_alerts

router = APIRouter(prefix="/api/alerts", tags=["alerts"])


@router.post("")
def create_alert(
    payload: CreateAlertPayload,
    db: Session = Depends(get_db),
    current_user=Depends(require_role("admin")),
):
    return publish_alert(db, payload, current_user.id)


@router.get("")
def get_alerts(db: Session = Depends(get_db)):
    return list_alerts(db)
