#!/usr/bin/env python3
"""M006 artifact corrections F7/F8 -- a POST-PASS over the kit v6 artifacts.

This tool fixes two artifact defects found by the architect review WITHOUT
re-building, re-encoding, or changing any T1/T2/T3 check, threshold, or the
frozen audit code.  It does NOT edit v6_audit.py: the frozen audit code
(sha256 1cb89cfb34ce9f7af49c7387f6b8cc2247389e4a70327ff3ed60f3ed91d85d0e)
stays exactly the code that produced the checks; this is a separate artifact
post-pass over the already-written TSVs.

F7 -- run/LISTEN-V6.tsv had clip_ms = "?" on all rows: LISTEN was generated
while run/MANIFEST-V6.tsv was temporarily truncated by a `--only` test build,
so the per-member manifest lookup missed and clip_ms fell back to "?" (the
n_events column survived via the inventory fallback).  This fills clip_ms from
the now-complete MANIFEST-V6.tsv (the LISTEN member, with or without .WSA, maps
to the MANIFEST member).

F8 -- run/AUDIT-V6.tsv carries a `status` column the audit left empty in every
row.  This fills it by a post-pass over the EXISTING checks: status = OK when
a, b, c, e are all OK and d is OK or DOC; otherwise DEFECT.  No check value is
recomputed or altered -- only the empty status column is filled.

Run on the kit:  python3 tools/kyra/v6/v6_artifacts.py [KIT]
"""

import os
import sys


def read_tsv(path):
    with open(path) as f:
        return [ln.rstrip("\n").split("\t") for ln in f]


def write_tsv(path, rows):
    with open(path, "w") as f:
        for r in rows:
            f.write("\t".join(r) + "\n")


def norm(member):
    return member[:-4] if member.upper().endswith(".WSA") else member


def main(argv=None):
    argv = argv if argv is not None else sys.argv[1:]
    kit = argv[0] if argv else "/home/vaskes/loltest/LOL.new"
    run = os.path.join(kit, "run")

    # ---- F7: LISTEN-V6.tsv clip_ms from the complete MANIFEST-V6.tsv
    man = read_tsv(os.path.join(run, "MANIFEST-V6.tsv"))
    mh = man[0]
    mi = {k: i for i, k in enumerate(mh)}
    clips = {norm(r[0]): r[mi["clip_ms"]] for r in man[1:]}
    listen = read_tsv(os.path.join(run, "LISTEN-V6.tsv"))
    lh = listen[0]
    li = lh.index("clip_ms")
    fixed = 0
    q = 0
    for r in listen[1:]:
        m2 = norm(r[0])
        if m2 in clips:
            r[li] = clips[m2]
            fixed += 1
        if r[li] == "?":
            q += 1
    write_tsv(os.path.join(run, "LISTEN-V6.tsv"), listen)
    print("F7 LISTEN-V6.tsv: clip_ms filled %d rows, '?' remaining %d" % (fixed, q))

    # ---- F8: AUDIT-V6.tsv status by a post-pass over the existing checks
    audit = read_tsv(os.path.join(run, "AUDIT-V6.tsv"))
    ah = audit[0]
    ai = {k: i for i, k in enumerate(ah)}
    si = ah.index("status")
    ok = 0
    defect = 0
    for r in audit[1:]:
        a = r[ai["a"]]
        b = r[ai["b"]]
        c = r[ai["c"]]
        e = r[ai["e"]]
        d = r[ai["d"]]
        st = "OK" if (a == "OK" and b == "OK" and c == "OK" and e == "OK"
                      and d in ("OK", "DOC")) else "DEFECT"
        r[si] = st
        if st == "OK":
            ok += 1
        else:
            defect += 1
    write_tsv(os.path.join(run, "AUDIT-V6.tsv"), audit)
    print("F8 AUDIT-V6.tsv: status OK %d / DEFECT %d (post-pass; v6_audit.py NOT edited)"
          % (ok, defect))
    return 0


if __name__ == "__main__":
    sys.exit(main())