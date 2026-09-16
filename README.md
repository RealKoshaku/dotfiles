# Dotfiles

My personal dotfiles for Zsh, managed with [GNU Stow](https://www.gnu.org/software/stow/).

## What's Included

| Package | Purpose |
|---------|---------|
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

1. Clone this repository:

```bash
git clone <repo-url> ~/dotfiles
```

2. Use Stow to symlink the packages you want into your home directory:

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

3. Reload your shell:

```bash
exec zsh
```

## Notes

- **`install.sh` is not usable yet** -- it is a work in progress and should not be run.
- Zoxide is initialized in `.zshrc` via `eval "$(zoxide init zsh)"`.
- Sheldon sources plugins defined in `sheldon/.config/sheldon/plugins.toml`.
- Starship prompt is initialized in `.zshrc` via `eval "$(starship init zsh)"`.
