# Installation Scripts Summary

This repository now includes comprehensive scripts for setting up dotfiles on a new desktop.

## 📦 Available Scripts

### 1. `install-all.sh` - Full Installation Script

**Purpose:** Complete installation with dependency checks, backups, and detailed output.

**Features:**
- ✅ Automatically installs `stow` if missing
- ✅ Backs up existing dotfiles before installation
- ✅ Detects and installs all packages
- ✅ Provides detailed progress and summary
- ✅ Handles errors gracefully

**Usage:**
```bash
# Full installation (checks dependencies)
./install-all.sh

# Skip dependency checks (if stow is already installed)
./install-all.sh --skip-deps
```

**When to use:**
- Setting up on a completely new desktop
- First time installation
- When you want automatic backups

### 2. `bootstrap.sh` - One-Command Setup

**Purpose:** Download and install dotfiles from a remote repository in one command.

**Features:**
- Downloads/clones the repository
- Runs the full installation automatically
- Can be run via curl/wget from a URL

**Usage:**
```bash
# Set your repository URL
export DOTFILES_GIT_URL='https://github.com/yourusername/dotfiles.git'

# Download and install
curl -fsSL https://raw.githubusercontent.com/yourusername/dotfiles/main/bootstrap.sh | bash
```

**When to use:**
- Quick setup on a new machine
- When you want a single command to do everything
- Remote installation from GitHub/GitLab

### 3. `install.sh` - Simple Installation

**Purpose:** Quick installation without extra features.

**Usage:**
```bash
# Install all packages
./install.sh

# Install specific package
./install.sh zsh
```

**When to use:**
- Quick reinstallation after updates
- Installing specific packages
- When you don't need backups

### 4. `uninstall.sh` - Remove Packages

**Purpose:** Remove symlinks for all or specific packages.

**Usage:**
```bash
# Uninstall all
./uninstall.sh

# Uninstall specific package
./uninstall.sh zsh
```

## 🚀 Quick Start Guide

### For New Desktop Setup:

1. **Clone the repository:**
   ```bash
   git clone <your-repo-url> ~/dotfiles
   cd ~/dotfiles
   ```

2. **Run full installation:**
   ```bash
   ./install-all.sh
   ```

3. **Restart terminal or source config:**
   ```bash
   source ~/.zshrc
   ```

### For Remote Installation:

```bash
export DOTFILES_GIT_URL='https://github.com/yourusername/dotfiles.git'
curl -fsSL https://raw.githubusercontent.com/yourusername/dotfiles/main/bootstrap.sh | bash
```

## 📋 Installation Process

When you run `install-all.sh`, it will:

1. **Check Dependencies**
   - Verifies `stow` is installed
   - Attempts to install if missing (requires sudo)
   - Checks for git (optional)

2. **Backup Existing Files**
   - Creates backup directory: `~/.dotfiles-backup-YYYYMMDD-HHMMSS`
   - Backs up any files that would be overwritten
   - Lists what was backed up

3. **Install Packages**
   - Scans for all package directories
   - Lists packages to be installed
   - Installs each package with stow
   - Reports success/failure for each

4. **Post-Installation**
   - Shows summary of installed packages
   - Provides next steps
   - Shows backup location

## 🔧 Troubleshooting

### Installation Fails

If a package fails to install:

1. Check for conflicts:
   ```bash
   stow -t ~ -n <package-name>
   ```

2. Remove conflicting files:
   ```bash
   rm ~/.conflicting-file
   ```

3. Try again:
   ```bash
   ./install.sh <package-name>
   ```

### Restore from Backup

```bash
# Find backup
ls -la ~/.dotfiles-backup-*

# Restore files
cp -r ~/.dotfiles-backup-YYYYMMDD-HHMMSS/* ~/
```

## 📚 Documentation

- **README.md** - Main documentation
- **NEW_DESKTOP_SETUP.md** - Detailed setup guide
- **STOW_RECOMMENDATIONS.md** - What to stow guide

## 🎯 Best Practices

1. **Always backup first** - Use `install-all.sh` for first-time setup
2. **Test on a new system** - Verify the installation works
3. **Keep repository updated** - Commit and push changes regularly
4. **Document customizations** - Note any system-specific changes

## ✨ Features

- ✅ Automatic dependency installation
- ✅ Backup before installation
- ✅ Detailed progress reporting
- ✅ Error handling and recovery
- ✅ Support for remote installation
- ✅ Package-by-package installation
- ✅ Easy uninstallation

All scripts are ready to use! 🎉

