# R6.3 — final map: id -> handler linear (code records), descriptor records = (0x0f520..)
import json
recs = json.load(open('/workspace/lol-re/overlay-symbols/lands-eng.json'))
desc = [r for r in recs if r['linear'] < 0x10000]
code = [r for r in recs if r['linear'] >= 0x10000]
print('descriptor records:', len(desc), 'code records:', len(code))
ids_desc = set(r['id'] for r in desc)
ids_code = set(r['id'] for r in code)
print('ids with descriptor:', len(ids_desc), 'ids with code handler:', len(ids_code))
print('stub ids (descriptor only):', sorted(ids_desc - ids_code))
print('code ids sample:', sorted(ids_code)[:16])
op = json.load(open('/workspace/lol-re/ail-opcodes.json'))
ops = op['opcodes'] if isinstance(op, dict) and 'opcodes' in op else op
byname = {x['id']: x.get('name') for x in ops}
# resolve code ids to names
hits = 0
out = []
for r in code:
    nm = byname.get(r['id'])
    if nm:
        hits += 1
    out.append({'id': r['id'], 'name': nm, 'linear': hex(r['linear']),
                'argc1': r['argc1']})
print('code-record ids found in ail-opcodes.json:', hits, '/', len(code))
# seed stubs count
stubs = sorted(ids_desc - ids_code)
print('stub count:', len(stubs))
json.dump(out, open('/workspace/lol-re/overlay-symbols/id-to-handler.json', 'w'), indent=1)
print('sample:', out[:6])
