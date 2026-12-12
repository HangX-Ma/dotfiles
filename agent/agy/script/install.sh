#!/usr/bin/env bash
#
# Install/link the repo's agy (Antigravity CLI) settings and global config.
#
#   ./script/install.sh             # interactive: confirm before each step
#   ./script/install.sh -y          # non-interactive: assume yes
#   ./script/install.sh --dry-run   # print what would happen, change nothing
#   ./script/install.sh help        # show usage
#
# Steps performed (each is idempotent):
#   1. Symlink ~/.gemini/config -> <repo>/agent/agy/config
#      Any existing non-symlink directory/file is backed up to
#      ~/.gemini/config.bak-<timestamp> before it is replaced.
#   2. Symlink ~/.gemini/antigravity-cli/settings.json -> <repo>/agent/agy/settings.json
#      Any existing regular file is backed up to
#      ~/.gemini/antigravity-cli/settings.json.bak-<timestamp> before it is replaced.

set -euo pipefail

# ---------- output helpers ----------
RED="\033[31m"
GREEN="\033[32m"
YELLOW="\033[33m"
BLUE="\033[34m"
CYAN="\033[36m"
RESET="\033[0m"

log()  { printf "%b[agy-install]%b %s\n" "$BLUE"   "$RESET" "$*"; }
warn() { printf "%b[agy-install]%b %s\n" "$YELLOW" "$RESET" "$*" >&2; }
ok()   { printf "%b[agy-install]%b %s\n" "$GREEN"  "$RESET" "$*"; }
err()  { printf "%b[agy-install]%b %s\n" "$RED"    "$RESET" "$*" >&2; }
step() { printf "\n%b==> %s%b\n"        "$CYAN"   "$*"     "$RESET"; }

# ---------- locate inputs ----------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AGY_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

SRC_CONFIG_DIR="$AGY_DIR/config"
SRC_SETTINGS="$AGY_DIR/settings.json"

GEMINI_HOME="${GEMINI_HOME:-$HOME/.gemini}"
DST_CONFIG_DIR="$GEMINI_HOME/config"
DST_CLI_DIR="$GEMINI_HOME/antigravity-cli"
DST_SETTINGS="$DST_CLI_DIR/settings.json"

ASSUME_YES=0
DRY_RUN=0

# ---------- arg parsing ----------
show_help() {
    cat <<EOF
Usage: $0 [-y|--yes] [--dry-run] [help|-h|--help]

Symlink local agy configuration to this dotfiles directory:
  ~/.gemini/config                       -> $SRC_CONFIG_DIR
  ~/.gemini/antigravity-cli/settings.json -> $SRC_SETTINGS

Options:
    -y, --yes      Assume yes to every prompt (non-interactive).
    --dry-run      Print the actions that would be taken; change nothing.
    help, -h       Show this guidance.
EOF
}

for arg in "$@"; do
    case "$arg" in
        -y|--yes) ASSUME_YES=1 ;;
        --dry-run) DRY_RUN=1 ;;
        help|-h|--help) show_help; exit 0 ;;
        *) err "unknown argument: $arg"; show_help; exit 2 ;;
    esac
done

confirm() {
    local q="$1"
    if [ "$ASSUME_YES" -eq 1 ]; then return 0; fi
    local reply
    printf "%b%s%b [y/N] " "$YELLOW" "$q" "$RESET"
    read -r reply || reply=""
    case "$reply" in y|Y|yes|YES) return 0 ;; *) return 1 ;; esac
}

run() {
    log "\$ $*"
    if [ "$DRY_RUN" -eq 0 ]; then "$@"; fi
}

link_target() {
    local src="$1"
    local dst="$2"
    local label="$3"

    step "Symlink $label ($dst -> $src)"
    if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
        ok "$dst already symlinks to $src — nothing to do."
        return 0
    fi

    if [ -e "$dst" ] && [ ! -L "$dst" ]; then
        local backup
        backup="${dst}.bak-$(date +%Y%m%d-%H%M%S)"
        if confirm "$dst exists and is not a symlink. Back up to $backup and replace?"; then
            run mv "$dst" "$backup"
        else
            warn "Skipped $dst."
            return 0
        fi
    elif [ -L "$dst" ]; then
        if ! confirm "$dst is a symlink to $(readlink "$dst"). Replace with $src?"; then
            warn "Skipped $dst."
            return 0
        fi
    else
        if ! confirm "Create symlink $dst -> $src?"; then
            warn "Skipped $dst."
            return 0
        fi
    fi

    run mkdir -p "$(dirname "$dst")"
    run ln -sfn "$src" "$dst"
    ok "Linked $dst -> $src"
}

# ---------- preflight ----------
if [ ! -d "$SRC_CONFIG_DIR" ]; then
    err "config directory not found at $SRC_CONFIG_DIR"
    exit 1
fi

if [ ! -f "$SRC_SETTINGS" ]; then
    err "settings.json not found at $SRC_SETTINGS"
    exit 1
fi

# ---------- link ----------
link_target "$SRC_CONFIG_DIR" "$DST_CONFIG_DIR" "global config"
link_target "$SRC_SETTINGS" "$DST_SETTINGS" "CLI settings"
