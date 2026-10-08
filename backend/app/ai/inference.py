"""
inference.py — ReliefConnect AI/Priority Pipeline

Server-side counterpart to the on-device triage classifier. Most
requests are scored on the volunteer's / affected person's own device
(offline-first), but the server needs its own inference path for:

  - requests submitted through channels that bypass the mobile app
    (e.g. an admin logging a phone-call report manually)
  - re-scoring after an admin edits a request's description
  - nightly backfill/audit jobs that compare on-device scores against
    a fresh server-side run, to catch model drift between app versions

This intentionally mirrors the feature engineering in train.py exactly
— see docs/ai_triage.md for the shared feature contract.
"""
from __future__ import annotations

import json
import os
from dataclasses import dataclass
from functools import lru_cache
from typing import Optional

from app.ai.train import FEATURE_COLUMNS, PRIORITY_LABELS, REQUEST_TYPES

MODEL_DIR = os.environ.get("TRIAGE_MODEL_DIR", os.path.join(os.path.dirname(__file__), "model"))


@dataclass
class TriageFeatures:
    request_type: str
    description_length: int
    has_photo: bool
    has_location: bool
    keyword_medical: bool
    keyword_trapped: bool
    keyword_children: bool
    keyword_elderly: bool
    num_people_affected: int
    hours_since_disaster_start: float

    def to_vector(self) -> list[float]:
        base = {
            "description_length": min(self.description_length / 250.0, 1.0),
            "has_photo": int(self.has_photo),
            "has_location": int(self.has_location),
            "keyword_medical": int(self.keyword_medical),
            "keyword_trapped": int(self.keyword_trapped),
            "keyword_children": int(self.keyword_children),
            "keyword_elderly": int(self.keyword_elderly),
            "num_people_affected": min(self.num_people_affected / 15.0, 1.0),
            "hours_since_disaster_start": min(
                self.hours_since_disaster_start / 96.0, 1.0
            ),
        }
        for t in REQUEST_TYPES:
            base[f"type_{t}"] = 1 if self.request_type == t else 0

        return [base[col] for col in FEATURE_COLUMNS]


@dataclass
class TriageResult:
    label: str
    score: float  # 0-100 urgency score, for display/ranking
    confidence: float  # model's softmax confidence in `label`


@lru_cache(maxsize=1)
def _load_interpreter():
    """Lazily loads the TFLite interpreter, cached for the process
    lifetime so repeated requests don't pay model-load cost."""
    import tensorflow as tf

    model_path = os.path.join(MODEL_DIR, "triage_model.tflite")
    interpreter = tf.lite.Interpreter(model_path=model_path)
    interpreter.allocate_tensors()
    return interpreter


def score_request(features: TriageFeatures) -> TriageResult:
    """Runs the triage model on a single request's features.

    Falls back to `priority_service.rule_based_score` (a transparent,
    dependency-free heuristic) if no exported model is present yet —
    this keeps local dev and CI working before the first model has
    been trained.
    """
    model_path = os.path.join(MODEL_DIR, "triage_model.tflite")
    if not os.path.exists(model_path):
        from app.services.priority_service import rule_based_score

        return rule_based_score(features)

    import numpy as np

    interpreter = _load_interpreter()
    input_details = interpreter.get_input_details()
    output_details = interpreter.get_output_details()

    vector = np.array([features.to_vector()], dtype="float32")
    interpreter.set_tensor(input_details[0]["index"], vector)
    interpreter.invoke()
    probabilities = interpreter.get_tensor(output_details[0]["index"])[0]

    class_index = int(np.argmax(probabilities))
    label = PRIORITY_LABELS[class_index]
    confidence = float(probabilities[class_index])

    # Map the 4-class distribution to a continuous 0-100 score so the
    # admin priority queue can rank same-label requests against each other.
    weights = {"low": 10, "medium": 40, "high": 70, "critical": 95}
    score = sum(weights[PRIORITY_LABELS[i]] * float(p) for i, p in enumerate(probabilities))

    return TriageResult(label=label, score=round(score, 1), confidence=round(confidence, 3))


def score_batch(features_list: list[TriageFeatures]) -> list[TriageResult]:
    return [score_request(f) for f in features_list]
