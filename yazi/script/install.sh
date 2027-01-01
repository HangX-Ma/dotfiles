#!/usr/bin/env bash
# Deploy Yazi theme files to ${XDG_CONFIG_HOME:-$HOME/.config}/yazi/.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODULE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
REPO_ROOT="$(cd "$MODULE_DIR/.." && pwd)"

INSTALL_TAG="yazi-install"
# shellcheck source=../../scripts/lib.sh
source "$REPO_ROOT/scripts/lib.sh"

DST_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/yazi"

show_help() {
    cat <<EOF
Usage: $0 [-y|--yes] [-s|--symlink] [--copy] [--dry-run] [help|-h|--help]

Deploy Yazi theme files into $DST_DIR:
  theme.toml                 -> $MODULE_DIR/theme.toml
  Catppuccin-mocha.tmTheme   -> $MODULE_DIR/Catppuccin-mocha.tmTheme

Options:
    -y, --yes      Assume yes to every prompt (non-interactive).
    -s, --symlink  Symlink targets to repo files (default).
    --copy         Copy files instead of symlinking.
    --dry-run      Print planned actions without changing anything.
    help, -h       Show this guidance.
EOF
}

parse_common_args "$@"
deploy_file "$MODULE_DIR/theme.toml" "$DST_DIR/theme.toml" "theme.toml"
deploy_file "$MODULE_DIR/Catppuccin-mocha.tmTheme" "$DST_DIR/Catppuccin-mocha.tmTheme" "Catppuccin-mocha.tmTheme"
