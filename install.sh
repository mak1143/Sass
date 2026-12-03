#!/usr/bin/env bash
# Link this repo into $HOME. Dry-run by default; --apply performs the changes.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APPLY=0
[[ "${1:-}" == "--apply" ]] && APPLY=1

BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
linked=0
skipped=0

link() {
  local src="$1" dest="$2"
  if [[ -L "$dest" ]]; then
    skipped=$((skipped + 1)); return
  fi
  if [[ ! -e "$dest" ]]; then
    echo "create  $dest"
  else
    echo "backup  $dest -> $BACKUP/$(basename "$dest")"
  fi
  if (( APPLY )); then
    mkdir -p "$(dirname "$dest")"
    [[ -e "$dest" ]] && { mkdir -p "$BACKUP"; mv "$dest" "$BACKUP/"; }
    ln -s "$src" "$dest"
  fi
  linked=$((linked + 1))
}

# .config/* subdirectories
for src in "$REPO"/.config/*/; do
  name="$(basename "$src")"
  [[ "$name" == "Code" || "$name" == "nvm" || "$name" == "opencode" ]] && continue
  [[ -z "$(ls -A "$src")" ]] && continue
  link "${src%/}" "$HOME/.config/$name"
done

# dotted files at repo root
for src in "$REPO"/.[!.]*; do
  name="$(basename "$src")"
  [[ "$name" == ".git" || "$name" == ".gitignore" ]] && continue
  link "$src" "$HOME/$name"
done

if (( APPLY )); then
  echo "linked: $linked  already-managed: $skipped"
  echo "Reload: hyprctl reload && pkill -x waybar; setsid waybar >/dev/null 2>&1 &"
else
  echo "dry-run: $linked targets. Re-run with --apply to link."
fi
