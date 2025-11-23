#!/bin/bash

# Script to add dotfiles from different directories to stow-managed structure
# Usage: ./add-dotfile.sh <source_path> <target_path_in_home>
# Example: ./add-dotfile.sh ~/.zshrc ~/.zshrc
# Example: ./add-dotfile.sh ~/.config/nvim ~/.config/nvim

set -e

if [ $# -lt 2 ]; then
    echo "Usage: $0 <source_path> <target_path_in_home>"
    echo ""
    echo "Examples:"
    echo "  $0 ~/.zshrc ~/.zshrc"
    echo "  $0 ~/.config/nvim ~/.config/nvim"
    echo "  $0 ~/.config/waybar ~/.config/waybar"
    exit 1
fi

SOURCE="$1"
TARGET="$2"
DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"

# Expand tilde and resolve paths
SOURCE=$(eval echo "$SOURCE")
TARGET=$(eval echo "$TARGET")

# Remove leading ~/ or $HOME/ from target to get relative path
TARGET_REL="${TARGET#\~/}"
TARGET_REL="${TARGET_REL#$HOME/}"

# Determine package name from the first component of target path
# e.g., .zshrc -> zsh, .config/nvim -> nvim
if [[ "$TARGET_REL" == .* ]]; then
    # Hidden file in home directory
    PACKAGE_NAME=$(basename "$TARGET_REL" | sed 's/^\.//')
    TARGET_IN_PACKAGE=".$PACKAGE_NAME"
else
    # File in subdirectory
    PACKAGE_NAME=$(echo "$TARGET_REL" | cut -d'/' -f1 | sed 's/^\.//')
    if [ -z "$PACKAGE_NAME" ]; then
        PACKAGE_NAME=$(echo "$TARGET_REL" | cut -d'/' -f2)
    fi
    TARGET_IN_PACKAGE="$TARGET_REL"
fi

# If package name is still empty or just "config", use the second component
if [ -z "$PACKAGE_NAME" ] || [ "$PACKAGE_NAME" == "config" ]; then
    PACKAGE_NAME=$(echo "$TARGET_REL" | cut -d'/' -f2)
    TARGET_IN_PACKAGE="$TARGET_REL"
fi

# Fallback: use basename of source
if [ -z "$PACKAGE_NAME" ]; then
    PACKAGE_NAME=$(basename "$SOURCE" | sed 's/^\.//')
fi

PACKAGE_DIR="$DOTFILES_DIR/$PACKAGE_NAME"
TARGET_DIR_IN_PACKAGE=$(dirname "$TARGET_IN_PACKAGE")

echo "Source: $SOURCE"
echo "Target: $TARGET"
echo "Package: $PACKAGE_NAME"
echo "Target in package: $TARGET_IN_PACKAGE"

# Check if source exists
if [ ! -e "$SOURCE" ]; then
    echo "Error: Source path '$SOURCE' does not exist!"
    exit 1
fi

# Create package directory structure
if [ "$TARGET_DIR_IN_PACKAGE" != "." ]; then
    mkdir -p "$PACKAGE_DIR/$TARGET_DIR_IN_PACKAGE"
else
    mkdir -p "$PACKAGE_DIR"
fi

# Copy the file/directory
echo "Copying $SOURCE to $PACKAGE_DIR/$TARGET_IN_PACKAGE..."
if [ -d "$SOURCE" ]; then
    cp -r "$SOURCE" "$PACKAGE_DIR/$TARGET_IN_PACKAGE"
else
    cp "$SOURCE" "$PACKAGE_DIR/$TARGET_IN_PACKAGE"
fi

echo ""
echo "✓ Added to package: $PACKAGE_NAME"
echo ""
echo "To install (create symlinks), run:"
echo "  stow -t ~ $PACKAGE_NAME"
echo ""
echo "Or to install all packages:"
echo "  stow -t ~ */"

