# History
HISTFILE=~/.histfile
HISTSIZE=100000
SAVEHIST=100000
setopt SHARE_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS

# Vi mode, without the delay after Esc
bindkey -v
KEYTIMEOUT=10
bindkey -v '^?' backward-delete-char   # Backspace works past the insertion point

setopt AUTO_CD INTERACTIVE_COMMENTS

export EDITOR="nvim"

# ANSI colours everywhere, so that everything follows the kitty theme
export BAT_THEME="ansi"
export FZF_DEFAULT_OPTS="--layout=reverse --height=60% --border=rounded --info=inline-right \
--prompt='❯ ' --pointer='▌' --gutter=' ' --marker='✓' \
--color=16,fg:-1,bg:-1,hl:5,fg+:-1:bold,bg+:-1,hl+:13,prompt:5,pointer:5,marker:2,info:8,border:8,header:4"
(( $+commands[delta] )) && export GIT_PAGER="delta --syntax-theme=ansi --line-numbers --navigate --hyperlinks"

# Paths (paths.zsh is machine-specific and not tracked)
if [[ -e $HOME/.config/zsh/paths.zsh ]]; then
  source $HOME/.config/zsh/paths.zsh
fi
[[ -d $HOME/.docker/completions ]] && fpath=($HOME/.docker/completions $fpath)

# fzf: Ctrl+T inserts a file. Ctrl+R is left to atuin, Tab to fzf-tab (loaded by sheldon).
if [[ -t 0 ]] && (( $+commands[fzf] )); then
  (( $+commands[fd] )) && export FZF_CTRL_T_COMMAND="fd --hidden --exclude .git"
  export FZF_CTRL_T_OPTS="--preview '$HOME/.config/zsh/preview.sh {}'"
  FZF_ALT_C_COMMAND= source <(fzf --zsh)
fi

# Plugins, including compinit
eval "$(sheldon source)"

source $HOME/.config/zsh/aliases.zsh
source $HOME/.config/zsh/functions.zsh

# Without this, atuin prefers the default config it creates in ~/.atuin
export ATUIN_CONFIG_DIR="$HOME/.config/atuin"
(( $+commands[atuin] )) && eval "$(atuin init zsh)"
eval "$(zoxide init zsh)"
eval "$(starship init zsh)"
source $HOME/.config/zsh/transient.zsh
