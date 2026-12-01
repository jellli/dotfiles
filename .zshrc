# Deduplicate PATH entries automatically across login/interactive shells
typeset -U path PATH

# Cache static shell init scripts (auto-invalidated when the binary updates)
_zsh_cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
_cached_init() {
  local name="$1" cmd="$2"
  local bin="${commands[$name]}"
  [[ -n "$bin" ]] || return 1
  local cache="$_zsh_cache_dir/init-${name}.zsh"
  if [[ ! -f "$cache" || "$bin" -nt "$cache" ]]; then
    mkdir -p "$_zsh_cache_dir"
    eval "$cmd" >|"$cache"
  fi
  source "$cache"
}

# Environment & Locale
export LANG="en_US.UTF-8"
export LC_ALL="en_US.UTF-8"
export EDITOR="nvim"
export KEYTIMEOUT=1
# export PI_OFFLINE=1  # disabled 2026-08-12 (revert to re-enable offline)

# rtk: 固定 history.db 位置，让 pi-rtk-optimizer 不再给每条改写过的 bash 拼 export 前缀。
# macOS 默认在 ~/Library/Application Support/rtk，Linux 默认在 ~/.local/share/rtk；
# 统一到这里，rtk 会自己建父目录（config.toml/filters.toml/tee 不受影响）。
export RTK_DB_PATH="$HOME/.local/share/rtk/history.db"

# PATH (Go, pnpm, ~/.local/bin)
export PNPM_HOME="$HOME/Library/pnpm"
path=(
  "$HOME/.local/bin"
  "$PNPM_HOME"
  $path
  "${GOPATH:-$HOME/go}/bin"
)

# Aliases
alias ls='ls --color'
alias vim='nvim'
alias c='clear'
alias lg='lazygit'
alias t='tmux'
alias nvm='fnm'
alias Proxy='all_proxy=http://127.0.0.1:7890'

# Antidote: source pre-generated static bundle; regenerate only when .zsh_plugins.txt changes
DATA_HOME="${XDG_DATA_HOME:-$HOME}"
ANTIDOTE_DIR="${DATA_HOME}/.antidote"
_zsh_plugins_txt="${ZDOTDIR:-$HOME}/.zsh_plugins.txt"
_zsh_plugins_zsh="${ZDOTDIR:-$HOME}/.zsh_plugins.zsh"
if [[ ! -f "$_zsh_plugins_zsh" || "$_zsh_plugins_txt" -nt "$_zsh_plugins_zsh" ]]; then
  if [[ ! -d "$ANTIDOTE_DIR" ]]; then
    echo "Initializing Antidote..."
    all_proxy="${all_proxy:-http://127.0.0.1:7890}" git clone --depth=1 https://github.com/mattmc3/antidote.git "$ANTIDOTE_DIR"
  fi
  (
    export all_proxy="${all_proxy:-http://127.0.0.1:7890}"
    source "$ANTIDOTE_DIR/antidote.zsh"
    antidote bundle <"$_zsh_plugins_txt" >|"$_zsh_plugins_zsh"
  )
fi
[[ -f "$_zsh_plugins_zsh" ]] && source "$_zsh_plugins_zsh"
unset _zsh_plugins_txt _zsh_plugins_zsh

# Lazy-load antidote CLI only when invoked interactively (e.g. `antidote update`)
antidote() {
  unfunction antidote
  source "$ANTIDOTE_DIR/antidote.zsh"
  antidote "$@"
}

# Completion: run full compinit at most once per 24h, otherwise use cached dump
autoload -Uz compinit
if [[ -n ${ZDOTDIR:-$HOME}/.zcompdump(#qNmh-24) ]]; then
  compinit -C
else
  compinit
fi

# History
HISTFILE="${ZDOTDIR:-$HOME}/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt append_history share_history hist_ignore_dups hist_ignore_space hist_reduce_blanks

# Keybindings
bindkey -v
bindkey '^f' autosuggest-accept
bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down

# Tool integrations
if [[ "$TERM" != "dumb" ]]; then
  _cached_init starship 'starship init zsh --print-full-init'
fi
if (( $+commands[fnm] )); then
  eval "$(fnm env --use-on-cd --shell zsh)"
fi
if _cached_init zoxide 'zoxide init zsh'; then
  alias cd='z'
fi
_cached_init fzf 'fzf --zsh'

[[ -f "$HOME/.config/zsh/fzf.zsh" ]] && source "$HOME/.config/zsh/fzf.zsh"
[[ -f "$HOME/.jili_env" ]] && source "$HOME/.jili_env"

hermes-update() {
  hermes update && git -C ~/.hermes/hermes-agent apply --3way ~/.hermes/patches/bubble-split.patch && hermes gateway restart
}
