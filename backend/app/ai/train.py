"""
train.py — ReliefConnect AI/Priority Pipeline

Trains a small, on-device-friendly classifier that predicts an urgency
label (low / medium / high / critical) for an incoming relief request,
using only cheap, structured features available at submission time
(no network round-trip required).

Deliberately kept lightweight: TensorFlow's Keras API with two dense
layers, small enough to convert straight to TFLite for Member 3's
on-device `triage_classifier.dart` inference path. The heavier
free-text description is reduced to a handful of keyword flags rather
than run through an embedding model, since embeddings would be too
expensive for low-end devices in a disaster scenario.

Usage:
    python train.py --data dataset/sample_requests.csv --out model/

Outputs:
    model/triage_model.h5        Keras model (for further iteration)
    model/label_encoder.json     Maps class indices back to label strings
    model/feature_columns.json   Ordered feature list the model expects
"""
from __future__ import annotations

import argparse
import json
import os

import numpy as np
import pandas as pd

REQUEST_TYPES = ["rescue", "medicine", "food", "water", "shelter", "transport"]
PRIORITY_LABELS = ["low", "medium", "high", "critical"]

FEATURE_COLUMNS = [
    "description_length",
    "has_photo",
    "has_location",
    "keyword_medical",
    "keyword_trapped",
    "keyword_children",
    "keyword_elderly",
    "num_people_affected",
    "hours_since_disaster_start",
] + [f"type_{t}" for t in REQUEST_TYPES]


def load_dataset(path: str) -> tuple[np.ndarray, np.ndarray]:
    df = pd.read_csv(path)

    # One-hot encode request_type into the fixed REQUEST_TYPES vocabulary.
    for t in REQUEST_TYPES:
        df[f"type_{t}"] = (df["request_type"] == t).astype(int)

    # Normalize a couple of unbounded numeric features so training is stable.
    df["description_length"] = df["description_length"] / 250.0
    df["hours_since_disaster_start"] = np.clip(
        df["hours_since_disaster_start"] / 96.0, 0, 1
    )
    df["num_people_affected"] = np.clip(df["num_people_affected"] / 15.0, 0, 1)

    x = df[FEATURE_COLUMNS].to_numpy(dtype="float32")
    y = df["priority_label"].map(PRIORITY_LABELS.index).to_numpy(dtype="int64")
    return x, y


def build_model(input_dim: int):
    # Imported lazily so this module can be inspected/tested without a
    # TensorFlow install (e.g. in the priority_service unit tests).
    import tensorflow as tf

    model = tf.keras.Sequential(
        [
            tf.keras.layers.Input(shape=(input_dim,)),
            tf.keras.layers.Dense(16, activation="relu"),
            tf.keras.layers.Dense(8, activation="relu"),
            tf.keras.layers.Dense(len(PRIORITY_LABELS), activation="softmax"),
        ]
    )
    model.compile(
        optimizer="adam",
        loss="sparse_categorical_crossentropy",
        metrics=["accuracy"],
    )
    return model


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--data", default="dataset/sample_requests.csv", help="Training CSV path"
    )
    parser.add_argument(
        "--out", default="model/", help="Directory to write model artifacts to"
    )
    parser.add_argument("--epochs", type=int, default=60)
    parser.add_argument("--val-split", type=float, default=0.2)
    args = parser.parse_args()

    os.makedirs(args.out, exist_ok=True)

    x, y = load_dataset(args.data)
    model = build_model(input_dim=x.shape[1])

    model.fit(
        x,
        y,
        epochs=args.epochs,
        validation_split=args.val_split,
        verbose=2,
    )

    model_path = os.path.join(args.out, "triage_model.h5")
    model.save(model_path)

    with open(os.path.join(args.out, "label_encoder.json"), "w") as f:
        json.dump({"labels": PRIORITY_LABELS}, f, indent=2)

    with open(os.path.join(args.out, "feature_columns.json"), "w") as f:
        json.dump({"features": FEATURE_COLUMNS}, f, indent=2)

    print(f"Saved trained model to {model_path}")


if __name__ == "__main__":
    main()
