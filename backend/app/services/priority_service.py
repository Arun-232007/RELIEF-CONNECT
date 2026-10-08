"""
priority_service.py — ReliefConnect AI/Priority Pipeline

Business-logic layer that sits between the API routes (api/requests.py,
an admin-priority-queue endpoint) and the AI inference module. Responsible
for:

  - turning a RequestPhoto/ReliefRequest ORM row into TriageFeatures
  - calling app.ai.inference for a model score, with a transparent
    rule-based fallback when no trained model is available
  - respecting manual admin overrides (an override always wins and is
    never re-scored automatically)
  - keeping the priority_score / priority fields on relief_request.py
    in sync after verification or edits

Kept separate from app/ai so the AI package can be swapped or retrained
independently of how the rest of the backend consumes a priority.
"""
from __future__ import annotations

from dataclasses import dataclass
from datetime import datetime, timezone
from typing import Optional

from app.ai.inference import TriageFeatures, TriageResult, score_request

MEDICAL_KEYWORDS = {
    "bleeding", "unconscious", "injury", "injured", "pregnant", "diabetic",
    "medicine", "medication", "wound", "chest pain", "breathing",
}
TRAPPED_KEYWORDS = {"trapped", "stuck", "collapsed", "buried", "stranded"}
CHILDREN_KEYWORDS = {"child", "children", "infant", "baby", "kid", "kids"}
ELDERLY_KEYWORDS = {"elderly", "old age", "senior", "grandmother", "grandfather"}


def _keyword_hit(text: str, keywords: set[str]) -> bool:
    lowered = text.lower()
    return any(kw in lowered for kw in keywords)


def extract_features(
    *,
    request_type: str,
    description: str,
    has_photo: bool,
    has_location: bool,
    num_people_affected: int,
    disaster_start: Optional[datetime],
    now: Optional[datetime] = None,
) -> TriageFeatures:
    """Builds the model's feature vector from raw request fields.

    `disaster_start` should come from the active AffectedZone/alert
    context; if unknown, we conservatively assume the disaster started
    now (i.e. treat the request as very fresh).
    """
    now = now or datetime.now(timezone.utc)
    hours_since_start = 0.0
    if disaster_start is not None:
        hours_since_start = max((now - disaster_start).total_seconds() / 3600.0, 0.0)

    return TriageFeatures(
        request_type=request_type,
        description_length=len(description or ""),
        has_photo=has_photo,
        has_location=has_location,
        keyword_medical=_keyword_hit(description, MEDICAL_KEYWORDS),
        keyword_trapped=_keyword_hit(description, TRAPPED_KEYWORDS),
        keyword_children=_keyword_hit(description, CHILDREN_KEYWORDS),
        keyword_elderly=_keyword_hit(description, ELDERLY_KEYWORDS),
        num_people_affected=num_people_affected,
        hours_since_disaster_start=hours_since_start,
    )


def rule_based_score(features: TriageFeatures) -> TriageResult:
    """Transparent heuristic used when no trained model is present
    (fresh dev environment, or as an explainable cross-check against
    the model's output during the pilot phase).

    Weighted points, capped at 100:
      rescue request type       : +35
      medical keyword           : +25
      trapped keyword           : +25
      children or elderly       : +10 each
      >5 people affected        : +10
      request is very recent    : +10 (<6h since disaster start)
    """
    score = 0.0
    if features.request_type == "rescue":
        score += 35
    if features.keyword_medical:
        score += 25
    if features.keyword_trapped:
        score += 25
    if features.keyword_children:
        score += 10
    if features.keyword_elderly:
        score += 10
    if features.num_people_affected > 5:
        score += 10
    if features.hours_since_disaster_start < 6:
        score += 10

    score = min(score, 100.0)

    if score >= 75:
        label = "critical"
    elif score >= 45:
        label = "high"
    elif score >= 20:
        label = "medium"
    else:
        label = "low"

    return TriageResult(label=label, score=round(score, 1), confidence=0.5)


@dataclass
class PriorityAssignment:
    priority_label: str
    priority_score: float
    is_manual_override: bool
    scored_at: datetime


def compute_priority(
    *,
    request_type: str,
    description: str,
    has_photo: bool,
    has_location: bool,
    num_people_affected: int,
    disaster_start: Optional[datetime] = None,
    manual_override: Optional[str] = None,
) -> PriorityAssignment:
    """Single entry point used by the requests/priority-queue API routes.

    If `manual_override` is provided (an admin already set a priority
    for this request), it is returned as-is with a fixed high-confidence
    score band and is never silently overwritten by a later re-score.
    """
    if manual_override:
        band = {"low": 10.0, "medium": 40.0, "high": 70.0, "critical": 95.0}
        return PriorityAssignment(
            priority_label=manual_override,
            priority_score=band.get(manual_override, 50.0),
            is_manual_override=True,
            scored_at=datetime.now(timezone.utc),
        )

    features = extract_features(
        request_type=request_type,
        description=description,
        has_photo=has_photo,
        has_location=has_location,
        num_people_affected=num_people_affected,
        disaster_start=disaster_start,
    )
    result = score_request(features)

    return PriorityAssignment(
        priority_label=result.label,
        priority_score=result.score,
        is_manual_override=False,
        scored_at=datetime.now(timezone.utc),
    )
