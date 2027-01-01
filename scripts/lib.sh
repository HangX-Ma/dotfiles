#!/usr/bin/env bash
# Shared helper library for dotfiles module installers.
# Sourced by <module>/script/install.sh and templates/*/script/apply.sh.

RED="\033[31m"
GREEN="\033[32m"
YELLOW="\033[33m"
BLUE="\033[34m"
CYAN="\033[36m"
RESET="\033[0m"

INSTALL_TAG="${INSTALL_TAG:-dotfiles}"
ASSUME_YES=0
DRY_RUN=0
COPY_MODE=0

log()  { printf "%b[%s]%b %s\n" "$BLUE"   "$INSTALL_TAG" "$RESET" "$*"; }
warn() { printf "%b[%s]%b %s\n" "$YELLOW" "$INSTALL_TAG" "$RESET" "$*" >&2; }
ok()   { printf "%b[%s]%b %s\n" "$GREEN"  "$INSTALL_TAG" "$RESET" "$*"; }
err()  { printf "%b[%s]%b %s\n" "$RED"    "$INSTALL_TAG" "$RESET" "$*" >&2; }
step() { printf "\n%b==> %s%b\n" "$CYAN"  "$*" "$RESET"; }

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

parse_common_args() {
    for arg in "$@"; do
        case "$arg" in
            -y|--yes)     ASSUME_YES=1 ;;
            --dry-run)    DRY_RUN=1 ;;
            -s|--symlink) COPY_MODE=0 ;;
            --copy)       COPY_MODE=1 ;;
            help|-h|--help) show_help; exit 0 ;;
            *) err "unknown argument: $arg"; show_help; exit 2 ;;
        esac
    done
}

deploy_file() {
    local src="$1"
    local dst="$2"
    local label="${3:-$(basename "$dst")}"

    if [ ! -e "$src" ]; then
        err "source not found: $src"
        return 1
    fi

    if [ "$COPY_MODE" -eq 1 ]; then
        step "Copy $label ($src -> $dst)"
        if [ -e "$dst" ] && [ ! -L "$dst" ] && cmp -s "$src" "$dst" 2>/dev/null; then
            ok "$dst already matches $src — nothing to do."
            return 0
        fi
        if [ -e "$dst" ] || [ -L "$dst" ]; then
            local backup="${dst}.bak-$(date +%Y%m%d-%H%M%S)"
            if confirm "$dst already exists. Back up to $(basename "$backup") and copy?"; then
                run mv "$dst" "$backup"
            else
                warn "Skipped $dst."
                return 0
            fi
        else
            if ! confirm "Copy $src -> $dst?"; then
                warn "Skipped $dst."
                return 0
            fi
        fi
        run mkdir -p "$(dirname "$dst")"
        run cp "$src" "$dst"
        ok "Copied $src -> $dst"
    else
        step "Symlink $label ($dst -> $src)"
        if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
            ok "$dst already symlinks to $src — nothing to do."
            return 0
        fi
        if [ -e "$dst" ] && [ ! -L "$dst" ]; then
            local backup="${dst}.bak-$(date +%Y%m%d-%H%M%S)"
            if confirm "$dst exists and is not a symlink. Back up to $(basename "$backup") and replace?"; then
                run mv "$dst" "$backup"
            else
                warn "Skipped $dst."
                return 0
            fi
        elif [ -L "$dst" ]; then
            if ! confirm "$dst symlinks to $(readlink "$dst"). Replace with $src?"; then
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
    fi
}
