# Aliases for ls

alias ls="eza --icons=always"
alias la="eza -a --icons=always"
alias ll="eza -la --icons=always"

# Aliases with kitten

(( $+commands[kitten] )) && alias ssh="kitten ssh"

# Useful aliases
alias ff="fastfetch"
