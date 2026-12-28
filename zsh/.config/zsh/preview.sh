#!/bin/sh
# Preview for fzf and fzf-tab: folders as a tree, text files highlighted.
if [ -d "$1" ]; then
  eza --tree --level=2 --all --ignore-glob=.git --icons=always --color=always --group-directories-first -- "$1" 2>/dev/null | head -200
elif [ -f "$1" ]; then
  bat --color=always --style=numbers --line-range=:200 -- "$1" 2>/dev/null || head -200 -- "$1"
fi
