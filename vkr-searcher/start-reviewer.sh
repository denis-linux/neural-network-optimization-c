#!/usr/bin/env bash
set -euo pipefail
export PATH="$HOME/bin:$HOME/.local/bin:$PATH"
export VKR_PUBLISH=1
ROOT="$HOME/vkr-searcher"
if pgrep -u "$(id -u)" -f "^python3 -u $ROOT/reviewer.py" >/dev/null; then
    echo "Reviewer already running"
    exit 0
fi
nohup python3 -u "$ROOT/reviewer.py" >> "$ROOT/reviewer.log" 2>&1 < /dev/null &
echo "Reviewer launched: $!"
