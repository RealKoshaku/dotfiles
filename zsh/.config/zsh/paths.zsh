OS="$(uname -s)"

export PATH="$HOME/.cargo/bin/:$PATH"

if [ $OS = "Darwin" ]; then
  [ -f "/Users/adahy/.ghcup/env" ] && . "/Users/adahy/.ghcup/env" # ghcup-env
fi

