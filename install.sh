#!/usr/bin/env bash

OS="$(uname -s)"

if [ $OS = "Darwin" ]; then
  echo "Welcome on your Mac!"
elif [ $OS = "Linux" ]; then
  source /etc/os-release
  echo "Welcom on your $PRETTY_NAME"
else
  "What the hell are you doing here ${OS}?"
fi
