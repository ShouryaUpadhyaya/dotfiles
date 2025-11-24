#!/bin/bash

# Script to migrate symlinked configs from ~/.mydotfiles to stow-managed dotfiles
# This will copy the actual files and set them up for stow management
# Usage: ./migrate-symlinks.sh [--dry-run]

# Don't use set -e because arithmetic operations can return non-zero
# set -e

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
TARGET="$HOME"

DRY_RUN=false
if [ "$1" == "--dry-run" ]; then
    DRY_RUN=true
    echo "🔍 DRY RUN MODE - No changes will be made"
    echo ""
fi

# Try to auto-detect the old dotfiles location
# Check common locations
POSSIBLE_LOCATIONS=(
    "$HOME/.mydotfiles/com.ml4w.dotfiles.stable"
    "$HOME/other/dotfiles/dotfiles"
    "$HOME/dotfiles-old"
)

OLD_DOTFILES=""
for location in "${POSSIBLE_LOCATIONS[@]}"; do
    if [ -d "$location/.config" ] || [ -d "$location" ]; then
        OLD_DOTFILES="$location"
        break
    fi
done

# If not found, try to detect from a symlink
if [ -z "$OLD_DOTFILES" ]; then
    # Check if any symlink exists and try to find the source
    for symlink in ~/.config/nvim ~/.config/fish ~/.config/gtk-3.0; do
        if [ -L "$symlink" ]; then
            LINK_TARGET=$(readlink -f "$symlink" 2>/dev/null)
            if [ -n "$LINK_TARGET" ] && [ -e "$LINK_TARGET" ]; then
                # Extract the base directory (go up to .config, then one more level)
                OLD_DOTFILES=$(dirname "$(dirname "$LINK_TARGET")")
                if [ -d "$OLD_DOTFILES" ]; then
                    break
                fi
            fi
        fi
    done
fi

# List of configs to migrate (from .config directory)
CONFIGS=(
    "nvim"
    "fish"
    "gtk-3.0"
    "gtk-4.0"
    "vim"
    "rofi"
    "kitty"
    "waybar"
    "swaync"
    "wlogout"
    "hypr"
    "qt6ct"
    "fastfetch"
    "matugen"
    "ml4w"
    "nwg-dock-hyprland"
    "ohmyposh"
    "sidepad"
    "walker"
    "waypaper"
    "xsettingsd"
    "bashrc"
    "chromium-flags.conf"
    "edge-flags.conf"
    "zshrc"
)

# Check if old dotfiles directory exists
if [ -z "$OLD_DOTFILES" ] || [ ! -d "$OLD_DOTFILES" ]; then
    echo "❌ Error: Could not find old dotfiles directory!"
    echo ""
    echo "Tried the following locations:"
    for loc in "${POSSIBLE_LOCATIONS[@]}"; do
        echo "  - $loc"
    done
    echo ""
    echo "Please specify the path manually or ensure the directory exists."
    echo "You can also check where your symlinks point:"
    echo "  readlink -f ~/.config/nvim"
    exit 1
fi

echo "📦 Found old dotfiles at: $OLD_DOTFILES"
echo "Migrating symlinked configs to stow-managed dotfiles..."
echo ""

MIGRATED=0
SKIPPED=0
ERRORS=0

