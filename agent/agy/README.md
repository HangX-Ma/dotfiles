# agy (Antigravity CLI)

Dotfiles-managed configuration and global customizations for `agy`.

## Layout

- `config/` — Global customization directory symlinked to `~/.gemini/config` (skills, rules, plugins, MCP config, etc.).
- `settings.json` — CLI settings symlinked to `~/.gemini/antigravity-cli/settings.json`.
- `script/install.sh` — Idempotent installer that backs up any existing non-symlink local config and creates the symlinks.

## Usage

```bash
./agent/agy/script/install.sh --dry-run   # preview changes
./agent/agy/script/install.sh -y          # back up existing and create symlinks
```
