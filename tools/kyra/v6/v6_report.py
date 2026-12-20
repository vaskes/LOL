#!/usr/bin/env python3
"""M006 T4 -- the report numbers aggregator.

Reads the kit v6 outputs (run/MANIFEST-V6.tsv, run/AUDIT-V6.tsv,
run/json-v6/inventory-v6.json, run/CLASS-V6.tsv) and prints every measured
number that goes into docs/port/board/reports/M006-REPORT.md, so the report is
reproducible from the artifacts alone.  It measures only; it never edits a
threshold and never claims quality from structure.  Run on the kit:

    python3 tools/kyra/v6/v6_report.py --kit /home/vaskes/loltest/LOL.new
"""

import argparse
import csv
import json
import os
import sys
from collections import Counter, defaultdict


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--kit", default="/home/vaskes/loltest/LOL.new")
    args = ap.parse_args(argv)
    run = os.path.join(args.kit, "run")

    # ---- the classification
    types = {}
    with open(os.path.join(run, "CLASS-V6.tsv")) as f:
        f.readline()
        for line in f:
            p = line.rstrip("\n").split("\t")
            if len(p) >= 2:
                m = p[0][:-4] if p[0].upper().endswith(".WSA") else p[0]
                types[m] = p[1]
    tc = Counter(types.values())

    # ---- the manifest (build output)
    with open(os.path.join(run, "MANIFEST-V6.tsv")) as f:
        man = list(csv.DictReader(f, delimiter="\t"))
    n_built = len(man)
    n_ok = sum(1 for r in man if r["status"] == "OK")
    sum_dur = sum(int(r["clip_ms"]) for r in man)
    tot_events = sum(int(r["n_events"]) for r in man)
    silent_members = [r["member"] for r in man if int(r["n_events"]) == 0]

    # ---- the inventory (sounds placed)
    inv = json.load(open(os.path.join(run, "json-v6", "inventory-v6.json")))
    ev = inv["events"] if "events" in inv else [e for m in inv["members"].values() for e in m]
    n_voice = sum(1 for e in ev if e.get("kind") == "voice")
    n_sfx = sum(1 for e in ev if e.get("kind") == "sfx")
    src = Counter(e.get("wav") for e in ev if e.get("wav"))
    n_unique_src = len(src)
    reuse = sum(c for c in src.values() if c > 1)
    missing = [e for e in ev if not e.get("wav")]

    # ---- the audit
    audit = {}
    apath = os.path.join(run, "AUDIT-V6.tsv")
    checks = Counter()
    defect_members = []
    if os.path.exists(apath):
        with open(apath) as f:
            for r in csv.DictReader(f, delimiter="\t"):
                audit[r["member"]] = r
                for k in ("a", "b", "c", "e"):
                    checks[(k, r.get(k))] += 1
                if any(r.get(k) == "DEFECT" for k in ("a", "b", "c", "e")) or \
                   r.get("status", "").startswith("FAIL"):
                    defect_members.append(r["member"])
    n_audited = len(audit)
    defect_rate = len(defect_members) / 296.0

    P = print
    P("== M006 report numbers (measured from the kit v6 artifacts) ==")
    P("CLASS-V6 members: %d (types: %s)" % (len(types), dict(sorted(tc.items()))))
    P("BUILD: %d/%d OK, sum clip duration %d ms (%.1f s), events placed %d"
      % (n_ok, n_built, sum_dur, sum_dur / 1000.0, tot_events))
    P("INVENTORY events: %d (voice %d / sfx %d); unique source wavs %d; "
      "events on a reused source %d; missing wav %d %s"
      % (len(ev), n_voice, n_sfx, n_unique_src, reuse, len(missing),
         [e.get("member") for e in missing][:5]))
    P("SILENT members (0 events, silent track of clip length): %d" % len(silent_members))
    P("AUDIT: %d members audited; DEFECT members %d; defect_rate %.4f (%.2f%%)"
      % (n_audited, len(defect_members), defect_rate, defect_rate * 100))
    P("AUDIT defect members: %s" % defect_members)
    P("AUDIT check counts: %s" % dict(sorted(checks.items())))
    d_doc = sum(1 for r in audit.values() if r.get("d") == "DOC")
    P("AUDIT check (d) documented engine-tail members: %d" % d_doc)
    return 0


if __name__ == "__main__":
    sys.exit(main())