# R7.6 — body cross-check on sample ids: strip headers, print original code body
import json, re

d = json.load(open('/workspace/lol-re/overlay-symbols/lands-eng-idmap-bodies.json'))
for tid in [8, 20, 38, 51, 76, 116, 127]:
    x = [y for y in d['map'] if y['id'] == tid][0]
    print('=' * 70)
    print('id=%d name=%s vectors=%s' % (tid, x['name'],
          [v['linear'] for v in x['slot_vectors'] + x['compact_vectors']]))
    for ob in x['body_original']:
        body = '\n'.join(l for l in ob['pseudo'].splitlines() if not l.startswith('//'))
        print('--- ORIGINAL %s:\n%s' % (ob['func'], body[:900].strip()))
    print('--- SCUMMVM:\n%s' % (x['body_scummvm'][:900] if x['body_scummvm'] else 'NONE'))
