#!/usr/bin/env bash
set -euo pipefail

script_dir="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
picker_data="$script_dir/sesh-ordered-list.py"
palette="$script_dir/tmux-palette.py"
client="${1:-$(tmux display-message -p '#{client_name}')}"
# fzf reload/preview commands need shell-quoted paths, including spaces.
printf -v picker_command '%q' "$picker_data"
printf -v palette_command '%q' "$palette"

prompt_sessions='  '
prompt_windows='  '
prompt_zoxide='  '
prompt_projects='  '
prompt_commands='  '
prompt_bindings='󰌌  '

active_style=$'\033[1;38;2;246;193;119m'
inactive_style=$'\033[38;2;110;106;134m'
reset_style=$'\033[0m'

has_windows=false
has_projects=false
"$picker_data" has-windows >/dev/null 2>&1 && has_windows=true
"$picker_data" has-projects >/dev/null 2>&1 && has_projects=true

filter_header() {
  local active="$1"
  local filter key label style
  local header=''

  for filter in sessions windows zoxide projects commands bindings; do
    case "$filter" in
      windows) $has_windows || continue ;;
      projects) $has_projects || continue ;;
    esac

    case "$filter" in
      sessions) key='^s'; label='sessions' ;;
      windows) key='^w'; label='windows' ;;
      zoxide) key='^f'; label='zoxide' ;;
      projects) key='^p'; label='projects' ;;
      commands) key='^k'; label='commands' ;;
      bindings) key='^b'; label='bindings' ;;
    esac

    # Keep every category visible beside the preview on narrower terminals.
    case "$filter" in
      zoxide|commands) header+=$'\n' ;;
    esac
    style="$inactive_style"
    [ "$filter" = "$active" ] && style="$active_style"
    header+="  ${style}${key} ${label}${reset_style} "
  done

  printf '%s' "$header"
}

header_sessions="$(filter_header sessions)"
header_windows="$(filter_header windows)"
header_zoxide="$(filter_header zoxide)"
header_projects="$(filter_header projects)"
header_commands="$(filter_header commands)"
header_bindings="$(filter_header bindings)"

binds=(
  --bind 'tab:down,btab:up'
  --bind "ctrl-s:change-prompt($prompt_sessions)+change-header($header_sessions)+reload($picker_command sessions)"
  --bind "ctrl-f:change-prompt($prompt_zoxide)+change-header($header_zoxide)+reload($picker_command zoxide)"
  --bind "ctrl-k:change-prompt($prompt_commands)+change-header($header_commands)+clear-query+reload($palette_command commands)"
  --bind "ctrl-b:change-prompt($prompt_bindings)+change-header($header_bindings)+clear-query+reload($palette_command bindings)"
)

if $has_windows; then
  binds+=(--bind "ctrl-w:change-prompt($prompt_windows)+change-header($header_windows)+reload($picker_command windows)")
fi

if $has_projects; then
  binds+=(--bind "ctrl-p:change-prompt($prompt_projects)+change-header($header_projects)+reload($picker_command projects)")
fi

old_stty="$(stty -g < /dev/tty 2>/dev/null || true)"
if [ -n "$old_stty" ]; then
  trap 'stty "$old_stty" < /dev/tty 2>/dev/null || true' EXIT
  stty -ixon < /dev/tty 2>/dev/null || true
fi

set +e
selection="$("$picker_data" sessions | fzf-tmux -p 80%,70% --tiebreak=index --ansi \
  --with-shell '/bin/bash -c' \
  --delimiter $'\t' \
  --with-nth 1 \
  --border-label ' tmux · sesh ' \
  --prompt "$prompt_sessions" \
  --header "$header_sessions" \
  --color 'fg:#e0def4,bg:#232136,hl:#ea9a97,fg+:#e0def4,bg+:#2a273f,hl+:#eb6f92' \
  --color 'info:#9ccfd8,prompt:#c4a7e7,pointer:#f6c177,marker:#f6c177,spinner:#9ccfd8' \
  --color 'header:#6e6a86,border:#393552,label:#c4a7e7,query:#e0def4' \
  "${binds[@]}" \
  --preview-window 'right:55%:wrap' \
  --preview "$palette_command preview {3} {4}"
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
  command|binding)
    exec "$palette" open "$kind" "$target" "$client"
    ;;
  window)
    tmux select-window -t "$target"
    ;;
  *)
    exec sesh connect "$target"
    ;;
esac
