#!/usr/bin/env bash

OS="$(uname -s)"

if [ $OS = "Darwin" ]; then
  echo "Welcome on your Mac!"
elif [ $OS = "Linux" ]; then
  source /etc/os-release
  echo "Welcome on your $PRETTY_NAME"
  
  case $ID in
    debian)
      echo "Helo Deb Deb"
      ;;
    *)
      echo "Helo $ID"
      ;;
  esac
else
  "What the hell are you doing here ${OS}?"
fi
