# Shared renderer for the project pickers (zsh fzf.zsh C-p, tmux prefix+p).
# Outputs gruvbox-styled "Icon Name<TAB>Path" rows; row 1 is the column
# header (--header-lines=1 removes it from fzf's list).
# API: _fzf_pl_list prints rows; _fzf_pl_parse ROW sets _fzf_pl_name/_fzf_pl_dir.

_FZF_PL_H=$'\e[1;38;2;125;174;163m' # teal bold (header)
_FZF_PL_N=$'\e[38;2;216;166;87m'    # #d8a657 (name)
_FZF_PL_D=$'\e[2m'                  # dim (path)
_FZF_PL_R=$'\e[0m'

_fzf_pl_strip_ansi() { sed $'s/\x1b\\[[0-9;]*m//g'; }

# only level-1 subdirectories of ~/work are treated as projects
_FZF_PL_ROOT="$HOME/work"

_fzf_pl_list() {
  # header: 2 leading spaces align with the 1-cell icon column of data rows
  printf '%s  %-28s%s\t%s%s%s\n' "$_FZF_PL_H" "Project" "$_FZF_PL_R" "$_FZF_PL_D" "Path" "$_FZF_PL_R"
  zoxide query -l | while IFS= read -r d; do
    r=${d#"$_FZF_PL_ROOT/"}
    case $r in "$d"|*/*) continue ;; esac # only ~/work level-1
    if [ ! -d "$d" ]; then
      zoxide remove "$d" >/dev/null 2>&1 || true # auto-prune stale entries
      continue
    fi
    n=$r
    w=$((28 - ${#n})); [ "$w" -ge 0 ] || w=0
    sp=$(printf '%*s' "$w" '')
    if   [ -f "$d/package.json" ];   then ic=$'\e[38;2;232;138;78m';  icon='󰎙' # node
    elif [ -f "$d/pyproject.toml" ]; then ic=$'\e[38;2;125;174;163m'; icon='󰌠' # python
    elif [ -f "$d/Cargo.toml" ];     then ic=$'\e[38;2;234;105;98m';  icon='󱎘' # rust
    elif [ -f "$d/go.mod" ];         then ic=$'\e[38;2;169;182;101m'; icon='󰟓' # go
    elif [ -f "$d/.git/HEAD" ];      then ic=$'\e[38;2;189;174;147m'; icon='󰊢' # git repo
    else                                  ic=$'\e[38;2;189;174;147m'; icon='󰉋' # folder
    fi
    d=${d/#"$HOME"/\~} # display ~/... instead of /Users/hoon/...
    printf '%s%s %s%s%s%s\t%s%s%s%s\n' "$ic" "$icon" "$_FZF_PL_R" "$_FZF_PL_N" "$n" "$sp" "$_FZF_PL_R" "$_FZF_PL_D" "$d" "$_FZF_PL_R"
  done
}

_fzf_pl_parse() { # fzf output row -> _fzf_pl_name (stripped) / _fzf_pl_dir (absolute)
  local s=$1
  _fzf_pl_name=$(printf '%s' "${s%%$'\t'*}" | _fzf_pl_strip_ansi | sed 's/[[:space:]]*$//')
  _fzf_pl_dir=$(printf '%s' "${s#*$'\t'}" | _fzf_pl_strip_ansi)
  _fzf_pl_name=${_fzf_pl_name#* } # drop the icon prefix
  case $_fzf_pl_dir in "~"|"~"/*) _fzf_pl_dir=$HOME${_fzf_pl_dir#\~} ;; esac # ~ back to $HOME
}