# Copilot Instructions

If an instruction seems unintuitive or likely wrong, ask for clarification before proceeding.

## Architecture

This is a **chezmoi**-managed dotfiles repository. The chezmoi source root is remapped to `home/` via `.chezmoiroot`, so all managed files live under `home/`, not the repo root.

The target environments are **macOS (Darwin)** and native **Windows**, with **Fish** as the primary shell. Zsh config exists for Unix-like systems but is minimal.

### Chezmoi File Naming

Chezmoi encodes file attributes through naming prefixes and suffixes:

- `dot_` → `.` in the target path (e.g., `dot_ignore` → `~/.ignore`)
- `private_` → restrictive permissions (e.g., `private_dot_config/` → `~/.config/`)
- `executable_` → sets the execute bit
- `empty_` → ensures the file exists, even if empty
- `.tmpl` suffix → Go template, rendered by chezmoi before applying

Scripts use `run_once_before`, `run_onchange_after`, or `run_after` prefixes; the numeric component controls execution order.

### Template Variables

Available in `.tmpl` files via Go template syntax:

- `.profile` (string) — machine profile, currently `personal` or `work`
- `.name`, `.email` — user identity
- `.git_name`, `.git_email`, `.github_user` — git/GitHub identity
- `.xdgCacheDir`, `.xdgConfigDir`, `.xdgDataDir`, `.xdgStateDir` — XDG base directories
- `.chezmoi.os` — OS detection (`darwin`, `windows`, `linux`)
- `.chezmoi.homeDir` — home directory

Shared shell configuration must not assume macOS paths or tools. Platform-specific paths and tools should be guarded with `.chezmoi.os` or runtime checks such as Fish `type -q`.

### Platform-Specific Scripts

Scripts in `home/.chezmoiscripts/` are organized by platform:

- `common/` — runs on all platforms
- `darwin/` — macOS only
- `windows/` — Windows-only PowerShell scripts

## Conventions

### Code Style

Per `.editorconfig`:

- LF line endings, always end files with a newline
- **Templates (`.tmpl`) and Fish (`.fish`)**: 4-space indent
- **YAML**: 2-space indent

### Adding New Tool Configs

Place config files under `home/private_dot_config/<toolname>/` using appropriate chezmoi prefixes. Use the `.tmpl` suffix only when the file needs template variables or conditional logic. Prefer XDG Base Directory standard paths (`XDG_CONFIG_HOME`, `XDG_DATA_HOME`, etc.) when configuring tools.

### VS Code Config

VS Code config is managed via chezmoi with a **copy script**, not directly. The source of truth is:

- `home/private_dot_config/vscode/settings.json.tmpl`
- `home/private_dot_config/vscode/keybindings.jsonc`
- `home/private_dot_config/vscode/mcp.json`

**Always edit these source files**, never the active VS Code location (`~/Library/Application Support/Code/User/` on macOS, `%APPDATA%/Code/User/` on Windows). A `run_onchange` script copies files to the platform-specific location when `chezmoi apply` runs.

### Applying Changes

After making changes to chezmoi source files, run `chezmoi apply` to apply them to the target system.

### Configuration Layers

The public repository owns the common baseline and its optional loading hooks.
When the local chezmoi profile is `work`, the baseline loads the manually
managed private overlay at `~/.config/dotfiles-work`. It then loads the
machine-local overlay at `~/.config/dotfiles-local`, followed by the existing
legacy local hooks. Do not add private work or machine-local files to this
public repository, and do not make the overlay directories competing chezmoi
targets. `CONFIGURATION-LAYERS.md` is the authoritative guide for overlay
ownership, supported paths, portability, security, setup, and validation.

When changing an overlay, keep its hook ordinary and idempotent, use guarded
commands and portable paths, and do not assume arbitrary files are loaded.
Validate Fish with `fish --no-execute`, Zsh with `zsh -n`, and Git with
`git config --file <path> --list`. Commit work changes in the private work
repository; machine-local changes remain uncommitted. The public baseline owns
only portable OpenCode defaults under `~/.config/opencode`; keep local paths,
permissions, instructions, agents, commands, skills, plugins, and runtime state
outside chezmoi. Follow the OpenCode section of `CONFIGURATION-LAYERS.md` and
validate local changes with `opencode debug config`.

Migration of user-owned GitHub Copilot configuration is tracked in
`AI-CONFIG-MIGRATION.md`. Migrate one item at a time from `~/.copilot`; do not
copy runtime databases, logs, caches, installation packages, credentials, or
managed Copilot state into OpenCode.

### Homebrew Packages

The Brewfile at `home/private_dot_config/homebrew/Brewfile.tmpl` is a template. Packages only needed on personal machines must be wrapped in `{{ if eq .profile "personal" }}...{{ end }}`.

### External Repos

Managed via `home/.chezmoiexternal.toml` as `type = "git-repo"` entries. Currently manages Doom Emacs and its personal config. The external directories are independent Git repositories: inspect their status before applying or refreshing chezmoi, and commit their changes in the external repository rather than here.

### Security

**Never commit sensitive data** — no passwords, tokens, API keys, private keys, or secrets of any kind. This is a public dotfiles repository. Always audit every change before committing to ensure nothing sensitive is included. Use chezmoi's template variables or external secret managers for any values that must remain private.
