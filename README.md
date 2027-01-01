# dotfiles

Personal cross-platform dotfiles, tool configurations, and project templates.

## Quick Start

```bash
./install.sh --list                     # list all modules and targets
./install.sh --dry-run -y git vim tmux  # preview changes for selected modules
./install.sh -y --all                   # symlink all core dotfile modules
./install.sh -y --copy wezterm yazi     # copy instead of symlinking
```

Every module installer supports `--dry-run` and `-y`/`--yes`, and automatically
backs up any existing non-symlink target to `<file>.bak-<timestamp>` before
replacing it.

## Modules

### Core Dotfiles (`./install.sh --all`)

| Module | Target Path | Notes |
| --- | --- | --- |
| [`git/`](git/) | `${XDG_CONFIG_HOME:-~/.config}/git/ignore` | Global `.gitignore` (OS, editors, LSP/tags, C/C++, Python) |
| [`vim/`](vim/) | `~/.vimrc` | Works standalone or with Vundle + YCM |
| [`idea/`](idea/) | `~/.ideavimrc` | JetBrains IdeaVim bindings & emulated plugins |
| [`tmux/`](tmux/) | `~/.tmux.conf` | Vi copy mode, TPM plugins + fallback, Claude badge ([README](tmux/README.md)) |
| [`wezterm/`](wezterm/) | `~/.wezterm.lua` | Cross-platform (Linux/macOS/Windows), Kitty keyboard protocol |
| [`yazi/`](yazi/) | `${XDG_CONFIG_HOME:-~/.config}/yazi/` | Catppuccin Mocha theme (`theme.toml` + `tmTheme`, Yazi 0.3.x) |
| [`vscode/`](vscode/) | `<Code User dir>/{settings,keybindings}.json` | VS Code + VSCodeVim settings & keybindings (`VSCODE_USER_DIR` override) |

### Mature / Specialized Modules (opt-in)

These modules are ported from standalone configurations and manage their own
workflows:

| Module | Entrypoint | Notes |
| --- | --- | --- |
| [`agent/agy/`](agent/agy/) | `./agent/agy/script/install.sh` | Antigravity CLI config & settings ([README](agent/agy/README.md)) |
| [`herdr/`](herdr/) | `./herdr/script/install.sh` | Herdr TUI config, bash activity hook, systemd monitor |
| [`nvim/`](nvim/) | `nvim/script/requirements.sh` | Full Lua Neovim setup ([README](nvim/README.md)) |

### Manual & Project Templates

| Path | Usage |
| --- | --- |
| [`mobaxterm/`](mobaxterm/) | Import `mobaxterm/onedark.mxtcolors` in MobaXterm terminal color settings |
| [`templates/cpp-clang/`](templates/cpp-clang/) | C++ / Clangd / Clang-Format / Clang-Tidy / VS Code template:<br>`./templates/cpp-clang/script/apply.sh <target-project-dir> [--dry-run]` |
