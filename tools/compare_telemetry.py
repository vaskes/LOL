#!/usr/bin/env python3
"""W2e comparator: diff two telemetry JSONL logs, report first divergence.

Normalisation before comparison (volatile by design):
  - frame        : absolute tick counter, differs run-to-run
  - rng_*        : RNG stream is seed-random by design (documented in the prompt)
  - ail_op_id    : numeric script-dispatch id kept for context, not identity
Everything else (room, x, y, hp, flags, inventory) is compared exactly.
"""
import json
import sys

VOLATILE = ("frame", "rng_draws", "rng_values", "rng_overflow", "ail_op_id")


def load(path):
    out = []
    with open(path) as fh:
        for ln in fh:
            ln = ln.strip()
            if ln:
                out.append(json.loads(ln))
    return out


def norm(rec):
    return {k: v for k, v in sorted(rec.items()) if k not in VOLATILE}


def main():
    if len(sys.argv) != 3:
        sys.exit("usage: compare_telemetry.py A.jsonl B.jsonl")
    a, b = load(sys.argv[1]), load(sys.argv[2])
    if len(a) != len(b):
        print(f"DIVERGENCE: length {len(a)} vs {len(b)}")
        k = min(len(a), len(b))
        print(f"first extra record ({sys.argv[1 if len(a) > len(b) else 2]} "
              f"index {k}): {json.dumps(norm(a[k] if len(a) > k else b[k]))}")
        sys.exit(1)
    for i, (ra, rb) in enumerate(zip(a, b)):
        na, nb = norm(ra), norm(rb)
        if na != nb:
            print(f"FIRST DIVERGENCE at record {i} (of {len(a)}):")
            for line in (f"  A[{i-1}]: {json.dumps(norm(a[i-1]))}" if i else "",
                         f"  A[{i}]: {json.dumps(na)}",
                         f"  B[{i}]: {json.dumps(nb)}",
                         f"  B[{i+1}]: {json.dumps(norm(b[i+1]))}" if i + 1 < len(b) else ""):
                if line:
                    print(line)
            keys = sorted(set(na) | set(nb))
            for k in keys:
                if na.get(k) != nb.get(k):
                    print(f"  field {k!r}: {na.get(k)!r} vs {nb.get(k)!r}")
            sys.exit(1)
    print(f"identical: {len(a)} records, first={json.dumps(norm(a[0])) if a else 'empty'}")


if __name__ == "__main__":
    main()
