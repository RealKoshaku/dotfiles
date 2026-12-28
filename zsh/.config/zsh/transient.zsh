# Transient prompt: once a command is submitted, its two-line prompt collapses
# to a single ❯. Load after `starship init`.
typeset -g _full_prompt="$PROMPT"
# The OSC 133 mark keeps kitty's "jump to prompt" working on collapsed prompts
typeset -g _short_prompt=$'\n%{\e]133;A\a%}%B%F{magenta}❯%f%b '

_transient_collapse() {
  [[ $CONTEXT == start ]] || return 0
  PROMPT="$_short_prompt"
  zle reset-prompt
}
_transient_restore() { PROMPT="$_full_prompt" }

autoload -Uz add-zle-hook-widget add-zsh-hook
add-zle-hook-widget line-finish _transient_collapse
add-zsh-hook precmd _transient_restore
