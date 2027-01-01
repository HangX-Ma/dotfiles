#!/usr/bin/env bash
# Deploy wezterm/wezterm.lua to ~/.wezterm.lua.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODULE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
REPO_ROOT="$(cd "$MODULE_DIR/.." && pwd)"

INSTALL_TAG="wezterm-install"
# shellcheck source=../../scripts/lib.sh
source "$REPO_ROOT/scripts/lib.sh"

SRC_CONF="$MODULE_DIR/wezterm.lua"
DST_CONF="$HOME/.wezterm.lua"

show_help() {
    cat <<EOF
Usage: $0 [-y|--yes] [-s|--symlink] [--copy] [--dry-run] [help|-h|--help]

Deploy WezTerm configuration:
  $DST_CONF -> $SRC_CONF

Options:
    -y, --yes      Assume yes to every prompt (non-interactive).
    -s, --symlink  Symlink target to repo file (default).
    --copy         Copy file instead of symlinking.
    --dry-run      Print planned actions without changing anything.
    help, -h       Show this guidance.
EOF
}

parse_common_args "$@"
deploy_file "$SRC_CONF" "$DST_CONF" ".wezterm.lua"
