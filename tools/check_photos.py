"""Summarize V2 test OCR errors without counting true blanks as detections."""
import collections
import json
import sys


def main():
    counts = collections.Counter()
    names = set()
    for line in sys.stdin:
        row = json.loads(line)
        name = row["file"]
        if name in names or row.get("training"):
            raise ValueError("Duplicate image or training data.")
        names.add(name)
        actual = row["digits"] or "0" * 81
        target = row["expected"]
        marked = set(row["uncertain"] or []) | set(row["conflicts"] or [])
        counts["marked"] += len(marked)
        counts["located"] += row["digits"] is not None
        counts["exact"] += actual == target
        counts["photos"] += 1
        counts["givens"] += 81 - target.count("0")
        errors = []
        for i, (a, b) in enumerate(zip(actual, target, strict=True)):
            if a == b:
                continue
            counts["extra" if b == "0" else "missed" if a == "0" else "wrong"] += 1
            counts["flagged_errors"] += i in marked
            errors.append(f"r{i // 9 + 1}c{i % 9 + 1}: {a} -> {b}")
        if errors:
            print(name, ", ".join(errors))
        counts["within_one_edit"] += len(errors) <= 1
    print(json.dumps(dict(counts), sort_keys=True))
    if (counts["photos"] != 40 or counts["located"] < 40 or counts["exact"] < 36
            or counts["within_one_edit"] < 39):
        sys.exit("Expected 40 original V2 test photos without OCR regression.")


if __name__ == "__main__":
    main()
