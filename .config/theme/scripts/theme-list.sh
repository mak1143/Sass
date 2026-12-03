#!/usr/bin/env bash
# Print available themes, current one first.
set -euo pipefail
ROOT="$HOME/.config/theme"
cur=$(cat "$ROOT/current" 2>/dev/null || true)
for d in "$ROOT"/themes/*/; do n=$(basename "$d"); [[ $n == "$cur" ]] && echo "$n *" || echo "$n"; done
