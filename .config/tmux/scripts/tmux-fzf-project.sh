#!/usr/bin/env bash
# fzf project picker in a tmux popup — like C-p in zsh (fzf.zsh), but callable
# from any program. enter: cd in the triggering pane's shell if idle, otherwise
# a new window in that directory; ctrl-t: tmuxinator; ctrl-x: remove from zoxide.
set -euo pipefail

pane="$1" # pane id passed from the tmux binding, e.g. %5

source "$HOME/.config/zsh/fzf-project-list.sh" # shared styled renderer

result=$(_fzf_pl_list | fzf \
    --popup center,80%,70% \
    --border=sharp \
    --ansi \
    --delimiter $'\t' \
    --with-nth 1,2 \
    --header-lines=1 \
    --layout=reverse \
    --info=hidden \
    --prompt '❯ ' \
    --border-label ' 󰉋 Projects ' \
    --preview 'p={2}
case $p in "~"|"~"/*) p="$HOME${p#\~}" ;; esac # {2} arrives as ~/...
set +e
b=$(git -C "$p" branch --show-current 2>/dev/null)
[ -n "$b" ] && printf "\033[1;38;2;125;174;163m󰘬 %s\033[0m  \033[2m%s changed\033[0m\n\n" "$b" "$(git -C "$p" status --porcelain 2>/dev/null | wc -l | tr -d " ")"
tree -L 2 --dirsfirst -C "$p" | head -n 120' \
    --preview-window 'right,45%,border-left' \
    --color 'bg+:-1,fg+:#ebdbb2,hl+:#d8a657,prompt:#d8a657,pointer:#89b482,gutter:-1' \
    --expect=ctrl-t,enter,ctrl-x \
    --footer '⏎: cd   C-t: tmuxinator   C-x: remove') || true

[[ -n "$result" ]] || exit 0
key=${result%%$'\n'*}
selected=${result#*$'\n'}
[[ -n "$selected" ]] || exit 0
_fzf_pl_parse "$selected"
name=$_fzf_pl_name
dir=$_fzf_pl_dir

case "$key" in
  ctrl-x)
    zoxide remove -- "$dir" && exec "$0" "$pane" # reopen with refreshed list
    ;;
  ctrl-t)
    tmuxinator start frontend workspace="$dir" name="$name"
    ;;
  *)
    if [[ $(tmux display -p -t "$pane" '#{pane_current_command}') =~ ^(zsh|bash|fish)$ ]]; then
      # shell waits at a prompt: type the cd into it
      tmux send-keys -t "$pane" -l "cd $(printf %q "$dir")"
      tmux send-keys -t "$pane" Enter
    else
      tmux new-window -c "$dir"
    fi
    ;;
esac