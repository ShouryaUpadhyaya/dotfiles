#!/bin/bash

# Bootstrap script to set up dotfiles on a new desktop
# This can be downloaded and run directly
# Usage: curl -fsSL <url> | bash
# Or: wget -qO- <url> | bash

set -e

DOTFILES_DIR="$HOME/dotfiles"
GIT_URL="${DOTFILES_GIT_URL:-}"  # Can be set via environment variable

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}  Dotfiles Bootstrap Script${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# Check if dotfiles directory exists
if [ -d "$DOTFILES_DIR" ]; then
    echo -e "${YELLOW}⚠${NC}  Dotfiles directory already exists at $DOTFILES_DIR"
    echo "   Using existing directory..."
    cd "$DOTFILES_DIR"
    
    # Update if it's a git repo
    if [ -d "$DOTFILES_DIR/.git" ]; then
        echo -e "${BLUE}ℹ${NC}  Updating repository..."
        git pull || true
    fi
else
    # Clone repository
    if [ -z "$GIT_URL" ]; then
        echo -e "${YELLOW}⚠${NC}  No git URL provided!"
        echo ""
        echo "Please set DOTFILES_GIT_URL environment variable:"
        echo "  export DOTFILES_GIT_URL='https://github.com/yourusername/dotfiles.git'"
        echo "  curl -fsSL <url> | bash"
        echo ""
        echo "Or clone manually:"
        echo "  git clone <your-repo-url> ~/dotfiles"
        echo "  cd ~/dotfiles && ./install-all.sh"
        exit 1
    fi
    
    echo -e "${BLUE}ℹ${NC}  Cloning dotfiles repository..."
    git clone "$GIT_URL" "$DOTFILES_DIR"
    cd "$DOTFILES_DIR"
fi

# Run the installation script
if [ -f "$DOTFILES_DIR/install-all.sh" ]; then
    echo ""
    echo -e "${BLUE}ℹ${NC}  Running installation script..."
    chmod +x "$DOTFILES_DIR/install-all.sh"
    "$DOTFILES_DIR/install-all.sh"
else
    echo -e "${YELLOW}⚠${NC}  install-all.sh not found!"
    echo "   Trying to install packages manually..."
    
    # Fallback: try to install with stow
    if command -v stow >/dev/null 2>&1; then
        cd "$DOTFILES_DIR"
        stow -t ~ */
        echo -e "${GREEN}✓${NC}  Installed packages with stow"
    else
        echo "Error: stow is not installed and install-all.sh is missing"
        exit 1
    fi
fi

echo ""
echo -e "${GREEN}✓${NC}  Bootstrap complete!"

