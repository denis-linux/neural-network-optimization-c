#!/usr/bin/env bash
set -euo pipefail
bash "$(dirname "$0")/install.sh"
mkdir -p "$HOME/bin"
cat > "$HOME/bin/start-vkr" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
export PATH="$HOME/bin:$HOME/.local/bin:$PATH"
export VKR_PUBLISH=1
ROOT="$HOME/vkr-searcher"
command -v flock >/dev/null
if pgrep -u "$(id -u)" -f "^python3 -u $ROOT/research.py" >/dev/null; then
    echo "VKR Searcher already running"
    exit 0
fi
nohup flock -n "$ROOT/run.lock" python3 -u "$ROOT/research.py" >> "$ROOT/searcher.log" 2>&1 < /dev/null &
echo "VKR Searcher launched; log: $ROOT/searcher.log"
EOF
chmod +x "$HOME/bin/start-vkr"
ln -sfn "$HOME/bin/start-vkr" "$HOME/start-vkr"
echo 'Run: ~/start-vkr'
