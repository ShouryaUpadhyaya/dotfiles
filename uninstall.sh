#!/bin/bash

# Uninstall dotfiles using stow
# Usage: ./uninstall.sh [package_name]

set -e

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
TARGET="$HOME"

if [ $# -eq 0 ]; then
    echo "Uninstalling all packages..."
    cd "$DOTFILES_DIR"
    stow -D -t "$TARGET" */
    echo "✓ All packages uninstalled!"
else
    PACKAGE="$1"
    if [ ! -d "$DOTFILES_DIR/$PACKAGE" ]; then
        echo "Error: Package '$PACKAGE' not found!"
        exit 1
    fi
    echo "Uninstalling package: $PACKAGE"
    cd "$DOTFILES_DIR"
    stow -D -t "$TARGET" "$PACKAGE"
    echo "✓ Package '$PACKAGE' uninstalled!"
fi

