# R6 generalizer: locate + parse overlay export table in any MZ target
# record: [id:u8][flags:u8][seg:u16 LE][off:u16 LE][argc1:u8][sig:argc1], pad=00
import json, sys, collections

def try_table(raw, i):
    """Table parse: records at pad-gaps <=8; break on big gap / invalid head."""
    recs = []
    p = i
    n = len(raw)
    while len(recs) < 260:
        q = p
        while q < n and raw[q] == 0x00:
            q += 1
        if q + 7 > n:
            break
        gap = q - p
        if gap > 8:
            break
        idn = raw[q]; flags = raw[q+1]
        off = raw[q+2] | (raw[q+3] << 8)
        seg = raw[q+4] | (raw[q+5] << 8)
        argc1 = raw[q+6]
        if not (0x0e00 <= seg <= 0x2000) or argc1 > 0x40:
            break
        recs.append({'slot': len(recs), 'id': idn, 'flags': flags,
                     'seg': seg, 'off': off, 'linear': seg*16 + off,
                     'argc1': argc1, 'sig': raw[q+7:q+7+argc1].hex(' ')})
        p = q + 7 + argc1
    return recs, p

def find_tables(raw, min_recs=8):
    """Return ALL dense record runs (each >= min_recs): lands-eng has two tables."""
    n = len(raw)
    runs = []
    i = 0
    while i + 7 <= n:
        if raw[i] == 0x00:
            i += 1
            continue
        recs, end = try_table(raw, i)
        if len(recs) >= min_recs:
            runs.append((i, recs, end))
            i = max(end, i + 1)
        else:
            i += 1
    return runs

def main(path, delta, name):
    raw = open(path, 'rb').read()
    runs = find_tables(raw)
    summary = []
    for (start, recs, end) in runs:
        ids = [r['id'] for r in recs]
        code = [r for r in recs if r['linear'] >= 0x10000]
        summary.append({'table_linear_start': hex(start + delta),
                        'table_linear_end': hex(end + delta),
                        'records': len(recs), 'unique_ids': len(set(ids)),
                        'code_records': len(code),
                        'descriptor_records': len(recs) - len(code)})
        json.dump(recs, open('/workspace/lol-re/overlay-symbols/%s-table-%s.json'
                             % (name, hex(start + delta)[2:]), 'w'), indent=1)
    print(json.dumps({'binary': name, 'tables': summary}, ensure_ascii=False))

if __name__ == '__main__':
    main(sys.argv[1], int(sys.argv[2], 16), sys.argv[3])
