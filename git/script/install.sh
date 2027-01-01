#!/usr/bin/env bash
# Deploy global gitignore to ${XDG_CONFIG_HOME:-$HOME/.config}/git/ignore.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODULE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
REPO_ROOT="$(cd "$MODULE_DIR/.." && pwd)"

INSTALL_TAG="git-install"
# shellcheck source=../../scripts/lib.sh
source "$REPO_ROOT/scripts/lib.sh"

SRC_IGNORE="$MODULE_DIR/gitignore"
DST_IGNORE="${XDG_CONFIG_HOME:-$HOME/.config}/git/ignore"

show_help() {
    cat <<EOF
Usage: $0 [-y|--yes] [-s|--symlink] [--copy] [--dry-run] [help|-h|--help]

Deploy global gitignore to Git's XDG default path:
  $DST_IGNORE -> $SRC_IGNORE

Options:
    -y, --yes      Assume yes to every prompt (non-interactive).
    -s, --symlink  Symlink target to repo file (default).
    --copy         Copy file instead of symlinking.
    --dry-run      Print planned actions without changing anything.
    help, -h       Show this guidance.
EOF
}

parse_common_args "$@"
deploy_file "$SRC_IGNORE" "$DST_IGNORE" "global gitignore"

if command -v git >/dev/null 2>&1; then
    existing="$(git config --global --get core.excludesFile || true)"
    if [ -n "$existing" ] && [ "$existing" != "$DST_IGNORE" ]; then
        warn "git core.excludesFile is currently set to '$existing', which overrides $DST_IGNORE."
        warn "Unset it with 'git config --global --unset core.excludesFile' to use the XDG default."
    fi
fi
