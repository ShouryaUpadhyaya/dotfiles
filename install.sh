#!/bin/bash

# Install all dotfiles using stow
# Usage: ./install.sh [package_name]

set -e

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
TARGET="$HOME"

if [ $# -eq 0 ]; then
    echo "Installing all packages..."
    cd "$DOTFILES_DIR"
    stow -t "$TARGET" */
    echo "✓ All packages installed!"
else
    PACKAGE="$1"
    if [ ! -d "$DOTFILES_DIR/$PACKAGE" ]; then
        echo "Error: Package '$PACKAGE' not found!"
        exit 1
    fi
    echo "Installing package: $PACKAGE"
    cd "$DOTFILES_DIR"
    stow -t "$TARGET" "$PACKAGE"
    echo "✓ Package '$PACKAGE' installed!"
fi

