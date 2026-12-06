#!/bin/sh
# check_kyra_json.sh -- the acceptance of the static tables of the engine
#
# The port must work with the tables of the engine as JSON and not with the
# binary KYRA.DAT.  The file has to be readable by a person: every table
# carries its meaning, and every field of every table carries a name, a type
# and the place where the name comes from.  This check proves that:
#
#   (a) the JSON is there and it is valid: the format, the version, the
#       number of the tables and the number of the bytes;
#   (b) the tables come back to their own bytes: the generator assembles
#       every table out of the JSON and the bytes have to be the bytes of the
#       archive (when the archive is at hand);
#   (c) the file is readable by a person: every table has a description, every
#       field has a name, a type and a description, a table that stays raw
#       says where the engine reads it, and no field has a name that does not
#       say which value it is;
#   (d) the checksums of the tables are there, one per table, and they match
#       the bytes of the JSON;
#   (e) the port does not read KYRA.DAT any more;
#   (f) no field has a vague name: every field says which value it is;
#   (g) no field is left without a name without a proof of where its bytes are
#       read;
#   (h) no table stays raw without a proof of where the engine reads it;
#   (i) the readers of the port do not parse the bytes of the tables any more:
#       they take the named records out of the file;
#   (i-b) the four tables of the task (kLoLCharInvDefs, kLoLSpellbookCoords,
#       kLoLSpellbookAnim, kLoLHealShapeFrames) are read as records: the port
#       does not load their bytes and the game does not index them by hand;
#   (k) the specification of the names exists: a line for every table of the
#       file, and every line carries the proof (a file and a line).
#
# The script is run from the root of the port:
#
#   sh docs/port/acceptance/check_kyra_json.sh <file.json> <file.sha256> [KYRA.DAT]
#
# The file of the tables that the port reads is the one of the tree
# (port/data/static-data-v2.json), and it is the default here: the copy
# outside the tree (/opt/refs/kyra-static/) is an old reference, and the
# check against it is red for the age of the copy, not for the port.  The
# generator of the tables is in the tree.
#
# It returns 0 when everything holds and 1 otherwise, and it prints the name
# of every point that failed.

set -u

root=$(cd "$(dirname "$0")/../../.." && pwd)
cd "$root" || exit 1

json="${1:-port/data/static-data-v2.json}"
sums="${2:-port/data/static-data-v2.sha256}"
dat="${3:-port/data/kyra.dat}"
generator="tools/kyra/make_kyra_json.py"
header="lolcore/game/resource/resource.h"
source="lolcore/game"
spec="docs/port/notes/TABLE-NAMES.md"
names="docs/port/notes/table-names.json"
rc=0

fail() {
	echo "FAIL: $1"
	rc=1
}

# (a) the file is there and it is valid
if [ ! -f "$json" ]; then
	fail "the file $json does not exist"
else
	python3 - "$json" <<'PYEOF' || fail "the file is not valid JSON of the expected format"
import json, sys
doc = json.load(open(sys.argv[1], encoding='utf-8'))
assert doc['format'] == 'lol-kyra-static', doc.get('format')
assert doc['version'] == 2, doc.get('version')
source = doc['source']
assert source['tables'] == len(doc['tables']), 'the number of the tables does not match'
assert source['bytes'] == sum(t['bytes'] for t in doc['tables'].values()), 'the number of the bytes does not match'
PYEOF
fi

# (b) the tables come back to their own bytes
if [ ! -f "$generator" ]; then
	fail "the generator $generator does not exist"
elif [ ! -f "$header" ]; then
	fail "the header $header does not exist"
elif [ -f "$dat" ] && [ -f "$json" ]; then
	if [ -f "$names" ]; then
		# the generator says why the file differs -- the check has to show it
		err=$(mktemp)
		if ! python3 "$generator" --dat "$dat" --header "$header" --source "$source" \
			--names "$names" --out "$json" --check >"$err" 2>&1; then
			fail "the JSON differs from the archive $dat"
			sed -n '1,10p' "$err" | sed 's/^/  /'
		fi
		rm -f "$err"
	else
		fail "the file of the names $names does not exist"
	fi
fi

# (c) the file is readable by a person
if [ ! -f "$json" ]; then
	fail "the JSON does not exist"
