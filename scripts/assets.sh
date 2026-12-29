#!/usr/bin/env bash
# Puts the picture behind the site pages into the program: Blood 0.0.25 cannot read a file while it compiles.
set -euo pipefail
cd "$(dirname "$0")/.."
new=$(printf '/// Made by scripts/assets.sh from server/assets/background.jpg.\nnamespace publisher.sites\n\npub const BACKGROUND: str = "%s"\n' "$(base64 < server/assets/background.jpg | tr -d '\n')")
[ "$new" = "$(cat server/background.blood 2>/dev/null)" ] || printf '%s\n' "$new" > server/background.blood
