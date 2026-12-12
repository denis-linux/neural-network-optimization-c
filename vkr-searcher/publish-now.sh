#!/usr/bin/env bash
set -euo pipefail
export PATH="$HOME/bin:$HOME/.local/bin:$PATH"
ROOT="$HOME/vkr-searcher"
if [ ! -s "$ROOT/reports/latest.md" ]; then
  echo "No local report at $ROOT/reports/latest.md"
  exit 1
fi
echo "Publishing VKR results to GitHub..."
python3 -u "$ROOT/research.py" --publish
echo
echo "Remote file: https://github.com/denis-linux/neural-network-optimization-c/blob/main/vkr-results/latest.md"
