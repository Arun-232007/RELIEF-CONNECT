# triage_model.tflite — not included yet

This folder is where `triage_model.tflite` needs to live for
`TriageClassifier` to load a real model
(see `lib/core/ai/triage_classifier.dart`).

The actual `.tflite` file is produced by Member 5's AI/priority
pipeline (`backend/app/ai/train.py` → `export_tflite.py`), not
written by hand here. Get the exported file from Member 5 and drop
it in this folder as `triage_model.tflite`.

Until it's added, `TriageClassifier.load()` will fail to find the
asset and every call to `classify()` transparently falls back to
`FeatureExtractor.fallbackPriority()` — a rule-based guess — so the
app still works end-to-end offline, just without the trained model's
accuracy.

Delete this file once the real `triage_model.tflite` is in place.
