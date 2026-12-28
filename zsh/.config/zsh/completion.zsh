# Run once, by sheldon, after the plugins that extend fpath (see plugins.toml).
# The security audit and dump rebuild happen at most once a day: that is what
# keeps startup fast.
autoload -Uz compinit
() {
  local dump="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump"
  local -a fresh=($dump(N.mh-24))
  if (( $#fresh )); then
    compinit -C -d "$dump"
  else
    mkdir -p "${dump:h}"
    compinit -d "$dump"
    touch "$dump"
    zcompile "$dump"
  fi
}

# Case-insensitive, then partial-word matching
zstyle ':completion:*' matcher-list '' 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*'
zstyle ':completion:*' list-colors 'di=34' 'ln=36' 'ex=32'
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*:git-checkout:*' sort false

# fzf-tab shows the menu itself
zstyle ':completion:*' menu no
zstyle ':fzf-tab:*' use-fzf-default-opts yes
zstyle ':fzf-tab:*' switch-group '<' '>'
zstyle ':fzf-tab:complete:*:*' fzf-preview '$HOME/.config/zsh/preview.sh "${realpath:-$word}"'
zstyle ':fzf-tab:complete:(-command-|-parameter-|kill|brew|ssh):*' fzf-preview ''
