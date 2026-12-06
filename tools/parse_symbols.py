# R6.1/R6.3 — export table: [id][flags][seg:2][off:2][argc1][sig:argc1], pad-skip, 192 slots
import json
raw = open('/workspace/lol-re/targets/lands-eng.exe', 'rb').read()
DELTA = 0xD800

recs = []
p = 0x4CE60 - DELTA
while len(recs) < 192 and p + 7 <= len(raw):
    if raw[p] == 0x00:
        p += 1
        continue
    idn = raw[p]
    flags = raw[p+1]
    seg = raw[p+2] | (raw[p+3] << 8)
    off = raw[p+4] | (raw[p+5] << 8)
    argc1 = raw[p+6]
    if not (0x0e00 <= seg <= 0x2000) or argc1 > 0x40:
        p += 1
        continue
    sig = raw[p+7:p+7+argc1]
    recs.append({'slot': len(recs), 'id': idn, 'flags': flags,
                 'seg': seg, 'off': off, 'linear': seg*16 + off,
                 'argc1': argc1, 'sig': sig.hex(' ')})
    p += 7 + argc1

ids = [r['id'] for r in recs]
print('records:', len(recs), 'end linear 0x%x' % (p + DELTA))
print('unique ids:', len(set(ids)), 'count id0:', ids.count(0))
print('missing:', len(set(range(192)) - set(ids)), sorted(set(range(192)) - set(ids))[:30])
json.dump(recs, open('/workspace/lol-re/overlay-symbols/lands-eng.json', 'w'), indent=1)
for r in recs[:4]:
    print('slot=%d id=%d flags=%d seg:off=0x%04x:0x%04x lin=0x%05x argc1=%d'
          % (r['slot'], r['id'], r['flags'], r['seg'], r['off'], r['linear'], r['argc1']))
