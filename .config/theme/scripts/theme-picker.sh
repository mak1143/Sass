#!/usr/bin/env bash
# Pick a theme from a list, then apply it.
set -euo pipefail
ROOT="$HOME/.config/theme"
cur=$(cat "$ROOT/current" 2>/dev/null || true)
args=()
for d in "$ROOT"/themes/*/; do
  n=$(basename "$d"); [[ $n == "$cur" ]] && args+=("$n" "current") || args+=("$n" "")
done
sel=$(printf '%s\n' "${args[@]}" | yad --list --title="Theme" --width=380 --height=520 \
  --column="Theme" --column="" --separator='|' --no-headers --print-column=1 \
  --button="Apply:0" --button="Cancel:1") || exit 0
sel=${sel%%|*}
[[ -n "$sel" ]] && exec "$ROOT/scripts/theme-set.sh" "$sel"
