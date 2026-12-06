# R7.2/R7.4 — final id map over the FULL game space 0..191 (json authoritative)
import json, collections

slot = json.load(open('/workspace/lol-re/overlay-symbols/lands-eng-slotmap.json'))
comp = json.load(open('/workspace/lol-re/overlay-symbols/lands-eng-compact.json'))
op = json.load(open('/workspace/lol-re/ail-opcodes.json'))
ops = op['opcodes'] if isinstance(op, dict) and 'opcodes' in op else op
byname = {x['id']: x.get('name') for x in ops}

def group(recs):
    d = collections.defaultdict(list)
    for r in recs:
        d[r['id']].append({'linear': hex(r['linear']),
                           'argc1': r.get('argc1'), 'flags': r.get('flags')})
    return d

ga = group(slot); gb = group(comp)
game_ids = sorted(byname.keys())            # 0..191 authoritative
noise_ids = sorted((set(ga) | set(gb)) - set(game_ids))
out = []
for i in game_ids:
    out.append({'id': i, 'name': byname.get(i),
                'slot_count': len(ga.get(i, [])),
                'slot_vectors': ga.get(i, []),
                'compact_vectors': gb.get(i, [])})
json.dump({'map': out, 'parser_noise_ids_out_of_game_range': noise_ids,
           'noise_note': 'ids >191 are parser alignment-slip artifacts: records at '
                         'slot positions 7,30,65,83,89,119,126,... whose linear fields '
                         '(0xf932..0x13ff0 range) point INTO the slot-table RAM region '
                         'itself (self-reference), i.e. the byte read as "id" belongs to '
                         'the previous record\'s fields; the game opcode space is 0..191 '
                         '(ail-opcodes.json, 192 entries)'},
          open('/workspace/lol-re/overlay-symbols/lands-eng-idmap.json', 'w'), indent=1)

with_addr = [x for x in out if x['slot_vectors'] or x['compact_vectors']]
stub_noaddr = [x for x in out if not x['slot_vectors'] and not x['compact_vectors']]
print('game ids in map:', len(out))
print('with address vectors:', len(with_addr))
print('  of them named:', sum(1 for x in with_addr if x['name']),
      'nameless:', sum(1 for x in with_addr if not x['name']))
print('no vectors (name only):', len(stub_noaddr),
      'of which name=None (seed stubs):', sum(1 for x in stub_noaddr if not x['name']),
      'named-but-no-vector:', sum(1 for x in stub_noaddr if x['name']))
print('noise ids excluded:', len(noise_ids), noise_ids[:12])
