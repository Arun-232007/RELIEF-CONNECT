from sqlalchemy.orm import Session
import uuid

from app.models.alert import Alert
from app.schemas.alert import CreateAlertPayload


def publish_alert(db: Session, payload: CreateAlertPayload, published_by: uuid.UUID) -> Alert:
    alert = Alert(
        title=payload.title,
        message=payload.message,
        severity=payload.severity,
        zone=payload.zone,
        published_by=published_by,
    )
    db.add(alert)
    db.commit()
    db.refresh(alert)
    return alert


def list_alerts(db: Session):
    return db.query(Alert).order_by(Alert.created_at.desc()).all()
