#!/usr/bin/env bash
set -euo pipefail
mkdir -p "$HOME/bin"
cat > "$HOME/bin/vkr-status" <<'EOF'
#!/usr/bin/env bash
ROOT="$HOME/vkr-searcher"
pgrep -u "$(id -u)" -af "^python3 -u $ROOT/research.py" || echo "Searcher process not found"
if [ ! -f "$ROOT/searcher.log" ]; then
    echo "Log not created. Run ~/start-vkr first."
    exit 1
fi
exec tail -n 40 -F "$ROOT/searcher.log"
EOF
cat > "$HOME/bin/vkr-github" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
ROOT="$HOME/vkr-searcher"
CHECK="$ROOT/github-check"
REMOTE="https://github.com/denis-linux/neural-network-optimization-c.git"
export GIT_TERMINAL_PROMPT=0
mkdir -p "$ROOT"
if [ ! -d "$CHECK/.git" ]; then
    git clone --no-checkout --single-branch --branch main "$REMOTE" "$CHECK"
fi
git -C "$CHECK" fetch origin main
if ! git -C "$CHECK" cat-file -e origin/main:vkr-results/latest.md 2>/dev/null; then
    echo "No published VKR report on GitHub yet."
    exit 1
fi
echo "Latest remote report updates:"
git -C "$CHECK" log -5 --format='%h %ci %s' origin/main -- vkr-results/latest.md
echo
echo "Remote report:"
git -C "$CHECK" show origin/main:vkr-results/latest.md | head -n 15 || true
if [ -f "$ROOT/reports/latest.md" ]; then
    if git -C "$CHECK" show origin/main:vkr-results/latest.md | cmp -s - "$ROOT/reports/latest.md"; then
        echo "Remote and local reports match."
    else
        echo "Remote differs from local report; publication may be pending."
    fi
fi
echo "https://github.com/denis-linux/neural-network-optimization-c/blob/main/vkr-results/latest.md"
EOF
chmod +x "$HOME/bin/vkr-status" "$HOME/bin/vkr-github"
ln -sfn "$HOME/bin/vkr-status" "$HOME/vkr-status"
ln -sfn "$HOME/bin/vkr-github" "$HOME/vkr-github"
echo 'Installed: ~/vkr-status and ~/vkr-github'
