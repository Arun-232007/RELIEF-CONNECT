"""Small shared helpers for validating incoming request payloads."""
VALID_CATEGORIES = {"food", "water", "medicine", "rescue", "shelter", "transport"}
VALID_STATUSES = {"pending", "verified", "assigned", "in_progress", "resolved", "rejected"}


def is_valid_category(category: str) -> bool:
    return category.lower() in VALID_CATEGORIES
