#!/usr/bin/env bash
set -euo pipefail

dir="${1:-$PWD}"
config_home="${XDG_CONFIG_HOME:-$HOME/.config}"
config_file="$config_home/gitmux/config.yml"

command -v gitmux >/dev/null 2>&1 || exit 0

if [ -f "$config_file" ]; then
  exec gitmux -cfg "$config_file" "$dir"
fi

exec gitmux "$dir"
