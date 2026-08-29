#!/usr/bin/env bash
set -euo pipefail

script_dir="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
picker_data="$script_dir/sesh-ordered-list.py"

prompt_sessions='  '
prompt_windows='  '
prompt_zoxide='  '
prompt_projects='  '

header='  ^s sessions'
binds=(
  --bind 'tab:down,btab:up'
  --bind "ctrl-s:change-prompt($prompt_sessions)+reload($picker_data sessions)"
)

if "$picker_data" has-windows >/dev/null 2>&1; then
  header+="   ^w windows"
  binds+=(--bind "ctrl-w:change-prompt($prompt_windows)+reload($picker_data windows)")
fi

header+="   ^f zoxide"
binds+=(--bind "ctrl-f:change-prompt($prompt_zoxide)+reload($picker_data zoxide)")

if "$picker_data" has-projects >/dev/null 2>&1; then
  header+="   ^p projects"
  binds+=(--bind "ctrl-p:change-prompt($prompt_projects)+reload($picker_data projects)")
fi

old_stty="$(stty -g < /dev/tty 2>/dev/null || true)"
if [ -n "$old_stty" ]; then
  trap 'stty "$old_stty" < /dev/tty 2>/dev/null || true' EXIT
  stty -ixon < /dev/tty 2>/dev/null || true
fi

set +e
selection="$("$picker_data" sessions | fzf-tmux -p 80%,70% --no-sort --ansi \
  --delimiter $'\t' \
  --with-nth 1 \
  --border-label ' sesh ' \
  --prompt "$prompt_sessions" \
  --header "$header" \
  --color 'fg:#e0def4,bg:#232136,hl:#ea9a97,fg+:#e0def4,bg+:#2a273f,hl+:#eb6f92' \
  --color 'info:#9ccfd8,prompt:#c4a7e7,pointer:#f6c177,marker:#f6c177,spinner:#9ccfd8' \
  --color 'header:#6e6a86,border:#393552,label:#c4a7e7,query:#e0def4' \
  "${binds[@]}" \
  --preview-window 'right:55%' \
  --preview 'sesh preview {4}'
)"
status=$?
set -e

case "$status" in
  0) ;;
  130) exit 0 ;;
  *) exit "$status" ;;
esac

[ -n "$selection" ] || exit 0
target="$(printf '%s\n' "$selection" | cut -f2)"
kind="$(printf '%s\n' "$selection" | cut -f3)"

case "$kind" in
  window)
    tmux select-window -t "$target"
    ;;
  *)
    exec sesh connect "$target"
    ;;
esac
