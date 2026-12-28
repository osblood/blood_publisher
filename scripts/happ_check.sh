#!/usr/bin/env bash
# Checks the screens against the methods of the service, and keeps a copy of those in views/contracts/.
#   scripts/happ_check.sh            with the service that runs here (first: make run)
#   scripts/happ_check.sh install    puts the app in the Navigator of this machine. The service may be elsewhere
# hero_app reads the older app.toml: it is made in target/, from happ.otoml.
set -euo pipefail
cd "$(dirname "$0")/.."
router=${PATH_SOCKETS:-$HOME/hero/var/sockets}/local/hero_router/rpc.sock
for happ in services/*/happs/*/; do
    service=$(basename "$(dirname "$(dirname "$happ")")")
    mkdir -p "$happ/views/contracts"
    for d in $(sed -n "s/.*use $service\.\([a-z_]*\)$/\1/p" "$happ"views/*.hview | sort -u); do
        # Only when it runs here; else the copy in the repo is used.
        new=$(curl -sf -m 10 --unix-socket "$router" "http://local/local/$service/api/$d/openrpc.json" | python3 -c 'import json,sys; print(json.dumps(json.load(sys.stdin), indent=1, sort_keys=True))' 2>/dev/null) || continue
        printf '%s\n' "$new" > "$happ/views/contracts/$service.$d.json"
    done
    to=target/happs/$(basename "$happ")
    mkdir -p "$to/contracts"
    cp -r "$happ/." "$to/"
    cp "$happ"views/contracts/*.json "$to/contracts/"
    python3 - "$to" <<'P'
import sys, tomllib, json
d = tomllib.loads(open(sys.argv[1] + "/happ.otoml").read().removeprefix("O:\n"))
q = json.dumps
out = [f'id = {q(d["id"])}', f'name = {q(d["title"])}', f'description = {q(d["line"])}', "version = 1",
       f'entry = {q(d["entry"])}', f'icon = {q(d["icon"])}', f'group = {q(d["group"])}', f'stage = {q(d["stage"])}']
for part in ("needs", "limits"):
    out.append(f"[{part}]")
    out += [f"{k} = {q(v)}" for k, v in d[part].items() if k in ("services", "rpc", "flows", "streams", "store_mb", "mutating", "books", "privileged", "memory_mb", "fuel_per_event")]
open(sys.argv[1] + "/app.toml", "w").write("\n".join(out) + "\n")
P
    hero_app "${1:-check}" "$to"
done
