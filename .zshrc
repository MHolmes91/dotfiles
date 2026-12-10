# Bootstrap Zimfw instead of Prezto and keep custom shell helpers in one place.

# Paths and tooling
if [[ -z "${DOTFILES_ROOT:-}" ]]; then
  DOTFILES_ROOT="${${(%):-%N}:A:h}"
fi
if [[ -z "$DOTFILES_ROOT" || ! -d "$DOTFILES_ROOT" ]]; then
  DOTFILES_ROOT="$HOME/Repositories/dotfiles"
fi
typeset -U path PATH
path=("$HOME/.local/bin" "$HOME/bin" $path)
# Preserve existing asdf installations, including older shell-based releases.
if (( $+commands[asdf] || $+functions[asdf] )) || [[ -d "${ASDF_DATA_DIR:-$HOME/.asdf}/shims" ]]; then
  export ASDF_DATA_DIR="${ASDF_DATA_DIR:-$HOME/.asdf}"
  path=("$ASDF_DATA_DIR/shims" $path)
elif (( $+commands[mise] )); then
  eval "$(mise activate zsh)"
fi
export LC_ALL='en_US.UTF-8'
export LANG='en_US.UTF-8'
export EDITOR='nvim'
export VISUAL='nvim'
export REACT_EDITOR='nvim'

# Zimfw setup
fpath+=("$DOTFILES_ROOT/zsh/completions")
setopt PROMPT_SUBST
export ZIM_HOME="${ZDOTDIR:-$HOME}/.zim"
export ZIM_CONFIG_FILE="${ZDOTDIR:-$HOME}/.zimrc"
mkdir -p "$ZIM_HOME"
if [[ ! -e "$ZIM_HOME/zimfw.zsh" ]]; then
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL https://raw.githubusercontent.com/zimfw/zimfw/master/zimfw.zsh >| "$ZIM_HOME/zimfw.zsh"
  else
    printf 'zimfw.zsh is missing and curl is unavailable; install zimfw manually.\n' >&2
  fi
fi
if [[ ! -x "$ZIM_HOME/zimfw.zsh" ]]; then
  chmod +x "$ZIM_HOME/zimfw.zsh"
fi
if [[ -r "$ZIM_HOME/zimfw.zsh" ]]; then
  if [[ ! "$ZIM_HOME/init.zsh" -nt "$ZIM_CONFIG_FILE" ]]; then
    source "$ZIM_HOME/zimfw.zsh" init -q
  fi
  # Zimfw's completion module aborts before compinit when this marker exists but
  # cannot be read, and its non-atomic write leaves it empty if the shell is
  # killed mid-startup. Dropping an empty marker makes the module rebuild instead.
  _zim_dat="${ZDOTDIR:-$HOME}/.zcompdump.dat"
  if [[ -e "$_zim_dat" && ! -s "$_zim_dat" ]]; then
    command rm -f "$_zim_dat"
  fi
  unset _zim_dat
  if [[ -r "$ZIM_HOME/init.zsh" ]]; then
    source "$ZIM_HOME/init.zsh"
  fi
else
  printf 'Zimfw bootstrap skipped because %s is missing.\n' "$ZIM_HOME/zimfw.zsh" >&2
fi

if [[ -f "$DOTFILES_ROOT/zsh/themes/prompt_holmes.zsh" ]]; then
  source "$DOTFILES_ROOT/zsh/themes/prompt_holmes.zsh"
fi

# Shell behavior
bindkey -v
if (( ${+widgets[history-substring-search-up]} && ${+widgets[history-substring-search-down]} )); then
  bindkey -M vicmd 'k' history-substring-search-up
  bindkey -M vicmd 'j' history-substring-search-down
  bindkey -M viins '^P' history-substring-search-up
  bindkey -M viins '^N' history-substring-search-down
fi

# bun completions; _bun calls compdef unguarded, so skip it when compinit never ran
[[ -s "$HOME/.bun/_bun" ]] && (( $+functions[compdef] )) && source "$HOME/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# Quick helpers
opssh() {
  command bash "$DOTFILES_ROOT/scripts/op_ssh.sh" "$@"
}

fzrg() {
  local location=${1:-.}
  rg "" "$location" | fzf
}

fzfind() {
  local location=${1:-.}
  rg --files "$location" | fzf
}

termtitle() {
  local title=${1:-Terminal}
  printf '\033]0;%s\007' "$title"
}

alias myip='curl https://api.ipify.org'
alias nvimf='nvim $(fzf)'
alias openf='open $(fzf)'
alias cddf='cd ${DOTFILES_ROOT}'
