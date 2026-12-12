#!/usr/bin/env bash
set -euo pipefail
export PATH="$HOME/bin:$HOME/.local/bin:/opt/homebrew/bin:$PATH"
cd "$(dirname "$0")"
command -v python3
command -v gigacode
export RESEARCH_HOME="${RESEARCH_HOME:-$HOME/neural-searcher-m5}"
# Corporate machine: no external publication by default.
export VKR_PUBLISH=0
mkdir -p "$RESEARCH_HOME"
chmod 700 "$RESEARCH_HOME"
python3 -m py_compile research.py
exec python3 -u research.py "$@"
