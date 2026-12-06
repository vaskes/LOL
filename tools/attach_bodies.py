# R7.5 — attach bodies: id -> original pseudo body (oracle) + olol_* ScummVM body
import json, re, os

idmap = json.load(open('/workspace/lol-re/overlay-symbols/lands-eng-idmap.json'))
procs = json.load(open('/workspace/lol-re/decomp/lands-eng/procedures.json'))
SRC = '/workspace/lol/scummvm-2026.4.0/engines/kyra/script/script_lol.cpp'

# function address ranges: procedures sorted by address, end = next start
funcs = []
for p in procs:
    a = int(p['address'], 16)
    funcs.append((a, p['value']))
funcs.sort()
addrs = [a for a, _ in funcs]

def owner(linear_hex):
    lin = int(linear_hex, 16)
    import bisect
    i = bisect.bisect_right(addrs, lin) - 1
    if i < 0:
        return None, None
    start = addrs[i]
    end = addrs[i + 1] if i + 1 < len(addrs) else 0x30000
    return start, lin < end

# original bodies: pseudo file per function
PSEUDO = '/workspace/lol-re/decomp/lands-eng/pseudo/functions'
pcache = {}
def body_for(linear_hex):
    start, in_range = owner(linear_hex)
    if start is None:
        return None
    fn = os.path.join(PSEUDO, '0x%x.c' % start)
    if fn in pcache:
        return pcache[fn]
    if not os.path.exists(fn):
        pcache[fn] = None
        return None
    txt = open(fn).read()
    pcache[fn] = (hex(start), txt)
    return pcache[fn]

# ScummVM olol bodies: parse function definitions
src = open(SRC).read()
def parse_olol():
    d = {}
    for m in re.finditer(r'\b(olol_[A-Za-z0-9_]+|o1_[A-Za-z0-9_]+)\s*\(', src):
        name = m.group(1)
        if name in d:
            continue
        # brace match from first '{' after the paren group
        i = src.find('(', m.end() - 1)
        j = src.find(')', i)
        k = src.find('{', j)
        if k < 0:
            continue
        depth = 0
        e = k
        while e < len(src):
            if src[e] == '{':
                depth += 1
            elif src[e] == '}':
                depth -= 1
                if depth == 0:
                    break
            e += 1
        sig_start = src.rfind('\n', 0, m.start())
        d[name] = src[sig_start + 1:e + 1].strip()
    return d

olol = parse_olol()
print('scummvm bodies parsed:', len(olol))

count_attached = 0
for x in idmap['map']:
    x['body_original'] = []
    seen = set()
    for v in x['slot_vectors'] + x['compact_vectors']:
        b = body_for(v['linear'])
        if b and b[0] not in seen:
            seen.add(b[0])
            x['body_original'].append({'func': b[0], 'pseudo': b[1]})
    if x['body_original']:
        count_attached += 1
    x['body_scummvm'] = olol.get(x['name'])
print('ids with original body attached:', count_attached, '/192')
print('ids with scummvm body attached:',
      sum(1 for x in idmap['map'] if x['body_scummvm']), '/192')
json.dump(idmap, open('/workspace/lol-re/overlay-symbols/lands-eng-idmap-bodies.json', 'w'), indent=1)
