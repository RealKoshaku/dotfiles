# y: browse files with yazi, and stay in the folder you were in when quitting
if (( $+commands[yazi] )); then
  y() {
    local tmp cwd
    tmp="$(mktemp -t yazi-cwd.XXXXXX)" || return
    yazi "$@" --cwd-file="$tmp"
    cwd="$(<"$tmp")"
    rm -f -- "$tmp"
    [[ -n $cwd && $cwd != $PWD && -d $cwd ]] && builtin cd -- "$cwd"
    return 0
  }
fi

# theme [name]: switch the kitty theme live (the prompt and fzf follow)
theme() {
  local dir="$HOME/.config/kitty"
  local -a names=($dir/themes/*.conf(N:t:r))
  if [[ -z $1 || ! -f $dir/themes/$1.conf ]]; then
    print "Usage: theme <${(j:|:)names}>"
    return 1
  fi
  print "include themes/$1.conf" > "$dir/local.conf"
  [[ -n $KITTY_PID ]] && kill -SIGUSR1 "$KITTY_PID"
  return 0
}
_theme() { compadd -- $HOME/.config/kitty/themes/*.conf(N:t:r) }
(( $+functions[compdef] )) && compdef _theme theme
