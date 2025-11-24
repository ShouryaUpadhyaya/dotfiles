#!/bin/bash

# Script to install all dotfiles on a new desktop
# This script sets up the entire dotfiles environment from scratch
# Usage: ./install-all.sh [--skip-deps] [--git-url <url>]

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
TARGET="$HOME"
SKIP_DEPS=false
GIT_URL=""

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --skip-deps)
            SKIP_DEPS=true
            shift
            ;;
        --git-url)
            GIT_URL="$2"
            shift 2
            ;;
        *)
            echo "Unknown option: $1"
            echo "Usage: $0 [--skip-deps] [--git-url <url>]"
            exit 1
            ;;
    esac
done

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Print colored messages
info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

success() {
    echo -e "${GREEN}✓${NC} $1"
}

warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

error() {
    echo -e "${RED}✗${NC} $1"
}

# Check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Install dependencies
install_dependencies() {
    if [ "$SKIP_DEPS" = true ]; then
        info "Skipping dependency checks..."
        return
    fi

    info "Checking dependencies..."

    # Check for stow
    if ! command_exists stow; then
        warning "stow is not installed. Attempting to install..."
        if command_exists pacman; then
            sudo pacman -S --noconfirm stow
        elif command_exists apt-get; then
            sudo apt-get update && sudo apt-get install -y stow
        elif command_exists dnf; then
            sudo dnf install -y stow
        elif command_exists brew; then
            brew install stow
        else
            error "Could not automatically install stow. Please install it manually."
            error "On Arch: sudo pacman -S stow"
            error "On Debian/Ubuntu: sudo apt-get install stow"
            exit 1
        fi
        success "stow installed"
    else
        success "stow is installed"
    fi

    # Check for git (optional, but recommended)
    if ! command_exists git; then
        warning "git is not installed (optional but recommended)"
    else
        success "git is installed"
    fi
}

# Clone or update dotfiles repository
setup_repository() {
    if [ -n "$GIT_URL" ]; then
        info "Cloning dotfiles from $GIT_URL..."
        if [ -d "$HOME/dotfiles" ]; then
            warning "dotfiles directory already exists. Skipping clone."
        else
            git clone "$GIT_URL" "$HOME/dotfiles"
            success "Repository cloned"
        fi
        cd "$HOME/dotfiles"
    elif [ ! -d "$SCRIPT_DIR/.git" ] && [ -z "$GIT_URL" ]; then
        info "Not a git repository. Using current directory."
    else
        info "Using existing dotfiles directory: $SCRIPT_DIR"
    fi
}

# Backup existing files
backup_existing() {
    info "Checking for existing dotfiles to backup..."
    
    BACKUP_DIR="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
    mkdir -p "$BACKUP_DIR"
    
    # List of files/dirs that might conflict
    CONFLICTS=(
        "$HOME/.zshrc"
        "$HOME/.zprofile"
        "$HOME/.profile"
        "$HOME/.gitconfig"
        "$HOME/.npmrc"
        "$HOME/.config/hypr"
        "$HOME/.config/kitty"
        "$HOME/.config/rofi"
        "$HOME/.config/waybar"
        "$HOME/.config/swaync"
        "$HOME/.config/wlogout"
    )
    
    BACKED_UP=0
    for item in "${CONFLICTS[@]}"; do
        if [ -e "$item" ] && [ ! -L "$item" ]; then
            info "Backing up $item..."
            cp -r "$item" "$BACKUP_DIR/" 2>/dev/null || true
            ((BACKED_UP++))
        fi
    done
    
    if [ $BACKED_UP -gt 0 ]; then
        success "Backed up $BACKED_UP items to $BACKUP_DIR"
    else
        info "No existing files to backup"
    fi
}

# Install all packages
install_packages() {
    info "Installing all dotfiles packages..."
    
    cd "$SCRIPT_DIR"
    
    # Get all package directories
    PACKAGES=()
    EXCLUDE_DIRS=(".git" ".github" "docs" "dev" "node_modules" ".cache")
    
    for dir in */; do
        PACKAGE_NAME="${dir%/}"
        # Skip special directories and script files
        SKIP=false
        for exclude in "${EXCLUDE_DIRS[@]}"; do
            if [ "$PACKAGE_NAME" = "$exclude" ]; then
                SKIP=true
                break
            fi
        done
        
        # Skip if it's a directory and not in exclude list
        if [ "$SKIP" = false ] && [ -d "$dir" ]; then
            PACKAGES+=("$PACKAGE_NAME")
        fi
    done
    
    if [ ${#PACKAGES[@]} -eq 0 ]; then
        warning "No packages found to install!"
        warning "Make sure you've added dotfiles using ./add-dotfile.sh or ./migrate-symlinks.sh"
        return
    fi
    
    info "Found ${#PACKAGES[@]} packages to install:"
    for pkg in "${PACKAGES[@]}"; do
        echo "  - $pkg"
    done
    echo ""
    
    INSTALLED=0
    FAILED=0
    
    for package in "${PACKAGES[@]}"; do
        info "Installing $package..."
        if stow -t "$TARGET" "$package" 2>/dev/null; then
            success "Installed $package"
            ((INSTALLED++))
        else
            error "Failed to install $package (may have conflicts)"
            warning "You may need to remove existing files manually"
            ((FAILED++))
        fi
    done
    
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    success "Installation complete!"
    echo "  ✓ Installed: $INSTALLED packages"
    if [ $FAILED -gt 0 ]; then
        warning "  ⚠ Failed: $FAILED packages (check conflicts above)"
    fi
}

# Post-installation instructions
post_install() {
    echo ""
    info "Post-installation steps:"
    echo ""
    echo "1. Restart your terminal or run: source ~/.zshrc"
    echo "2. If using Hyprland, restart the window manager"
    echo "3. Check that all applications are working correctly"
    echo ""
    
    if [ -d "$HOME/.dotfiles-backup-"* ] 2>/dev/null; then
        BACKUP_DIR=$(ls -td "$HOME/.dotfiles-backup-"* 2>/dev/null | head -1)
        if [ -n "$BACKUP_DIR" ]; then
            warning "Backup created at: $BACKUP_DIR"
            echo "You can restore from backup if needed"
        fi
    fi
    
    echo ""
    success "All done! Your dotfiles are now installed."
}

# Main execution
main() {
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "  Dotfiles Installation Script"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    
    install_dependencies
    echo ""
    
    setup_repository
    echo ""
    
    backup_existing
    echo ""
    
    install_packages
    echo ""
    
    post_install
}

# Run main function
main

