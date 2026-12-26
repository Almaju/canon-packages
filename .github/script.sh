#!/usr/bin/env bash
# Write src/<name>-script.can from <name>/script.js, for every package
# that ships a page script: the script on one line (indentation and
# comment lines dropped, so every statement ends with `;`), as the
# text its `Nothing -> <Name>Script` gives. Run it after
# changing a script.js; CI fails when the result differs from what is
# committed.
set -euo pipefail
cd "$(dirname "$0")/.."

for js in */script.js; do
    python3 - "${js%/script.js}" <<'PY'
import sys
name = sys.argv[1]
lines = [line.strip() for line in open(f'{name}/script.js', encoding='utf-8')]
js = ''.join(line for line in lines if not line.startswith('//'))
kind = name.capitalize() + 'Script'
text = js.replace('\\', '\\\\').replace('"', '\\"').replace('{', '{{').replace('}', '}}')
open(f'{name}/src/{name}-script.can', 'w', encoding='utf-8').write(
    '\n\n'.join(sorted([f'{kind} = Text', f'Nothing -> {kind}\n  {kind} = "{text}"'])) + '\n')
PY
done
