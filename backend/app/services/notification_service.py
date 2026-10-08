"""
Push notification handling. For the hackathon this writes a Notification
row (polled by the app) instead of wiring up real FCM -- swap in Firebase
Cloud Messaging here later if there's time.

notify_nearby_volunteers now does real distance filtering: it joins
VolunteerProfile to get each volunteer's last-known location and only
notifies volunteers within NEARBY_RADIUS_KM of the request. Volunteers
with no location on file yet (current_latitude/longitude are None) are
still notified -- better a volunteer sees an irrelevant alert than a
request gets zero eligible responders before enough volunteers have
shared their location.
"""
from sqlalchemy.orm import Session

from app.models.notification import Notification
from app.models.user import User
from app.models.volunteer import VolunteerProfile
from app.models.relief_request import ReliefRequest
from app.utils.location_utils import distance_km

# How far (in km) a volunteer can be from a request and still get notified.
NEARBY_RADIUS_KM = 15.0


def _volunteer_distance_km(volunteer: VolunteerProfile, request: ReliefRequest):
    """Distance in km between a volunteer's last-known location and the
    request, or None if either side is missing coordinates."""
    if request.latitude is None or request.longitude is None:
        return None
    if not volunteer.current_latitude or not volunteer.current_longitude:
        return None
    try:
        v_lat = float(volunteer.current_latitude)
        v_lon = float(volunteer.current_longitude)
    except (TypeError, ValueError):
        return None
    return distance_km(v_lat, v_lon, request.latitude, request.longitude)


def notify_nearby_volunteers(db: Session, request: ReliefRequest):
    volunteers = db.query(User).filter(User.role == "volunteer").all()
    if not volunteers:
        return

    profiles = {
        p.user_id: p
        for p in db.query(VolunteerProfile)
        .filter(VolunteerProfile.user_id.in_([v.id for v in volunteers]))
        .all()
    }

    for v in volunteers:
        profile = profiles.get(v.id)
        distance = _volunteer_distance_km(profile, request) if profile else None

        # Skip volunteers we know for certain are out of range. Volunteers
        # with no profile / no location on file fall through (distance is
        # None) and still get notified.
        if distance is not None and distance > NEARBY_RADIUS_KM:
            continue

        body = f"{request.category.title()} needed near {request.pincode or 'you'}"
        if distance is not None:
            body += f" ({distance:.1f} km away)"

        db.add(Notification(
            user_id=v.id,
            title="New verified request nearby",
            body=body,
        ))
    db.commit()
