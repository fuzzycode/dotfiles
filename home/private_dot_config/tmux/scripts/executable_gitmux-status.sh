#!/usr/bin/env bash
set -euo pipefail

# Render gitmux inside the same rounded capsule style used by the
# session and window segments.

dir="${1:-$PWD}"
config_home="${XDG_CONFIG_HOME:-$HOME/.config}"
config_file="$config_home/gitmux/config.yml"

command -v gitmux >/dev/null 2>&1 || exit 0

tmux_option() {
  local option="$1"
  local default="$2"
  local value

  value="$(tmux show-option -gqv "$option" 2>/dev/null || true)"
  if [ -n "$value" ]; then
    printf '%s' "$value"
  else
    printf '%s' "$default"
  fi
}

gitmux_output() {
  if [ -f "$config_file" ]; then
    gitmux -cfg "$config_file" "$dir"
  else
    gitmux "$dir"
  fi
}

base_bg="$(tmux_option '@rp_base' '#232136')"
git_bg="$(tmux_option '@rp_git_bg' '#393552')"
git_fg="$(tmux_option '@rp_git_fg' '#e0def4')"
segment_left="$(tmux_option '@tmux_segment_left' '')"
segment_right="$(tmux_option '@tmux_segment_right' '')"
git_icon="$(tmux_option '@icon_git' '')"
git_text_style="#[fg=$git_fg,bg=$git_bg,nobold,noitalics,nounderscore]"

payload="$(gitmux_output 2>/dev/null || true)"
payload="${payload//$'\n'/}"
payload="${payload//'#[fg=default,bg=default]'/$git_text_style}"
payload="${payload//'#[fg=default]'/$git_text_style}"
payload="${payload//'#[bg=default]'/#[bg=$git_bg]}"
[ -n "${payload// /}" ] || exit 0

printf '#[fg=%s,bg=%s]%s#[fg=%s,bg=%s,bold] %s %s%s #[fg=%s,bg=%s]%s' \
  "$git_bg" "$base_bg" "$segment_left" \
  "$git_fg" "$git_bg" "$git_icon" \
  "$git_text_style" "$payload" \
  "$git_bg" "$base_bg" "$segment_right"
