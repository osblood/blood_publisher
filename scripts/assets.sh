#!/usr/bin/env bash
# Puts the picture behind the site pages into the program: Blood 0.0.25 cannot read a file while it compiles.
set -euo pipefail
cd "$(dirname "$0")/.."
new=$(printf '/// Made by scripts/assets.sh from server/assets/background.jpg.\nnamespace publisher.sites\n\npub const BACKGROUND: str = "%s"\n' "$(base64 -w0 server/assets/background.jpg)")
[ "$new" = "$(cat server/background.blood 2>/dev/null)" ] || printf '%s\n' "$new" > server/background.blood
# What our methods are, for hero_router: the documents of the screens, and that of `http`, written by hand
# because nothing makes one for Blood. The router refuses them when they are not of the methods we have.
new=$(python3 - <<'P'
import base64, glob, json
all = {f.split(".")[-2]: json.load(open(f)) for f in glob.glob("services/blood_publisher/happs/publisher/views/contracts/*.json")}
all["http"] = json.load(open("server/assets/http.json"))
print("/// Made by scripts/assets.sh from the contracts of the screens and server/assets/http.json.\nnamespace publisher\n")
print('pub const API: str = "%s"' % base64.b64encode(json.dumps(all, sort_keys=True, separators=(",", ":")).encode()).decode())
P
)
[ "$new" = "$(cat server/api.blood 2>/dev/null)" ] || printf '%s\n' "$new" > server/api.blood
