#!/bin/sh
# Builds dist/web, the version iPhone users add to their Home Screen.
# BASE is the path it will be served from.
set -eu
cd "$(dirname "$0")/.."
OUT="$PWD/dist/web"
BASE="${BASE:-/solo-quest/app/}"
B="${BUILD_DIR:-/Users/Shared/SoloQuest-build-web}"
mkdir -p -m 700 "$B"
rsync -a --delete --exclude /build --exclude /.dart_tool --exclude /android --exclude /ios --exclude /docs --exclude /dist --exclude /public --exclude /firebase ./ "$B/"
cd "$B"
# No Google keys here: signing in from a browser is not set up.
flutter build web --release --no-web-resources-cdn --no-wasm-dry-run --base-href "$BASE"
W=build/web
rm -rf "$W/canvaskit/webparagraph" "$W"/canvaskit/skwasm* "$W"/canvaskit/wimp* "$W/flutter_service_worker.js" "$W/.last_build_id"
find "$W" -name '*.symbols' -delete
python3 - "$W" <<'P'
import hashlib, json, sys
from pathlib import Path
w = Path(sys.argv[1])
files = sorted(p for p in w.rglob('*') if p.is_file() and p.name != 'sw.js')
version = hashlib.sha256(b''.join(str(p.relative_to(w)).encode() + p.read_bytes() for p in files)).hexdigest()[:12]
# Companions (41 MB) are kept as they are first shown, not all at once.
shell = ['./'] + [p.relative_to(w).as_posix() for p in files if 'companions' not in p.parts and 'chromium' not in p.parts and p.name != 'index.html']
sw = (w / 'sw.js').read_text()
assert "'dev'" in sw and 'FILES = []' in sw
(w / 'sw.js').write_text(sw.replace("const VERSION = 'dev'", f"const VERSION = '{version}'").replace('FILES = []', 'FILES = ' + json.dumps(shell)))
P
if grep -rq "$(id -un)" "$W"; then echo "Your user name is inside the app. Do not publish it."; exit 1; fi
mkdir -p "$OUT"
rsync -a --delete "$W/" "$OUT/"
du -sh "$OUT"
