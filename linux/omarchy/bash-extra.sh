# shellcheck shell=bash
alias vim="nvim"

# Match confirmation prompts to the dark terminal in this light desktop theme.
if [[ $(< "$HOME/.local/state/omarchy/current/theme.name") == xcode-light-desktop ]]; then
  export GUM_CONFIRM_PROMPT_FOREGROUND='#FFFFFF'
  export GUM_CONFIRM_PROMPT_BACKGROUND='#1F1F24'
  export GUM_CONFIRM_SELECTED_FOREGROUND='#FFFFFF'
  export GUM_CONFIRM_SELECTED_BACKGROUND='#3268C8'
  export GUM_CONFIRM_UNSELECTED_FOREGROUND='#C0C0C0'
  export GUM_CONFIRM_UNSELECTED_BACKGROUND='#1F1F24'
fi
