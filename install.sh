#!/usr/bin/env bash
# Unified entrypoint for installing dotfiles modules.
#
#   ./install.sh --list                       # list available modules
#   ./install.sh --dry-run git vim tmux       # preview selected modules
#   ./install.sh -y --all                     # install all core modules
#   ./install.sh -y --copy wezterm yazi       # copy instead of symlinking

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_TAG="dotfiles"
# shellcheck source=scripts/lib.sh
source "$REPO_ROOT/scripts/lib.sh"

CORE_MODULES=(git vim idea tmux wezterm yazi vscode)
RUN_ALL=0
MODULES=()

show_help() {
    cat <<EOF
Usage: $0 [options] <module>...
       $0 [options] --all
       $0 --list

Options:
    --list          List available modules and their install scripts.
    --all           Install all core dotfile modules (${CORE_MODULES[*]}).
    -y, --yes       Assume yes to every prompt (non-interactive).
    -s, --symlink   Symlink configs where supported (default).
    --copy          Copy configs instead of symlinking (where supported).
    --dry-run       Print planned actions without changing anything.
    help, -h        Show this guidance.

Examples:
    $0 --list
    $0 --dry-run -y git vim tmux
    $0 -y --all
    $0 --dry-run -y agent/agy
EOF
}

list_modules() {
    cat <<EOF
Core modules (included in --all):
  git          Global gitignore       -> \${XDG_CONFIG_HOME:-~/.config}/git/ignore
  vim          Vim config             -> ~/.vimrc
  idea         IdeaVim config         -> ~/.ideavimrc
  tmux         tmux + TPM plugins     -> ~/.tmux.conf
  wezterm      WezTerm config         -> ~/.wezterm.lua
  yazi         Yazi Catppuccin theme  -> \${XDG_CONFIG_HOME:-~/.config}/yazi/
  vscode       VS Code + Vim bindings -> <Code User dir>/{settings,keybindings}.json

Mature / specialized modules (run explicitly by name or via their own README):
  agent/agy    Antigravity CLI config -> ~/.gemini/{config,antigravity-cli/settings.json}
  herdr        Herdr TUI + hooks      -> \${XDG_CONFIG_HOME:-~/.config}/herdr/config.toml
  nvim         Neovim config          -> see nvim/README.md (nvim/script/requirements.sh)

Manual / project templates:
  mobaxterm    MobaXterm OneDark colors -> import mobaxterm/onedark.mxtcolors in MobaXterm
  templates/cpp-clang -> ./templates/cpp-clang/script/apply.sh <target-project-dir>
EOF
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        --list)        list_modules; exit 0 ;;
        --all)         RUN_ALL=1 ;;
        -y|--yes)      ASSUME_YES=1 ;;
        -s|--symlink)  COPY_MODE=0 ;;
        --copy)        COPY_MODE=1 ;;
        --dry-run)     DRY_RUN=1 ;;
        help|-h|--help) show_help; exit 0 ;;
        -*)            err "unknown option: $1"; show_help; exit 2 ;;
        *)             MODULES+=("$1") ;;
    esac
    shift
done

if [ "$RUN_ALL" -eq 1 ]; then
    MODULES=("${CORE_MODULES[@]}")
fi

if [ "${#MODULES[@]}" -eq 0 ]; then
    show_help
    exit 0
fi

run_module() {
    local mod="$1"
    local args=()

    case "$mod" in
        git|vim|idea|wezterm|yazi|vscode)
            [ "$ASSUME_YES" -eq 1 ] && args+=("-y")
            [ "$DRY_RUN" -eq 1 ]    && args+=("--dry-run")
            if [ "$COPY_MODE" -eq 1 ]; then args+=("--copy"); else args+=("--symlink"); fi
            step "Module: $mod"
            "$REPO_ROOT/$mod/script/install.sh" "${args[@]}"
            ;;
        tmux)
            [ "$ASSUME_YES" -eq 1 ] && args+=("-y")
            [ "$DRY_RUN" -eq 1 ]    && args+=("--dry-run")
            # tmux/script/install.sh copies by default and uses --symlink for symlinks.
            [ "$COPY_MODE" -eq 0 ]  && args+=("--symlink")
            step "Module: tmux"
            "$REPO_ROOT/tmux/script/install.sh" "${args[@]}"
            ;;
        agent/agy|agy)
            [ "$ASSUME_YES" -eq 1 ] && args+=("-y")
            [ "$DRY_RUN" -eq 1 ]    && args+=("--dry-run")
            step "Module: agent/agy"
            "$REPO_ROOT/agent/agy/script/install.sh" "${args[@]}"
            ;;
        herdr)
            [ "$DRY_RUN" -eq 1 ]    && args+=("--dry-run")
            [ "$COPY_MODE" -eq 1 ]  && args+=("--copy")
            step "Module: herdr"
            "$REPO_ROOT/herdr/script/install.sh" "${args[@]}"
            ;;
        nvim)
            warn "nvim uses its own setup workflow — see $REPO_ROOT/nvim/README.md"
            ;;
        mobaxterm)
            warn "mobaxterm is a Windows GUI theme — import $REPO_ROOT/mobaxterm/onedark.mxtcolors in MobaXterm."
            ;;
        *)
            err "unknown module: $mod (run '$0 --list' to see available modules)"
            return 2
            ;;
    esac
}

for mod in "${MODULES[@]}"; do
    run_module "$mod"
done

step "All requested modules finished"
