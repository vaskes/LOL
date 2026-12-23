#!/usr/bin/env bash
# Wave 1 driver: extract each class, commit it separately (brief §3/§5).
set -euo pipefail
export PATH=/root/.local/bin:$PATH
cd /workspace/lol

CLASSLIST="$@"
for cls in $CLASSLIST; do
  line=$(python3 tools/extract.py "$cls" | tail -1)
  echo "== $cls: $line"
  python3 - "$cls" <<'EOF'
import json, sys
cls = sys.argv[1]
recs = json.load(open('extracted/manifest.json'))
paths = [r['output_path'] for r in recs if r['class'] == cls]
# text json for language classes
if cls in ('ENG','FRE','GER'):
    paths += [r.get('text_output_path') for r in recs if r.get('text_output_path','').endswith(cls.lower()+'.json')]
paths = sorted(set(paths))
with open('.addlist.txt','w') as f:
    f.write('\n'.join(paths)+'\n')
print(f"{cls}: {len(paths)} paths staged")
EOF
  n=$(grep -c . .addlist.txt)
  xargs -a .addlist.txt -d '\n' git add
  git commit -q -m "Wave 1: extracted class .$cls — $(echo "$line" | grep -o 'extracted [0-9]*' | awk '{print $2}') assets, sha256 verified $(echo "$line" | grep -o 'verified [0-9]*' | awk '{print $2}')/$(echo "$line" | grep -o 'extracted [0-9]*' | awk '{print $2}')"
done
rm -f .addlist.txt
git push origin main 2>&1 | tail -1
git log --oneline | head -5
