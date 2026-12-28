#!/usr/bin/env bash
# `oschema` for this repo: the domain `http` belongs to the library, the others to the server.
#   scripts/oschema.sh gen|check SCHEMAS NAME DIR PKG      (as the Makefile calls it)
set -euo pipefail
tool=${OSCHEMA_REPO:-$HOME/hero/code/blood_oschema}/target/bin/oschema
"$tool" "$1" "$2" "$3" "$4" "$5" books publish
"$tool" "$1" "$2" "$3" lib/webrpc webrpc http
