#!/usr/bin/env bash
# prefix+s: fzf session picker in a tmux popup.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/helper.sh"

LIST_SESSION="$SCRIPT_DIR/list-session.sh"
RENAME_SESSION="$SCRIPT_DIR/rename-session.sh"
KILL_SESSION="$SCRIPT_DIR/kill-session.sh"
CREATE_SESSION="$SCRIPT_DIR/create-session.sh"
result=$($LIST_SESSION | fzf \
  --popup=border-native,90%,90% \
  --ansi \
  --no-sort \
  --delimiter $'\t' \
  --with-nth 2,3,5,6 \
  --header-lines=1 \
  --prompt '❯ ' \
  --border-label ' 󰘍 Sessions ' \
  --color 'bg+:-1,fg+:#ebdbb2,hl+:#d8a657,prompt:#d8a657,pointer:#89b482,gutter:-1' \
  --preview 'tmux capture-pane -ep -t {1}' \
  --preview-window 'bottom:70%' \
  --bind="ctrl-r:execute($RENAME_SESSION {})+clear-query+reload($LIST_SESSION)" \
  --bind="ctrl-x:execute($KILL_SESSION {})+reload($LIST_SESSION)" \
  --bind="ctrl-s:execute($CREATE_SESSION)+reload($LIST_SESSION)" \
  --footer '⏎: switch   C-r: rename   C-x: kill   C-s: new') || true

session_id=$(echo "$result" | awk '{print $1}')

if [[ -n "$session_id" ]]; then
  tmux switch-client -t "$session_id"
fi