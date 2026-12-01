_gen_fzf_default_opts() {

# local color00='#202020'
# local color01='#2a2827'
local color02='#504945'
local color03='#5a524c'
local color04='#bdae93'
local color05='#ddc7a1'
local color06='#ebdbb2'
local color07='#fbf1c7'
local color08='#ea6962'
local color09='#e78a4e'
local color0A='#d8a657'
local color0C='#89b482'
local color0D='#7daea3'
local color0E='#d3869b'
local color0F='#bd6f3e'

export FZF_DEFAULT_OPTS="--color=bg+:-1,bg:-1,spinner:$color0C,hl:$color0D"\
" --color=fg:$color04,header:$color0D,info:$color0A,pointer:$color0C"\
" --color=marker:$color0C,fg+:$color06,prompt:$color0A,hl+:$color0D"\
" --info=inline-right --highlight-line --layout=reverse"\
" --style=full:line"
}

_gen_fzf_default_opts

source "$HOME/.config/zsh/fzf-project-list.sh" # styled project list renderer
# Ctrl+O: fzf find dir & cd
_fzf_cd_widget() {
  local dir
  dir=$(zoxide query -l \
    | awk -v h="$HOME" 'index($0, h) == 1 { print "~" substr($0, length(h) + 1); next } { print }' \
    | fzf \
    --tmux center,80%,80% \
    --border=sharp \
    --border-label=' 󰉋 Dirs ' \
    --prompt='❯ ' \
    --info=hidden \
    --preview='p={}; case $p in "~"|"~"/*) p="$HOME${p#\~}" ;; esac; tree -L 1 --dirsfirst -C "$p" | head -n 60' \
    --footer="⏎: cd")
    case $dir in "~"|"~"/*) dir=$HOME${dir#\~} ;; esac # ~ back to $HOME before -d check
    if [[ -n "$dir" && -d "$dir" ]]; then
      cd "$dir" || return
      zle reset-prompt
    fi
}
# Ctrl+P: fzf find file & open in nvim
_fzf_nvim_widget() {
  local file
  file=$(fd \
  --type f --hidden --follow --exclude .git \
  | fzf \
  --ansi \
  --preview 'bat --color=always -p --line-range=:100 {}' \
  --layout=reverse \
  --height=60% \
  --tmux center,80%,80% \
  --header="Open file in nvim" \
  )
  if [[ -f "$file" ]]; then 
    nvim "$file" || return
    zle reset-prompt
  fi
}
_fzf_rg_widget() (
  local RELOAD='reload:rg --column --color=always --smart-case {q} || :'
  # Placeholders only expand inside fzf's become/execute, so open nvim there.
  fzf --disabled --ansi --multi \
      --bind "start:$RELOAD" --bind "change:$RELOAD" \
      --bind 'alt-a:select-all,alt-d:deselect-all,ctrl-/:toggle-preview' \
      --bind 'enter:become([[ $FZF_SELECT_COUNT -eq 0 ]] && nvim {1} +{2} || nvim +cw -q {+f})' \
      --delimiter : \
      --preview 'bat --style=full --color=always --highlight-line {2} {1}' \
      --preview-window '~4,+{2}+4/3,<80(up)' \
      --query "$*")
_fzf_npm_task_runner_widget() {
  if [[ -f ./package.json ]]; then
    jq  ".scripts" package.json | jq -r 'to_entries[] | "\(.key)\t\(.value)"' | fzf \
      --delimiter $'\t' \
      --preview "echo {2}" \
      --preview-window down:wrap \
      --with-nth 1 --nth 1 \
      --bind 'enter:become(nr {1})' \
      --prompt 'nr ' \
      --height '40%'
  else
    echo "No package.json found"
    return
  fi
  
}
_fzf_project_widget() {
  local dir output key selected name
  while true; do
    # gruvbox columns: teal bold header, #d8a657 name, dim path
    output=$(_fzf_pl_list | fzf \
      --popup \
      --border=sharp \
      --ansi \
      --delimiter '\t' \
      --with-nth 1,2 \
      --header-lines=1 \
      --info=hidden \
      --prompt='❯ ' \
      --border-label=' 󰉋 Projects ' \
      --preview='p={2}
case $p in "~"|"~"/*) p="$HOME${p#\~}" ;; esac # {2} arrives as ~/...
b=$(git -C "$p" branch --show-current 2>/dev/null)
[ -n "$b" ] && printf "\033[1;38;2;125;174;163m󰘬 %s\033[0m  \033[2m%s changed\033[0m\n\n" "$b" "$(git -C "$p" status --porcelain 2>/dev/null | wc -l | tr -d " ")"
tree -L 2 --dirsfirst -C "$p" | head -n 120' \
      --preview-window='right,45%,border-left' \
      --expect=ctrl-t,enter,ctrl-x \
      --footer="⏎: cd   C-t: tmuxinator   C-x: remove" \
    )
    key=${output%%$'\n'*}
    selected=${output#*$'\n'}
    [[ -n $selected ]] || return
    _fzf_pl_parse "$selected"
    name=$_fzf_pl_name
    dir=$_fzf_pl_dir
    case "$key" in
      ctrl-x)
        zoxide remove -- "$dir" >/dev/null 2>&1 || true
        continue # reopen with refreshed list
        ;;
      ctrl-t)
        tmuxinator start frontend workspace="$dir" name="$name" || return
        return
        ;;
      *)
        cd "$dir" || return
        zle reset-prompt
        return
        ;;
    esac
  done
}

zle -N _fzf_project_widget
zle -N _fzf_cd_widget
zle -N _fzf_rg_widget
zle -N _fzf_npm_task_runner_widget
bindkey '^P' _fzf_project_widget
bindkey '^O' _fzf_cd_widget
bindkey '^S' _fzf_rg_widget
bindkey '^N' _fzf_npm_task_runner_widget

