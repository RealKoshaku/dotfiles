# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

Personal Zsh and kitty dotfiles managed with GNU Stow, targeting macOS, Fedora and Debian (and derivatives).

## Commands

```bash
sh install.sh                                      # full setup: installs tools, stows packages, changes default shell
stow --restow --target="$HOME" zsh                 # relink one package (after adding/moving files in it)
stow --simulate --verbose --target="$HOME" zsh     # dry run
sheldon lock                                       # fetch plugins after editing plugins.toml
exec zsh                                           # reload the shell
sh -n install.sh                                   # syntax check
```

There is no test suite. `install.sh` has been tested by running it in `debian:bookworm` and `fedora:latest` Docker containers, and manually on macOS. It modifies the real system (package installs, `chsh`, moving files in `$HOME`), so prefer a container for testing changes.

## Architecture

Each top-level directory (`zsh`, `sheldon`, `starship`, `kitty`, `atuin`) is a Stow package whose contents mirror `$HOME`: `zsh/.zshrc` is linked to `~/.zshrc`, `starship/.config/starship.toml` to `~/.config/starship.toml`. On a machine where the packages are linked, editing a file here changes the live config immediately.

`install.sh` is driven by two lists at the top:

- `STOW_PACKAGES`: packages to link. A new package directory must be added here.
- `TOOLS`: `command:package` pairs. The command is used to detect whether the tool is already installed, the package is what gets passed to brew/dnf/apt. `pm_install` runs first; if it fails, `fallback_install` tries an official installer or release binary, usually into `~/.local/bin`. A tool missing from a distro's repos needs a case there. Tools that still fail are collected in `FAILED` and reported at the end rather than aborting.

Before stowing, `link_dotfiles` moves conflicting real files to `~/.dotfiles-backup/<timestamp>/`, skipping files that already resolve into this repo through a linked directory.

Load order in `.zshrc` matters: `paths.zsh` and `fpath` additions, `fzf --zsh`, `sheldon source`, aliases and functions, then atuin (takes over Ctrl+R), zoxide, starship and `transient.zsh`. Sheldon itself loads zsh-completions, then `completion.zsh` through an inline plugin, then fzf-tab, then the widget plugins. `completion.zsh` holds the only `compinit` call, with a dump refreshed daily; a second call (Docker Desktop tends to append one to `.zshrc`) makes startup several times slower.

`transient.zsh` collapses submitted prompts by swapping `PROMPT` in a `line-finish` hook, so it must load after `starship init`.

Starship, fzf, bat and delta use ANSI colours so they follow the kitty theme. `theme <name>` writes `~/.config/kitty/local.conf` (untracked), which `kitty.conf` includes last.

Atuin's config is in `~/.config/atuin`, which it only reads because `.zshrc` sets `ATUIN_CONFIG_DIR`. Don't stow anything into `~/.atuin`: its history database lives there.

## Conventions

- `install.sh` is POSIX `sh` (`#!/bin/sh`, `set -eu`), so no bashisms. It must stay idempotent.
- Comments and user-facing messages in `install.sh` are in French; the README is in English.
- `zsh/.config/zsh/paths.zsh` is gitignored: it holds machine-specific paths. Keep it untracked and keep its sourcing in `.zshrc` conditional.
- The config is shared across OSes, so guard anything platform- or tool-specific, as `aliases.zsh` does with `(( $+commands[kitten] ))`.
- The README lists the packages, prerequisites and manual `stow` commands; update it when adding a package or tool.