for config in "${CONFIGS[@]}"; do
    # Skip backup directories
    if [[ "$config" == *"backup"* ]] || [[ "$config" == *"back-up"* ]]; then
        continue
    fi
    
    # Try both .config subdirectory and direct path
    if [ -d "$OLD_DOTFILES/.config" ]; then
        SOURCE_PATH="$OLD_DOTFILES/.config/$config"
    else
        SOURCE_PATH="$OLD_DOTFILES/$config"
    fi
    TARGET_SYMLINK="$HOME/.config/$config"
    
    # Check if source exists
    if [ ! -e "$SOURCE_PATH" ]; then
        echo "⚠️  Skipping $config: source not found at $SOURCE_PATH"
        ((SKIPPED++))
        continue
    fi
    
    # Check if target is a symlink (including broken ones)
    if [ -L "$TARGET_SYMLINK" ]; then
        CURRENT_LINK=$(readlink "$TARGET_SYMLINK" 2>/dev/null || echo "")
        CURRENT_LINK_FULL=$(readlink -f "$TARGET_SYMLINK" 2>/dev/null || echo "")
        
        # Migrate if:
        # 1. Symlink is broken (CURRENT_LINK_FULL is empty) OR
        # 2. Symlink points to old dotfiles location
        if [ -z "$CURRENT_LINK_FULL" ] || [[ "$CURRENT_LINK" == *"mydotfiles"* ]] || [[ "$CURRENT_LINK_FULL" == *"mydotfiles"* ]]; then
            echo "📦 Migrating $config..."
            
            if [ "$DRY_RUN" = true ]; then
                echo "   [DRY RUN] Would copy $SOURCE_PATH to $DOTFILES_DIR/$config/.config/$config"
                echo "   [DRY RUN] Would remove symlink $TARGET_SYMLINK"
                echo "   [DRY RUN] Would run: stow -t $TARGET $config"
                ((MIGRATED++))
            else
                # Create package directory structure
                PACKAGE_DIR="$DOTFILES_DIR/$config"
                mkdir -p "$PACKAGE_DIR/.config"
                
                # Copy the files
                if [ -d "$SOURCE_PATH" ]; then
                    cp -r "$SOURCE_PATH" "$PACKAGE_DIR/.config/$config"
                else
                    cp "$SOURCE_PATH" "$PACKAGE_DIR/.config/$config"
                fi
                
                # Remove old symlink
                rm "$TARGET_SYMLINK"
                
                # Install with stow
                cd "$DOTFILES_DIR"
                if stow -t "$TARGET" "$config" 2>/dev/null; then
                    echo "   ✓ Migrated and installed $config"
                    ((MIGRATED++))
                else
                    echo "   ⚠️  Warning: Could not stow $config (may need to remove conflicting files first)"
                    ((ERRORS++))
                fi
            fi
        else
            echo "⚠️  Skipping $config: symlink points to different location ($CURRENT_LINK)"
            ((SKIPPED++))
        fi
    elif [ -d "$TARGET_SYMLINK" ] || [ -f "$TARGET_SYMLINK" ]; then
        # Already a real file/directory - skip
        echo "⚠️  Skipping $config: already a real file/directory (not a symlink)"
        ((SKIPPED++))
    else
        # Target doesn't exist - we can still migrate if source exists
        echo "📦 Migrating $config (target doesn't exist, will create)..."
        
        if [ "$DRY_RUN" = true ]; then
            echo "   [DRY RUN] Would copy $SOURCE_PATH to $DOTFILES_DIR/$config/.config/$config"
            echo "   [DRY RUN] Would run: stow -t $TARGET $config"
            ((MIGRATED++))
        else
            # Create package directory structure
            PACKAGE_DIR="$DOTFILES_DIR/$config"
            mkdir -p "$PACKAGE_DIR/.config"
            
            # Copy the files
            if [ -d "$SOURCE_PATH" ]; then
                cp -r "$SOURCE_PATH" "$PACKAGE_DIR/.config/$config"
            else
                cp "$SOURCE_PATH" "$PACKAGE_DIR/.config/$config"
            fi
            
            # Install with stow
            cd "$DOTFILES_DIR"
            if stow -t "$TARGET" "$config" 2>/dev/null; then
                echo "   ✓ Migrated and installed $config"
                ((MIGRATED++))
            else
                echo "   ⚠️  Warning: Could not stow $config"
                ((ERRORS++))
            fi
        fi
    fi
done

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
if [ "$DRY_RUN" = true ]; then
    echo "Dry run complete!"
    echo "  Would migrate: $MIGRATED"
    echo "  Would skip: $SKIPPED"
    echo ""
    echo "Run without --dry-run to perform the migration."
else
    echo "Migration complete!"
    echo "  ✓ Migrated: $MIGRATED"
    echo "  ⚠️  Skipped: $SKIPPED"
    echo "  ❌ Errors: $ERRORS"
    echo ""
    echo "All migrated configs are now managed by stow."
    echo "To uninstall: ./uninstall.sh <package-name>"
    echo "To reinstall: ./install.sh <package-name>"
fi

