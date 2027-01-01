#!/usr/bin/env bash
# Deploy vim/vimrc to ~/.vimrc.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODULE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
REPO_ROOT="$(cd "$MODULE_DIR/.." && pwd)"

INSTALL_TAG="vim-install"
# shellcheck source=../../scripts/lib.sh
source "$REPO_ROOT/scripts/lib.sh"

SRC_VIMRC="$MODULE_DIR/vimrc"
DST_VIMRC="$HOME/.vimrc"

show_help() {
    cat <<EOF
Usage: $0 [-y|--yes] [-s|--symlink] [--copy] [--dry-run] [help|-h|--help]

Deploy vim configuration:
  $DST_VIMRC -> $SRC_VIMRC

Options:
    -y, --yes      Assume yes to every prompt (non-interactive).
    -s, --symlink  Symlink target to repo file (default).
    --copy         Copy file instead of symlinking.
    --dry-run      Print planned actions without changing anything.
    help, -h       Show this guidance.
EOF
}

parse_common_args "$@"
deploy_file "$SRC_VIMRC" "$DST_VIMRC" ".vimrc"
