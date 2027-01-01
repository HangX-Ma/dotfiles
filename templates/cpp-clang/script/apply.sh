#!/usr/bin/env bash
# Copy the C++ / Clang / VS Code project template into a target project directory.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
REPO_ROOT="$(cd "$TEMPLATE_DIR/../.." && pwd)"

INSTALL_TAG="cpp-clang-apply"
# shellcheck source=../../../scripts/lib.sh
source "$REPO_ROOT/scripts/lib.sh"

# Templates are always copied into project repos (never symlinked back to dotfiles).
COPY_MODE=1
TARGET_DIR=""

show_help() {
    cat <<EOF
Usage: $0 <target-project-dir> [-y|--yes] [--dry-run] [help|-h|--help]

Copy the C++ / Clang / VS Code template files into <target-project-dir>:
  .clangd, .clang-format, .clang-tidy
  .vscode/settings.json, .vscode/tasks.json, .vscode/launch.json

Existing differing files in <target-project-dir> are backed up before replacing.

Options:
    -y, --yes      Assume yes to every prompt (non-interactive).
    --dry-run      Print planned actions without changing anything.
    help, -h       Show this guidance.
EOF
}

for arg in "$@"; do
    case "$arg" in
        -y|--yes)       ASSUME_YES=1 ;;
        --dry-run)      DRY_RUN=1 ;;
        help|-h|--help) show_help; exit 0 ;;
        -*)             err "unknown option: $arg"; show_help; exit 2 ;;
        *)
            if [ -z "$TARGET_DIR" ]; then
                TARGET_DIR="$arg"
            else
                err "unexpected extra argument: $arg"
                show_help
                exit 2
            fi
            ;;
    esac
done

if [ -z "$TARGET_DIR" ]; then
    err "missing <target-project-dir>"
    show_help
    exit 2
fi

FILES=(
    ".clangd"
    ".clang-format"
    ".clang-tidy"
    ".vscode/settings.json"
    ".vscode/tasks.json"
    ".vscode/launch.json"
)

for rel in "${FILES[@]}"; do
    deploy_file "$TEMPLATE_DIR/$rel" "$TARGET_DIR/$rel" "$rel"
done
