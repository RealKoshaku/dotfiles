# Lines configured by zsh-newuser-install
HISTFILE=~/.histfile
HISTSIZE=1000
SAVEHIST=1000
bindkey -v
# End of lines configured by zsh-newuser-install
# The following lines were added by compinstall
zstyle :compinstall filename '/home/koshaku/.zshrc'

autoload -Uz compinit
compinit
# End of lines added by compinstall

# Some variables
export EDITOR="nvim"

# Selection menu
zmodload zsh/complist

# Make it prettier
zstyle ':completion:*' menu select
zstyle ':completion:*' list-colors 
zstyle ':completion:*:default' menu select=1

# Sources
source $HOME/.config/zsh/aliases.zsh
if [[ -e $HOME/.config/zsh/paths.zsh ]]; then
  source $HOME/.config/zsh/paths.zsh
fi

# End things
eval "$(sheldon source)"
eval "$(zoxide init zsh)"
eval "$(starship init zsh)"
# The following lines have been added by Docker Desktop to enable Docker CLI completions.
fpath=(/Users/adahy/.docker/completions $fpath)
autoload -Uz compinit
(( ${+_comps[docker]} )) || compinit
# End of Docker CLI completions
