#!/usr/bin/env bash

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Files and directories to exclude from symlinking
SYMLINK_EXCLUDE_FILES=(
    "^README\.md$"
    "^\.gitignore$"
    "^\.git/"
    "^\.DS_Store$"
    "^\.bin/"
    "^\.claude/"
)

# Check if a file should be excluded
is_excluded() {
    local file="$1"
    local pattern

    for pattern in "${SYMLINK_EXCLUDE_FILES[@]}"; do
        if [[ "$file" =~ $pattern ]]; then
            return 0
        fi
    done
    return 1
}

# Create symbolic link for a single item
create_symlink() {
    local source="$1"
    local target="$2"

    local link_dir
    link_dir="$(dirname "$target")"

    # Create parent directory if needed
    if ! mkdir -p "$link_dir"; then
        echo "Failed to create directory: $link_dir" >&2
        return 1
    fi

    # Check existing file (warn if not a symlink)
    if [ -e "$target" ] && [ ! -L "$target" ]; then
        echo "⚠️  Warning: $target exists and is not a symlink. Skipping." >&2
        return 1
    fi

    # Create or update symlink
    if [ -L "$target" ]; then
        # Skip if already pointing to correct source
        if [ "$(readlink "$target")" = "$source" ]; then
            echo "✅ $(basename "$target") is already linked correctly"
            return 0
        fi
        echo "→ Updating $(basename "$target")"
        ln -sfv "$source" "$target"
    else
        echo "→ Linking $(basename "$target")"
        ln -sv "$source" "$target"
    fi
}

# Link .config directories and files
link_config_items() {
    local config_source="${DOTFILES_DIR}/.config"

    if [ ! -d "$config_source" ]; then
        return
    fi

    echo "Linking .config items..."

    for item in "$config_source"/*; do
        if [ -e "$item" ]; then
            local item_name
            item_name=$(basename "$item")
            local target="${HOME}/.config/${item_name}"

            if is_excluded ".config/${item_name}"; then
                continue
            fi

            create_symlink "$item" "$target" || true
        fi
    done

    echo ""
}

# Link root-level files
link_root_files() {
    echo "Linking root-level files..."

    while IFS= read -r file; do
        # Skip .config directory contents (already handled)
        if [[ "$file" =~ ^\.config/ ]]; then
            continue
        fi

        if is_excluded "$file"; then
            continue
        fi

        local source="${DOTFILES_DIR}/${file}"
        local target="${HOME}/${file}"

        create_symlink "$source" "$target" || true
    done < <(find . -type f -not -path '*.git/*' -not -name '.DS_Store' | sed 's|^\./||')

    echo ""
}

# Main execution
main() {
    if ! cd "$DOTFILES_DIR"; then
        echo "Error: $DOTFILES_DIR not found." >&2
        exit 1
    fi

    echo "Processing dotfiles in $DOTFILES_DIR..."
    echo ""

    # Link .config items (directories and files) first
    link_config_items

    # Then link root-level files
    link_root_files

    echo "✅ Complete!"
}

main "$@"
