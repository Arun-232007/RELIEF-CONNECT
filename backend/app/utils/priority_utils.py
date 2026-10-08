"""
Rule-based urgency scoring — a simple, explainable stand-in for
Member 5's on-device AI triage model. Use this on the backend as a
fallback / cross-check even after the on-device model ships.
"""
HIGH_PRIORITY_KEYWORDS = ["trapped", "injured", "child", "elderly", "bleeding", "drowning", "unconscious"]


def estimate_urgency(description: str | None, category: str) -> str:
    if not description:
        return "high" if category == "rescue" else "medium"

    text = description.lower()
    if any(word in text for word in HIGH_PRIORITY_KEYWORDS):
        return "high"
    if category in ("rescue", "medicine"):
        return "high"
    return "medium"
