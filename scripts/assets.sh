#!/usr/bin/env bash
# Puts the files of server/assets into the program: Blood cannot read a file while it compiles.
set -euo pipefail
cd "$(dirname "$0")/.."
put() { [ "$2" = "$(cat "$1" 2>/dev/null)" ] || printf '%s\n' "$2" > "$1"; }
put server/background.blood "$(printf '/// Made by scripts/assets.sh from server/assets/background.jpg.\nnamespace publisher.sites\n\npub const BACKGROUND: str = "%s"\n' "$(base64 < server/assets/background.jpg | tr -d '\n')")"
put server/brand_first.blood "$(python3 - <<'P'
def text(name):
    t = open("server/assets/brand/" + name).read()
    return t.replace("\\", "\\\\").replace('"', '\\"').replace("$", "$$").replace("\n", "\\n")
print("/// Made by scripts/assets.sh from server/assets/brand: what a new brand begins with.\nnamespace publisher.brands\n")
for const, name in (("FIRST_TOML", "brand.toml"), ("FIRST_HTML", "site.html"), ("FIRST_CSS", "site.css"), ("FIRST_BOOK", "book.css")): print('pub const %s: str = "%s"' % (const, text(name)))
P
)"
