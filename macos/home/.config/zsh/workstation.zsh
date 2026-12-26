# Source once in an interactive Zsh after Homebrew is on PATH.
[[ -o interactive ]] || return
HISTFILE=${HISTFILE:-$HOME/.zhistory}
HISTSIZE=10000
SAVEHIST=10000
setopt share_history hist_expire_dups_first hist_ignore_dups hist_ignore_space hist_verify append_history
bindkey '^[[A' history-search-backward
bindkey '^[[B' history-search-forward
bindkey '^R' history-incremental-search-backward

if (( $+commands[nvim] )); then
  export EDITOR=nvim VISUAL=nvim
  alias vim=nvim
fi
alias gs='git status'
if (( $+commands[eza] )); then
  alias ls='eza --icons=always'
  alias ll='eza -la --icons=always'
  alias la='eza -a --icons=always'
  alias lt='eza --tree --icons=always'
  alias lta='eza --tree -a --icons=always'
fi

if (( $+commands[brew] )); then
  workstation_share="$(brew --prefix)/share"
  fpath=("$workstation_share/zsh-completions" $fpath)
  autoload -Uz compinit
  compinit -i
  [[ -r "$workstation_share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]] &&
    source "$workstation_share/zsh-autosuggestions/zsh-autosuggestions.zsh"
fi

if (( $+commands[fzf] && $+commands[fd] && $+commands[eza] && $+commands[bat] )); then
  eval "$(fzf --zsh)"
  function {

    local fg="#CBE0F0"
    local bg="#011628"
    local bg_highlight="#143652"
    local purple="#B388FF"
    local blue="#06BCE4"
    local cyan="#2CF9ED"

    export FZF_DEFAULT_OPTS="--color=fg:${fg},bg:${bg},hl:${purple},fg+:${fg},bg+:${bg_highlight},hl+:${purple},info:${blue},prompt:${cyan},pointer:${cyan},marker:${cyan},spinner:${cyan},header:${cyan}"
    export FZF_DEFAULT_COMMAND="fd --hidden --strip-cwd-prefix --exclude .git"
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    export FZF_ALT_C_COMMAND="fd --type=d --hidden --strip-cwd-prefix --exclude .git"

    _fzf_compgen_path() { fd --hidden --exclude .git . "$1" }
    _fzf_compgen_dir() { fd --type=d --hidden --exclude .git . "$1" }

    local show_file_or_dir_preview="if [ -d {} ]; then eza --tree --color=always {} | head -200; else bat -n --color=always --line-range :500 {}; fi"
    export FZF_CTRL_T_OPTS="--preview '$show_file_or_dir_preview'"
    export FZF_ALT_C_OPTS="--preview 'eza --tree --color=always {} | head -200'"
  }
fi

(( $+commands[starship] )) && eval "$(starship init zsh)"
(( $+commands[zoxide] )) && eval "$(zoxide init zsh --cmd cd)"
if [[ -n $workstation_share && -r "$workstation_share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]]; then
  source "$workstation_share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi
unset workstation_share
