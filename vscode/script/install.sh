#!/usr/bin/env bash
# Deploy VS Code settings.json and keybindings.json to the platform User dir.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODULE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
REPO_ROOT="$(cd "$MODULE_DIR/.." && pwd)"

INSTALL_TAG="vscode-install"
# shellcheck source=../../scripts/lib.sh
source "$REPO_ROOT/scripts/lib.sh"

detect_vscode_user_dir() {
    if [ -n "${VSCODE_USER_DIR:-}" ]; then
        printf '%s' "$VSCODE_USER_DIR"
        return
    fi
    case "$(uname -s)" in
        Darwin)
            printf '%s' "$HOME/Library/Application Support/Code/User"
            ;;
        MINGW*|MSYS*|CYGWIN*)
            if [ -n "${APPDATA:-}" ]; then
                printf '%s' "$APPDATA/Code/User"
            else
                printf '%s' "$HOME/AppData/Roaming/Code/User"
            fi
            ;;
        *)
            printf '%s' "${XDG_CONFIG_HOME:-$HOME/.config}/Code/User"
            ;;
    esac
}

DST_DIR="$(detect_vscode_user_dir)"

show_help() {
    cat <<EOF
Usage: $0 [-y|--yes] [-s|--symlink] [--copy] [--dry-run] [help|-h|--help]

Deploy VS Code user settings & keybindings into:
  $DST_DIR
(Override target directory via VSCODE_USER_DIR.)

Options:
    -y, --yes      Assume yes to every prompt (non-interactive).
    -s, --symlink  Symlink targets to repo files (default).
    --copy         Copy files instead of symlinking.
    --dry-run      Print planned actions without changing anything.
    help, -h       Show this guidance.
EOF
}

parse_common_args "$@"
deploy_file "$MODULE_DIR/settings.json" "$DST_DIR/settings.json" "settings.json"
deploy_file "$MODULE_DIR/keybindings.json" "$DST_DIR/keybindings.json" "keybindings.json"