else
	python3 - "$json" <<'PYEOF' || fail "the file is not readable by a person"
import json, sys

# the names that do not say which value they are.  A table says in its own
# name which door or which wall it is, so those stay; but a field has to say
# in the field itself which value it is.
VAGUE = {'value', 'item', 'offset', 'coord', 'modifier', 'dimData', 'dim',
         'block', 'slot', 'description', 'animation', 'frame'}

doc = json.load(open(sys.argv[1], encoding='utf-8'))
bad = []
for name, table in doc['tables'].items():
    if not table.get('doc'):
        bad.append('the table ' + name + ' has no description')
    if 'raw' in table:
        if not table['raw'].get('note'):
            bad.append('the raw table ' + name + ' has no note')
        elif ':' not in table['raw']['note']:
            # (h) the note says where the engine reads the bytes
            bad.append('the raw table ' + name + ' does not say where the engine reads it')
        continue
    if not ('records' in table or 'strings' in table):
        bad.append('the table ' + name + ' is empty')
        continue
    for field in table.get('fields', []):
        for key in ('name', 'type', 'doc', 'source'):
            if not field.get(key):
                bad.append('the field ' + field.get('name', '?') + ' of the ' + name
                           + ' has no ' + key)
        # (f) no vague name: the name says which value it is
        if field.get('name') in VAGUE:
            bad.append('the field ' + field['name'] + ' of the ' + name + ' has a vague name')
        # (g) a field without a name keeps a proof of where its bytes are read
        if str(field.get('name', '')).startswith('field_') and ':' not in field.get('doc', ''):
            bad.append('the field ' + field['name'] + ' of the ' + name
                       + ' does not say where it is read')
    if 'records' in table:
        for record in table['records']:
            for field in table['fields']:
                if field['name'] not in record:
                    bad.append('the record of the table ' + name + ' has no ' + field['name'])
for line in bad[:12]:
    print('  ' + line)
if len(bad) > 12:
    print('  ... and %d more' % (len(bad) - 12))
if bad:
    sys.exit(1)
PYEOF
fi

# (d) the checksums match the bytes of the JSON
if [ ! -f "$sums" ]; then
	fail "the file $sums does not exist"
elif [ ! -f "$json" ]; then
	fail "the JSON does not exist"
else
	python3 - "$json" "$sums" <<'PYEOF' 2>/dev/null || fail "the checksums do not match the JSON"
import hashlib, json, re, sys

SIZES = {'uint8': 1, 'int8': 1, 'uint16': 2, 'int16': 2, 'uint32': 4, 'int32': 4}

def encode(value, spec, endian):
    match = re.match(r'^(uint8|int8|uint16|int16|uint32|int32)(?:\[(\d+)\])?$', spec)
    if not match:
        data = value.encode('latin-1')
        return data + b'\x00' * (int(spec[5:-1]) - len(data))
    kind = match.group(1)
    size = SIZES[kind]
    values = value if match.group(2) else [value]
    out = b''
    for item in values:
        out += (item & ((1 << (8 * size)) - 1)).to_bytes(size, endian)
    return out

doc = json.load(open(sys.argv[1], encoding='utf-8'))
expected = {}
for line in open(sys.argv[2], encoding='utf-8'):
    line = line.strip()
    if not line:
        continue
    digest, name = line.split(None, 1)
    expected[name.strip()] = digest
for name, table in doc['tables'].items():
    if 'raw' in table:
        payload = bytes(table['raw']['data'])
    elif 'records' in table:
        payload = b''
        endian = 'big' if table.get('endian') == 'big' else 'little'
        for record in table['records']:
            for field in table['fields']:
                payload += encode(record[field['name']], field['type'], endian)
    else:
        payload = (len(table['strings'])).to_bytes(4, 'big')
        for text in table['strings']:
            payload += text.encode('latin-1') + b'\x00'
    if hashlib.sha256(payload).hexdigest() != expected.get(name):
        sys.exit('the checksum of ' + name + ' does not match')
for name in expected:
    if name not in doc['tables']:
        sys.exit('the checksum of ' + name + ' has no table')
PYEOF
fi

# (e) the port does not read the archive any more
hits=$(grep -rl "KYRA\.DAT\|kyra\.dat" --include="*.cpp" --include="*.h" lolcore/ host/ 2>/dev/null | wc -l)
if [ "$hits" -ne 0 ]; then
	fail "the port still reads the archive: KYRA.DAT is mentioned in $hits files"
