#!/usr/bin/env bash
# Luciole script: Copy local relative path(s)
set -euo pipefail

[[ $# -gt 0 ]] || exit 0

for filepath in "$@"; do
  rel="${filepath#"$HOME/kDrive"}"
  printf '%s\n' "$rel"
done \
  | head -c -1 \
  | wl-copy

notify-send "kDrive" "Local path copied to clipboard"
