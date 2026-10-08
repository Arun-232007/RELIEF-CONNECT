# AI / Priority Pipeline

Owner: Member 5 (training pipeline + priority service) — consumed on-device
by Member 3's `core/ai/triage_classifier.dart`, and surfaced to admins via
Member 5's `features/admin/priority_screen.dart`.

## Why a triage model at all

Administrators need to classify incoming requests by urgency fast, often
with dozens of reports arriving at once during the first hours of a
disaster. ReliefConnect assists this with an automatic urgency suggestion —
`low / medium / high / critical` — that admins can always override
(see [Manual override](#manual-override)). The model is a suggestion, never
a silent auto-decision: nothing is dispatched, verified, or rejected without
an admin action.

## Where scoring happens

There are two inference paths that intentionally share the same feature
contract:

| Path | Location | When used |
|---|---|---|
| On-device | `mobile/lib/core/ai/triage_classifier.dart` (Member 3) | Every request, at submission time, offline-capable |
| Server-side | `backend/app/ai/inference.py` (this pipeline) | Manually-logged reports, re-scoring after edits, nightly audit/backfill |

Both paths load the **same** `triage_model.tflite` file, so an admin never
sees a request scored differently depending on which path handled it.

## Feature contract

The model takes a fixed 15-value vector, in this exact order (see
`FEATURE_COLUMNS` in `backend/app/ai/train.py`):

1. `description_length` — normalized to 0–1 (raw length / 250 chars, clipped)
2. `has_photo` — 0 or 1
3. `has_location` — 0 or 1
4. `keyword_medical` — 0 or 1 (keyword match against the description)
5. `keyword_trapped` — 0 or 1
6. `keyword_children` — 0 or 1
7. `keyword_elderly` — 0 or 1
8. `num_people_affected` — normalized (raw / 15, clipped)
9. `hours_since_disaster_start` — normalized (raw / 96, clipped)
10–15. one-hot `request_type` — `rescue, medicine, food, water, shelter, transport`

Neither side of the pipeline should change this order without updating the
other — that's the whole reason it's written down here rather than only in
code comments on one side.

We deliberately avoid running the free-text description through any kind
of embedding model: keyword flags are cheap enough to compute in Dart on a
low-end device with no network, which matters because this has to work
completely offline, in the same disaster conditions that motivate the rest
of the app.

## Training pipeline

```
backend/app/ai/
├── dataset/
│   └── sample_requests.csv     # labeled example requests, see below
├── train.py                    # trains a small Keras model
├── export_tflite.py            # converts + quantizes to .tflite
└── inference.py                # server-side inference path
```

1. `train.py` reads a labeled CSV, engineers the feature vector described
   above, and trains a small two-hidden-layer dense network
   (16 → 8 → 4-way softmax). This is intentionally simple: with a handful
   of structured features and four classes, a deeper model isn't needed
   and would only slow down on-device inference.
2. `export_tflite.py` converts the trained Keras model to TFLite with
   dynamic-range quantization, and can copy the result straight into
   `mobile/assets/models/triage_model.tflite` for the app to bundle.
3. The CSV columns in `dataset/sample_requests.csv` map directly onto the
   feature contract above, plus a `priority_label` training target — this
   file is a small illustrative seed set for development, not the final
   training data; production training should use anonymized historical
   request data once available.

To retrain and re-export:

```bash
cd backend/app/ai
python train.py --data dataset/sample_requests.csv --out model/
python export_tflite.py --model model/triage_model.h5 \
    --mobile-assets ../../../mobile/assets/models
```

## Priority service

`backend/app/services/priority_service.py` is what the API routes actually
call. It:

- builds a `TriageFeatures` object from a `ReliefRequest` row (keyword
  matching, normalization, and the disaster-start time lookup live here)
- calls `app.ai.inference.score_request`, which uses the exported TFLite
  model if present
- falls back to `rule_based_score`, a fully transparent point-weighted
  heuristic, whenever no exported model exists yet — this keeps local
  development and CI working before the first model has been trained, and
  gives admins an explainable cross-check during the pilot phase
- respects manual overrides permanently (see below)

## Manual override

An admin can always override the suggested priority from the priority
queue screen. Once overridden, `is_manual_override` is set on the
assignment and the automatic pipeline will not re-score that request —
the admin's judgment is final and is not silently replaced on the next
scoring pass.

## Score to label mapping

The continuous 0–100 score shown in the admin priority queue is a
probability-weighted blend across the four classes (weights: low=10,
medium=40, high=70, critical=95), so requests that land near a class
boundary are still ranked sensibly against each other rather than
collapsing to four flat buckets.

| Score range | Suggested label |
|---|---|
| 0–19 | low |
| 20–44 | medium |
| 45–74 | high |
| 75–100 | critical |

## Limitations & future work

- The current model is trained on a small illustrative dataset
  (`sample_requests.csv`); accuracy claims should not be made until it's
  retrained on real, anonymized historical requests.
- Keyword matching is English/Tamil-agnostic in its current form and only
  checks English keyword lists — extending `MEDICAL_KEYWORDS` etc. with
  Tamil equivalents is tracked as follow-up work alongside the l10n effort.
  See `mobile/lib/l10n/app_ta.arb` for the UI-string localization, which is
  separate from this keyword-matching concern.
- Peer-to-peer request propagation (out of scope for the current build,
  per the project abstract) would need this scoring to also run
  fully offline on the receiving device with no server round-trip at
  all — the on-device path already satisfies this, so no redesign should
  be needed, but it hasn't been tested under that scenario yet.
