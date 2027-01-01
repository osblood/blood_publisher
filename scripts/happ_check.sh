#!/usr/bin/env bash
# Checks the screens with the Blood Navigator: names, elements and grammar. It needs no service.
set -euo pipefail
cd "$(dirname "$0")/.."
for happ in services/*/happs2/*/; do "${PATH_BIN:-$HOME/hero/bin}/hnav" --check "$happ"; done
