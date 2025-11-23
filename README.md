# Dotfiles Management with GNU Stow

This repository uses GNU Stow to manage dotfiles across different directories.

## Structure

Each package (e.g., `zsh`, `git`, `vim`) is in its own directory. Files inside each package directory mirror the target filesystem structure.

## 🚀 Quick Start (New Desktop Setup)

### Option 1: Using Bootstrap Script (Recommended)

If you have this repository on GitHub or another git host:

```bash
# Set your repository URL
export DOTFILES_GIT_URL='https://github.com/yourusername/dotfiles.git'

# Download and run bootstrap script
curl -fsSL https://raw.githubusercontent.com/yourusername/dotfiles/main/bootstrap.sh | bash

# Or with wget
wget -qO- https://raw.githubusercontent.com/yourusername/dotfiles/main/bootstrap.sh | bash
```

### Option 2: Manual Setup

```bash
# Clone the repository
git clone <your-repo-url> ~/dotfiles
cd ~/dotfiles

# Run the installation script
./install-all.sh
```

The `install-all.sh` script will:

- ✅ Check and install dependencies (stow, git)
- ✅ Backup existing dotfiles
- ✅ Install all packages automatically
- ✅ Provide a summary of what was installed

### Option 3: Clone and Install Manually

```bash
git clone <your-repo-url> ~/dotfiles
cd ~/dotfiles
./install.sh  # Install all packages
```

## Usage

### Migrating Existing Symlinked Configs

If you have configs already symlinked to another dotfiles directory (like `~/.mydotfiles/com.ml4w.dotfiles.stable/`), you can migrate them to this stow-managed repository:

```bash
# First, see what would be migrated (dry run)
./migrate-symlinks.sh --dry-run

# Then perform the actual migration
./migrate-symlinks.sh
```

This script will:

1. Copy the actual files from the old location
2. Remove the old symlinks
3. Set up the configs in the stow structure
4. Install them using stow

### Adding new dotfiles

Use the `add-dotfile.sh` script to add dotfiles from different directories:

```bash
# Add a file from home directory
./add-dotfile.sh ~/.zshrc ~/.zshrc

# Add a directory from .config
./add-dotfile.sh ~/.config/nvim ~/.config/nvim

# Add Hyprland config
./add-dotfile.sh ~/.config/hypr ~/.config/hypr

# Add Waybar config
./add-dotfile.sh ~/.config/waybar ~/.config/waybar
```

The script will:

1. Automatically determine the package name
2. Create the appropriate directory structure
3. Copy the file/directory to the package
4. Show you how to install it

### Installing dotfiles (creating symlinks)

```bash
# Install all packages (recommended for new setups)
./install-all.sh

# Or install all packages (simpler, no backup)
./install.sh

# Install a specific package
./install.sh zsh

# Or use stow directly
stow -t ~ */
stow -t ~ zsh
```

**Difference between `install.sh` and `install-all.sh`:**

- `install.sh` - Simple installation, just runs stow
- `install-all.sh` - Full installation with dependency checks, backups, and detailed output

### Uninstalling dotfiles (removing symlinks)

```bash
# Uninstall all packages
./uninstall.sh

# Uninstall a specific package
./uninstall.sh zsh

# Or use stow directly
stow -D -t ~ */
stow -D -t ~ zsh
```

### Manual setup

If you prefer to set up packages manually:

1. Create a package directory: `mkdir -p package-name`
2. Copy the file maintaining directory structure:

   ```bash
   # For files in home directory
   cp ~/.zshrc ~/dotfiles/zsh/.zshrc

   # For files in subdirectories
   mkdir -p ~/dotfiles/nvim/.config/nvim
   cp -r ~/.config/nvim/* ~/dotfiles/nvim/.config/nvim/
   ```

3. Install it: `stow -t ~ package-name`

## Scripts Overview

| Script                | Purpose                                                     |
| --------------------- | ----------------------------------------------------------- |
| `bootstrap.sh`        | One-command setup on a new desktop (downloads and installs) |
| `install-all.sh`      | Full installation with dependency checks and backups        |
| `install.sh`          | Simple installation of all or specific packages             |
| `uninstall.sh`        | Remove symlinks for all or specific packages                |
| `add-dotfile.sh`      | Add new dotfiles to the repository                          |
| `migrate-symlinks.sh` | Migrate existing symlinked configs to stow                  |

## Example Packages

- `zsh/` - zsh configuration files
- `git/` - git configuration
- `vim/` or `nvim/` - editor configuration
- `hyprland/` or `hypr/` - Hyprland window manager config
- `waybar/` - Waybar configuration
- `kitty/` - Kitty terminal configuration
- `rofi/` - Rofi launcher configuration
