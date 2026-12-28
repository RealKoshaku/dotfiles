#!/bin/sh
# install.sh — installe les outils et lie les dotfiles avec GNU Stow.
# Compatible macOS, Fedora (et dérivées RHEL) et Debian (et Ubuntu, Mint…).
#
# Usage : sh install.sh

set -eu

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd -P)"
BIN_DIR="$HOME/.local/bin"

# Paquets Stow à lier dans $HOME
STOW_PACKAGES="zsh sheldon starship kitty atuin"

# Outils à installer, sous la forme "commande:paquet"
TOOLS="git:git curl:curl zsh:zsh stow:stow nvim:neovim eza:eza zoxide:zoxide starship:starship sheldon:sheldon fastfetch:fastfetch fzf:fzf fd:fd bat:bat atuin:atuin delta:git-delta yazi:yazi lazygit:lazygit kitty:kitty"

export PATH="$BIN_DIR:$PATH"
FAILED=""

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!!\033[0m  %s\n' "$*" >&2; }
die()  { printf '\033[1;31mxx\033[0m  %s\n' "$*" >&2; exit 1; }
has()  { command -v "$1" >/dev/null 2>&1; }

if [ "$(id -u)" -eq 0 ]; then SUDO=""; else SUDO="sudo"; fi

# --- Détection du système ----------------------------------------------------

detect_os() {
  case "$(uname -s)" in
    Darwin) OS=macos ;;
    Linux)
      [ -r /etc/os-release ] || die "/etc/os-release introuvable"
      . /etc/os-release
      case "$ID ${ID_LIKE:-}" in
        *fedora*|*rhel*)   OS=fedora ;;
        *debian*|*ubuntu*) OS=debian ;;
        *) die "Distribution non supportée : $ID" ;;
      esac
      ;;
    *) die "Système non supporté : $(uname -s)" ;;
  esac
}

# --- Gestionnaire de paquets -------------------------------------------------

pm_setup() {
  case "$OS" in
    macos)
      if ! has brew; then
        info "Installation de Homebrew…"
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
      fi
      # Rend brew disponible dans ce script (Apple Silicon ou Intel)
      if [ -x /opt/homebrew/bin/brew ]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
      elif [ -x /usr/local/bin/brew ]; then
        eval "$(/usr/local/bin/brew shellenv)"
      fi
      ;;
    debian) $SUDO apt-get update -q ;;
    fedora) : ;;
  esac
}

pm_install() {
  case "$OS" in
    macos)  brew install "$1" ;;
    fedora) $SUDO dnf install -y "$1" ;;
    debian) $SUDO apt-get install -y -q "$1" ;;
  esac
}

# --- Installations de secours (paquet absent des dépôts) ---------------------

install_eza_binary() {
  arch="$(uname -m)"
  case "$arch" in
    x86_64|aarch64) ;;
    arm64) arch=aarch64 ;;
    *) return 1 ;;
  esac
  curl -fsSL "https://github.com/eza-community/eza/releases/latest/download/eza_${arch}-unknown-linux-gnu.tar.gz" \
    | tar -xz -C "$BIN_DIR"
}

install_fastfetch_binary() {
  # Pas de fallback binaire générique connu hors Debian/Fedora (ex. macOS,
  # où fastfetch est de toute façon disponible via brew).
  [ "$OS" = "debian" ] || [ "$OS" = "fedora" ] || return 1
  arch="$(uname -m)"
  case "$arch" in
    x86_64) arch=amd64 ;;
    aarch64|arm64) arch=aarch64 ;;
    armv7l) arch=armv7l ;;
    *) return 1 ;;
  esac
  tmp="$(mktemp -d)"
  case "$OS" in
    debian)
      curl -fsSL -o "$tmp/fastfetch.deb" \
        "https://github.com/fastfetch-cli/fastfetch/releases/latest/download/fastfetch-linux-${arch}.deb" \
        && $SUDO apt-get install -y -q "$tmp/fastfetch.deb"
      ;;
    fedora)
      $SUDO dnf install -y \
        "https://github.com/fastfetch-cli/fastfetch/releases/latest/download/fastfetch-linux-${arch}.rpm"
      ;;
  esac
  status=$?
  rm -rf "$tmp"
  return $status
}

