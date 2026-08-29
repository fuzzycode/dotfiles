#!/usr/bin/env bash
set -euo pipefail

window="${1:?window id required}"

if tmux list-panes -t "$window" -F '#{@pane_title_explicit}' | grep -qv '^$'; then
  tmux set-option -w -t "$window" pane-border-status top
else
  tmux set-option -w -t "$window" pane-border-status off
fi
