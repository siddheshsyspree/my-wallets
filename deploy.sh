#!/bin/bash
# Usage: ./deploy.sh "What changed (shown in the app's update card)"
# Bumps the version in index.html, sw.js and version.json, then pushes to GitHub Pages.
set -e
cd "$(dirname "$0")"
NOTES="${1:?Give a short note of what changed}"
CUR=$(python3 -c "import json;print(json.load(open('version.json'))['web'])")
NEW=$((CUR+1))
python3 - "$NEW" "$NOTES" <<'PY'
import json, re, sys
new, notes = int(sys.argv[1]), sys.argv[2]
v = json.load(open('version.json')); v['web'] = new; v['notes'] = notes
open('version.json', 'w').write(json.dumps(v, indent=2, ensure_ascii=False) + "\n")
s = open('index.html').read()
s, n = re.subn(r'var APP_VERSION = \d+;', 'var APP_VERSION = %d;' % new, s); assert n == 1
open('index.html', 'w').write(s)
w = open('sw.js').read()
w, n = re.subn(r'const CACHE = "wallets-v\d+";', 'const CACHE = "wallets-v%d";' % new, w); assert n == 1
open('sw.js', 'w').write(w)
PY
git add -A
git commit -q -m "v$NEW: $NOTES

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
git push -q origin main
for i in $(seq 1 40); do s=$(gh api repos/siddheshsyspree/my-wallets/pages/builds/latest --jq .status); [ "$s" = built ] && break; sleep 6; done
echo "pages: $s"
curl -s "https://siddheshsyspree.github.io/my-wallets/version.json?t=$RANDOM"
