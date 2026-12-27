# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5", "scikit-learn==1.10.0"]
# ///
"""Train the tiny offline OCR model using only segmented V2 training cells.

See docs/SCANNING.md for provenance, license and input generation. No digit or
photo data is downloaded or read by the installed app at training time.
"""

import argparse
import base64
import json
from pathlib import Path

import numpy as np
from sklearn.neural_network import MLPClassifier


def samples(path):
    """Read features produced by photo_audit.dart --align-training only."""
    rows = [json.loads(line) for line in path.read_text().splitlines()]
    if len(rows) != 160 or not all(row.get("training") for row in rows):
        raise ValueError("Expected the 160 labelled V2 training records.")
    for row in rows:
        for value, data in zip(row["expected"], row["features"], strict=True):
            if data:
                pixels = np.frombuffer(base64.b64decode(data), dtype=np.uint8)
                yield row["file"], int(value), pixels


def fit(inputs, labels):
    """Fit one fully connected ReLU layer, then a ten-class softmax."""
    model = MLPClassifier(
        hidden_layer_sizes=(64,),
        max_iter=150,
        tol=0.00002,
        alpha=0.001,
        learning_rate_init=0.003,
        random_state=23,
    )
    # Blank cells with artifacts are much rarer than printed digits.
    weights = np.where(labels == 0, 5.0, 1.0)
    model.fit(inputs, labels, sample_weight=weights)
    return model


def main():
    """Write a new model, optionally validating on training-only folds."""
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("features", type=Path)
    parser.add_argument("model", type=Path)
    parser.add_argument("--validate", action="store_true")
    args = parser.parse_args()
    names, labels, inputs = zip(*samples(args.features), strict=True)
    inputs = np.asarray(inputs, dtype=np.float32) / 255.0
    labels = np.asarray(labels)
    if args.validate:
        groups = np.arange(len(set(names))) % 5
        np.random.default_rng(85).shuffle(groups)
        assignment = dict(zip(sorted(set(names)), groups, strict=True))
        folds = np.array([assignment[name] for name in names])
        errors = []
        for fold in range(5):
            train = folds != fold
            model = fit(inputs[train], labels[train])
            predicted = model.predict(inputs[~train])
            for i, pick in zip(np.where(~train)[0], predicted, strict=True):
                if pick != labels[i]:
                    errors.append(f"{names[i]}: {labels[i]} → {pick}")
        print(f"Grouped by file: {len(errors)}/{len(labels)} errors")
        print(", ".join(errors[:30]))
    model = fit(inputs, labels)
    if list(model.classes_) != list(range(10)):
        raise ValueError("All ten classes, including artifacts, are required.")
    with args.model.open("wb") as out:
        out.write(b"SSD1")
        for weights, bias in zip(model.coefs_, model.intercepts_, strict=True):
            weights.T.astype("<f4").tofile(out)
            bias.astype("<f4").tofile(out)
    print(len(labels), "samples;", args.model.stat().st_size, "bytes")


if __name__ == "__main__":
    main()
