# Setting Up Dotfiles on a New Desktop

This guide will help you set up all your dotfiles on a fresh desktop installation.

## Prerequisites

- A terminal
- Git (optional, but recommended)
- Internet connection (if cloning from remote)

## Quick Installation

### Method 1: One-Command Setup (If Repository is on GitHub/GitLab)

Replace `YOUR_USERNAME` and `YOUR_REPO` with your actual values:

```bash
export DOTFILES_GIT_URL='https://github.com/YOUR_USERNAME/YOUR_REPO.git' && \
curl -fsSL https://raw.githubusercontent.com/YOUR_USERNAME/YOUR_REPO/main/bootstrap.sh | bash
```

### Method 2: Clone and Install

```bash
# Clone your dotfiles repository
git clone <your-repo-url> ~/dotfiles

# Navigate to the directory
cd ~/dotfiles

# Run the full installation script
./install-all.sh
```

### Method 3: Manual Installation

```bash
# Clone repository
git clone <your-repo-url> ~/dotfiles
cd ~/dotfiles

# Install all packages
./install.sh
```

## What Gets Installed

The installation script will:

1. **Check Dependencies**
   - Install `stow` if not present (requires sudo)
   - Verify git is available

2. **Backup Existing Files**
   - Creates a backup directory: `~/.dotfiles-backup-YYYYMMDD-HHMMSS`
   - Backs up any existing dotfiles that would be overwritten

3. **Install All Packages**
   - Automatically detects all packages in the repository
   - Creates symlinks for each package
   - Reports success/failure for each package

4. **Post-Installation**
   - Provides instructions for next steps
   - Shows backup location if backups were created

## After Installation

1. **Restart your terminal** or run:
   ```bash
   source ~/.zshrc
   ```

2. **Restart your window manager** (if using Hyprland):
   ```bash
   # Log out and log back in, or
   hyprctl reload
   ```

3. **Verify installations**:
   - Check that your shell configuration is loaded
   - Test that applications (kitty, rofi, etc.) use the new configs
   - Verify window manager settings

## Troubleshooting

### Stow Conflicts

If you see errors about conflicts:

```bash
# Check what's conflicting
stow -t ~ -n <package-name>

# Remove conflicting files manually
rm ~/.conflicting-file

# Try installing again
./install.sh <package-name>
```

### Missing Dependencies

If `stow` installation fails:

**Arch Linux:**
```bash
sudo pacman -S stow
```

**Debian/Ubuntu:**
```bash
sudo apt-get update && sudo apt-get install stow
```

**Fedora:**
```bash
sudo dnf install stow
```

**macOS:**
```bash
brew install stow
```

### Restore from Backup

If something goes wrong:

```bash
# Find your backup
ls -la ~/.dotfiles-backup-*

# Restore specific files
cp -r ~/.dotfiles-backup-YYYYMMDD-HHMMSS/.zshrc ~/.zshrc

# Or restore everything
cp -r ~/.dotfiles-backup-YYYYMMDD-HHMMSS/* ~/
```

## Uninstalling

To remove all dotfiles:

```bash
cd ~/dotfiles
./uninstall.sh
```

To remove a specific package:

```bash
./uninstall.sh <package-name>
```

## Updating Dotfiles

If you've made changes to your dotfiles repository:

```bash
cd ~/dotfiles
git pull
./install.sh  # Reinstall to update symlinks
```

## Package List

To see what packages are installed:

```bash
cd ~/dotfiles
ls -d */
```

Common packages you might have:
- `zsh` - Shell configuration
- `git` - Git configuration
- `hypr` - Hyprland window manager
- `kitty` - Terminal emulator
- `rofi` - Application launcher
- `waybar` - Status bar
- `nvim` - Neovim editor
- And more...

## Next Steps

1. Customize your configurations as needed
2. Commit changes to your repository
3. Push to your remote repository for backup
4. Enjoy your consistent setup across all machines! 🎉