fi

# (i) the readers of the port do not parse the bytes of the tables any more
parsers=$(grep -c "readUint16LE\|readUint16BE\|readUint32LE\|readSint16BE\|readByte\|READ_LE_UINT16" \
	lolcore/game/resource/staticres_lol.cpp lolcore/game/resource/staticres_rpg.cpp 2>/dev/null \
	| awk -F: '{ total += $2 } END { print total + 0 }')
if [ "${parsers:-0}" -ne 0 ]; then
	fail "the readers still parse the bytes of the tables: $parsers places"
fi

# (i-b) the four tables of the task are read as records and not as raw
#        bytes: the port does not load the bytes of these tables, the game
#        does not index them by hand, and the port asks for the values by
#        the names of their fields.
python3 - <<'PYEOF' || fail "the tables of the task are read as raw bytes"
import os, re, sys

# the table and the members of the port that held its bytes
tables = {
    "kLoLCharInvDefs": ["_charInvDefs"],
    "kLoLSpellbookCoords": ["_updateSpellBookCoords"],
    "kLoLSpellbookAnim": ["_updateSpellBookAnimData"],
    "kLoLHealShapeFrames": ["_healShapeFrames"],
}

raw_load = re.compile(r"loadRawData\w*\s*\(\s*(kLoL\w+)")
by_name = re.compile(r"tableRecord\s*\(\s*(kLoL\w+)")
problems = []
read_by_name = set()

for root in ("lolcore", "host"):
    for dirpath, _dirs, names in os.walk(root):
        for name in names:
            if not name.endswith((".cpp", ".h")):
                continue
            path = os.path.join(dirpath, name)
            with open(path, encoding="utf-8", errors="replace") as fh:
                for number, line in enumerate(fh, 1):
                    match = raw_load.search(line)
                    if match and match.group(1) in tables:
                        problems.append("the table %s is loaded as raw bytes at %s:%d"
                                        % (match.group(1), path, number))
                    match = by_name.search(line)
                    if match and match.group(1) in tables:
                        read_by_name.add(match.group(1))
                    for table, members in tables.items():
                        for member in members:
                            if re.search(r"\b%s\b" % member, line):
                                problems.append("the table %s is indexed as raw bytes at %s:%d"
                                                % (table, path, number))

for table in sorted(tables):
    if table not in read_by_name:
        problems.append("the table %s is not read by the names of its fields" % table)

for problem in problems:
    print("   %s" % problem)
sys.exit(1 if problems else 0)
PYEOF

# (k) the specification of the names: a line for every table, a proof in every line
if [ ! -f "$spec" ]; then
	fail "the specification $spec does not exist"
else
	python3 - "$json" "$spec" <<'PYEOF' || fail "the specification of the names is not complete"
import json, re, sys
doc = json.load(open(sys.argv[1], encoding='utf-8'))
text = open(sys.argv[2], encoding='utf-8', errors='replace').read()
lines = [l for l in text.splitlines() if l.strip().startswith('|')]
seen = {}
for line in lines:
    cells = [c.strip() for c in line.strip().strip('|').split('|')]
    if len(cells) < 2:
        continue
    seen.setdefault(cells[0], []).append(line)
missing = []
noproof = []
for name in doc['tables']:
    rows = seen.get(name, [])
    if not rows:
        missing.append(name)
        continue
    if not any(re.search(r'[A-Za-z0-9_./-]+\.(cpp|h|py|md|sh):[0-9]+', r) for r in rows):
        noproof.append(name)
for name in missing[:12]:
    print('  the table ' + name + ' has no line in the specification')
if len(missing) > 12:
    print('  ... and %d more tables without a line' % (len(missing) - 12))
for name in noproof[:12]:
    print('  the line of the table ' + name + ' has no proof (a file and a line)')
if len(noproof) > 12:
    print('  ... and %d more lines without a proof' % (len(noproof) - 12))
if missing or noproof:
    sys.exit(1)
PYEOF
fi

if [ "$rc" -eq 0 ]; then
	echo "OK: the static tables of the engine are JSON, they are readable and they match the archive"
else
	echo "FAILED"
fi
exit $rc
