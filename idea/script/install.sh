#!/usr/bin/env bash
# Deploy idea/ideavimrc to ~/.ideavimrc.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODULE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
REPO_ROOT="$(cd "$MODULE_DIR/.." && pwd)"

INSTALL_TAG="idea-install"
# shellcheck source=../../scripts/lib.sh
source "$REPO_ROOT/scripts/lib.sh"

SRC_RC="$MODULE_DIR/ideavimrc"
DST_RC="$HOME/.ideavimrc"

show_help() {
    cat <<EOF
Usage: $0 [-y|--yes] [-s|--symlink] [--copy] [--dry-run] [help|-h|--help]

Deploy IdeaVim configuration:
  $DST_RC -> $SRC_RC

Options:
    -y, --yes      Assume yes to every prompt (non-interactive).
    -s, --symlink  Symlink target to repo file (default).
    --copy         Copy file instead of symlinking.
    --dry-run      Print planned actions without changing anything.
    help, -h       Show this guidance.
EOF
}

parse_common_args "$@"
deploy_file "$SRC_RC" "$DST_RC" ".ideavimrc"
