#!/usr/bin/env bash
# `oschema` for this repo. The domain `http` belongs to the library webrpc, which brings its own code:
# its schema is here only for hero_router, and must be the same. So `gen` and `check` leave it out; `meta` has all.
#   scripts/oschema.sh gen|check SCHEMAS NAME DIR PKG      (as the Makefile calls it)
#   scripts/oschema.sh meta HOME NAME DIR PKG COMMIT
set -euo pipefail
tool=${OSCHEMA_REPO:-$HOME/hero/code/blood_oschema}/target/bin/oschema
[ "$1" != meta ] || exec "$tool" "$@"
"$tool" "$1" "$2" "$3" "$4" "$5" books publish sites links readers sources brands vfs problems
[ "$1" != gen ] || scripts/assets.sh
diff -r lib/webrpc/oschemas/http "$2/http" >&2 || { echo "$2/http is not the one of webrpc: copy it" >&2; exit 1; }
