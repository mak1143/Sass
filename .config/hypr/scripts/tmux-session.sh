#!/usr/bin/env bash
# Attach to the main tmux session, creating it if it does not exist.
# Used by SUPER+Return: ghostty --title=Tmux -e ~/.config/hypr/scripts/tmux-session.sh
set -euo pipefail

SESSION="${TMUX_SESSION:-shoyou}"

if tmux has-session -t "$SESSION" 2>/dev/null; then
  exec tmux attach-session -t "$SESSION"
fi
exec tmux new-session -s "$SESSION"
