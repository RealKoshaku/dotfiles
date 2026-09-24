# Dotfiles

My personal dotfiles for Zsh, managed with [GNU Stow](https://www.gnu.org/software/stow/).

## What's Included

| Package | Purpose |
| --------- | --------- |
| **zsh** | Zsh config (`.zshrc`, aliases, paths) |
| **sheldon** | Plugin manager for Zsh |
| **zoxide** | Smarter `cd` replacement |
| **starship** | Cross-shell prompt |

## Prerequisites

### Stow

Stow creates symlinks from this repo into your home directory.

```bash
brew install stow        # macOS
sudo apt install stow    # Debian/Ubuntu
sudo dnf install stow    # Fedora
```

### Sheldon

Zsh plugin manager (used instead of oh-my-zsh).

```bash
brew install sheldon     # macOS
cargo install sheldon    # any platform (requires Rust)
```

Or via the install script from the official repo:

```sh
curl -fsSL https://raw.githubusercontent.com/rossmacarthur/sheldon/c/trunk/install.sh | bash
```

### Zoxide

A smarter `cd` that remembers your directories.

```bash
brew install zoxide      # macOS
sudo apt install zoxide  # Debian/Ubuntu
sudo dnf install zoxide  # Fedora
curl -sSfL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | sh
```

### Starship

Cross-shell prompt.

```bash
brew install starship    # macOS
sudo apt install starship # Debian/Ubuntu
curl -sS https://starship.rs/install.sh | sh
```

## Installation

### Automatic

Clone this repository and run `install.sh`. It detects your OS (macOS, Fedora, Debian and derivatives), installs the required tools, symlinks the packages below with Stow, and sets zsh as your default shell:

```bash
git clone <repo-url> ~/dotfiles
cd ~/dotfiles
sh install.sh
```

The script is idempotent — you can re-run it any time (e.g. after adding a new tool to `TOOLS` in the script). When a tool isn't packaged for your distro (e.g. `starship`, `sheldon` or `eza` on Debian), it falls back to the tool's official installer and puts the binary in `~/.local/bin`.

Tested in Docker containers on `debian:bookworm` and `fedora:latest` (both `aarch64`), and manually on macOS.

### Manual

1. Clone this repository:

```bash
git clone <repo-url> ~/dotfiles
```

1. Install the prerequisites above, then use Stow to symlink the packages you want into your home directory:

```bash
cd ~/dotfiles

# Install everything
stow zsh sheldon starship

# Or install individually
stow zsh
stow sheldon
stow starship
```

Stow will create symlinks in `~/` pointing to the files inside each package folder. For example, `stow zsh` symlinks `zsh/.zshrc` to `~/.zshrc`.

1. Reload your shell:

```bash
exec zsh
```

## Notes

- Zoxide is initialized in `.zshrc` via `eval "$(zoxide init zsh)"`.
- Sheldon sources plugins defined in `sheldon/.config/sheldon/plugins.toml`.
- Starship prompt is initialized in `.zshrc` via `eval "$(starship init zsh)"`.
this is a test
