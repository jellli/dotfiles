#!/usr/bin/env bash
# Session rows for tmux-fzf-session.sh: id, name, windows, epoch(last used,
# hidden sort key), age-ago, uptime. Most recently used first.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/helper.sh"

H=$'\e[1;38;2;125;174;163m' # teal bold (header)
D=$'\e[2m'                  # dim (times)
R=$'\e[0m'
# name column stays unstyled: fzf passes {} (the raw row) to rename/kill

now=$(date +%s)
rows=$(tmux list-sessions -F '#{session_id}|#{session_name}|#{session_windows}|#{session_activity}|#{session_last_attached}|#{session_created}' |
  while IFS='|' read -r s_id s_name s_windows s_activity s_last_attached s_created; do
    ref="${s_last_attached:-0}"
    (( ref == 0 )) && ref="$s_created"
    (( ref < 0 )) && ref=0
    age_secs=$((now - ref)); (( age_secs < 0 )) && age_secs=0
    uptime_secs=$((now - s_created)); (( uptime_secs < 0 )) && uptime_secs=0

    printf '%s\t%-28s\t%s%-7s%s\t%s\t%s%-16s%s\t%s%-14s%s\n' \
      "$s_id" "$s_name" "$D" "$s_windows" "$R" "$ref" \
      "$D" "$(format_time "$age_secs") ago" "$R" "$D" "$(format_time "$uptime_secs")" "$R"
  done)

# fzf's --header-lines=1 takes the first input line; hidden 4th field stays empty
printf '\t%s%-28s%s\t%s%-7s%s\t\t%s%s%s\t%s%s%s\n' \
  "$H" "Session" "$R" "$H" "Windows" "$R" "$H" "Last active" "$R" "$H" "Uptime" "$R"
[[ -n "$rows" ]] && printf '%s\n' "$rows" | sort -t$'\t' -k4,4nr