fallback_install() {
  mkdir -p "$BIN_DIR"
  case "$1" in
    starship)  curl -fsSL https://starship.rs/install.sh | sh -s -- -y -b "$BIN_DIR" ;;
    zoxide)    curl -fsSL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | sh ;;
    sheldon)   curl --proto '=https' -fLsS https://rossmacarthur.github.io/install/crate.sh \
                 | bash -s -- --repo rossmacarthur/sheldon --to "$BIN_DIR" ;;
    eza)       install_eza_binary ;;
    fastfetch) install_fastfetch_binary ;;
    *)         return 1 ;;
  esac
}

install_tools() {
  for entry in $TOOLS; do
    cmd="${entry%%:*}"
    pkg="${entry#*:}"
    if has "$cmd"; then
      info "$pkg déjà installé"
      continue
    fi
    info "Installation de $pkg…"
    if pm_install "$pkg" || fallback_install "$pkg"; then
      :
    else
      warn "Impossible d'installer $pkg"
      FAILED="$FAILED $pkg"
    fi
  done
}

install_font() {
  # Sous Linux, la police est à installer à la main (voir README)
  [ "$OS" = "macos" ] || return 0
  if brew list --cask font-jetbrains-mono-nerd-font >/dev/null 2>&1; then
    info "Police déjà installée"
  else
    info "Installation de la police JetBrainsMono Nerd Font…"
    brew install --cask font-jetbrains-mono-nerd-font || FAILED="$FAILED police"
  fi
}

# --- Liens symboliques -------------------------------------------------------

link_dotfiles() {
  backup_dir="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
  cd "$DOTFILES_DIR"
  for pkg in $STOW_PACKAGES; do
    if [ ! -d "$pkg" ]; then
      warn "Paquet stow « $pkg » introuvable, ignoré"
      continue
    fi
    # Sauvegarde les vrais fichiers qui bloqueraient stow
    find "$pkg" -type f | while IFS= read -r file; do
      rel="${file#"$pkg"/}"
      target="$HOME/$rel"
      [ -e "$target" ] && [ ! -L "$target" ] || continue
      # Fichier déjà servi par le dépôt via un dossier lié : on n'y touche pas
      target_dir="$(cd "$(dirname "$target")" && pwd -P)"
      case "$target_dir/" in "$DOTFILES_DIR"/*) continue ;; esac
      mkdir -p "$backup_dir/$(dirname "$rel")"
      mv "$target" "$backup_dir/$rel"
      warn "Sauvegardé : ~/$rel -> $backup_dir/$rel"
    done
    info "Liaison de $pkg"
    stow --restow --target="$HOME" "$pkg"
  done
}

# --- Shell par défaut --------------------------------------------------------

set_default_shell() {
  zsh_path="$(command -v zsh)"
  case "${SHELL:-}" in
    */zsh) info "zsh est déjà le shell par défaut"; return 0 ;;
  esac
  if ! grep -qx "$zsh_path" /etc/shells; then
    echo "$zsh_path" | $SUDO tee -a /etc/shells >/dev/null
  fi
  info "Passage à zsh comme shell par défaut…"
  # On passe par $SUDO directement : lancé en simple utilisateur, chsh
  # redemande le mot de passe de session via PAM (même juste après un sudo),
  # ce qui échoue en non-interactif et gêne inutilement en interactif.
  user="$(id -un)"
  if $SUDO chsh -s "$zsh_path" "$user" 2>/dev/null; then
    return 0
  fi
  if [ "$OS" != "macos" ] && $SUDO usermod -s "$zsh_path" "$user" 2>/dev/null; then
    return 0
  fi
  warn "Échec : lance « chsh -s $zsh_path » à la main"
}

# --- Main --------------------------------------------------------------------

main() {
  detect_os
  info "Système détecté : $OS"
  pm_setup
  install_tools
  install_font
  link_dotfiles
  if has sheldon; then
    info "Téléchargement des plugins sheldon…"
    sheldon lock
  fi
  if has zsh; then
    set_default_shell
  fi
  if [ -n "$FAILED" ]; then
    warn "Non installés :$FAILED"
  fi
  info "Terminé ! Lance « exec zsh » pour recharger ton shell."
}

main "$@"
