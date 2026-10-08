"""
export_tflite.py — ReliefConnect AI/Priority Pipeline

Converts the Keras model produced by train.py into a quantized TFLite
model, then copies it to the exact path Member 3's on-device inference
code (mobile/lib/core/ai/triage_classifier.dart) expects to bundle:

    mobile/assets/models/triage_model.tflite

This is the hand-off point between the server-side training pipeline
(owned by Member 5) and the on-device offline triage feature (owned by
Member 3) — the two halves agreed to keep the same feature order and
label order documented in docs/ai_triage.md so neither side has to
guess at the other's contract.

Usage:
    python export_tflite.py --model model/triage_model.h5 \
        --mobile-assets ../../../mobile/assets/models
"""
from __future__ import annotations

import argparse
import os
import shutil


def convert(model_path: str, output_path: str, quantize: bool = True) -> None:
    import tensorflow as tf

    model = tf.keras.models.load_model(model_path)
    converter = tf.lite.TFLiteConverter.from_keras_model(model)

    if quantize:
        # Dynamic-range quantization: shrinks the model for low-end
        # devices without needing a representative dataset, at a small
        # accuracy cost that's acceptable for a 4-class urgency label.
        converter.optimizations = [tf.lite.Optimize.DEFAULT]

    tflite_model = converter.convert()

    os.makedirs(os.path.dirname(output_path), exist_ok=True)
    with open(output_path, "wb") as f:
        f.write(tflite_model)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--model", default="model/triage_model.h5")
    parser.add_argument("--out", default="model/triage_model.tflite")
    parser.add_argument(
        "--mobile-assets",
        default=None,
        help=(
            "If set, also copy the converted .tflite into this directory "
            "as triage_model.tflite for the Flutter app to bundle."
        ),
    )
    parser.add_argument(
        "--no-quantize",
        action="store_true",
        help="Skip dynamic-range quantization (debug builds only).",
    )
    args = parser.parse_args()

    convert(args.model, args.out, quantize=not args.no_quantize)
    print(f"Wrote {args.out}")

    if args.mobile_assets:
        dest = os.path.join(args.mobile_assets, "triage_model.tflite")
        os.makedirs(args.mobile_assets, exist_ok=True)
        shutil.copyfile(args.out, dest)
        print(f"Copied model to {dest} for the mobile app to bundle")


if __name__ == "__main__":
    main()
