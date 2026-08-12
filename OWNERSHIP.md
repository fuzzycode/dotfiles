# Dotfiles Ownership

This repository is the active chezmoi source state for the dotfiles setup.

## Repository Roles

- `~/.local/share/chezmoi` is authoritative for files listed by `chezmoi managed`.
- `~/Workspace/dotfiles` is the legacy Dotbot repository. It is reference material only until individual files are reviewed and migrated.
- The public `fuzzycode/dotfiles` repository must not contain work-specific configuration or sensitive machine details.
- `~/.config/chezmoi/chezmoi.toml` is machine-local configuration and must not be committed to either repository.
- The machine profile is stored in local chezmoi data as `profile = "personal"` or `profile = "work"`.
- `CONFIGURATION-LAYERS.md` is the authoritative contract for the private work and machine-local overlays.
- `AI-CONFIG-MIGRATION.md` is the authoritative checklist for moving user-owned AI configuration from `~/.copilot` to local OpenCode configuration.
- The public baseline owns portable OpenCode defaults under `~/.config/opencode/opencode.json` and `~/.config/opencode/tui.json`, plus the install policy for repository-backed skills in `home/.chezmoidata/skills.yaml`; `npx skills` owns the installed skill contents, while local/work-specific skills remain unmanaged.
- Home-directory state migration is tracked in `MIGRATION-INVENTORY.md`; generated state and tool caches must not be moved or managed generically without tool-specific validation.

## Change Rules

- Do not edit a destination file directly when it is managed by chezmoi.
- Do not remove legacy symlinks or repositories until their replacements have been tested on a clean machine.
- Do not migrate uncommitted changes from the legacy repository automatically. Review them separately before migration.
- Do not add work-specific configuration to this public repository, even if it appears harmless or is encrypted, unless its filenames and metadata are also approved for public disclosure.
- Prefer a separate private work repository or local-only configuration for employer-specific files.
- Do not add overlay directories to chezmoi or duplicate public baseline files in them; use the supported extension hooks documented in `CONFIGURATION-LAYERS.md`.

## Current Ownership Categories

### Chezmoi-managed

These are currently authoritative in the active chezmoi repository:

- `.config/enchant/**`
- `.config/fish/conf.d/fisher_path.fish`
- `.config/fish/config.fish`
- `.config/fish/fish_plugins`
- `.config/gh-dash/config.yml`
- `.config/gh/config.yml`
- `.config/ghostty/config`
- `.config/git/commit-template`
- `.config/git/config`
- `.config/git/ignore`
- `.config/opencode/opencode.json`
- `.config/opencode/tui.json`
- `.config/codebook/codebook.toml`
- `.config/yazi/theme.toml`
- `.config/gitui/**`
- `.config/helix/config.toml`
- `.config/helix/languages.toml`
- `.config/herdr/**`
- `.config/tuicr/**`
- `.npmrc`
- `.config/glow/glow.yml`
- `.config/homebrew/Brewfile`
- `.config/ripgrep/ripgreprc`
- `.config/starship.toml`
- `.zshenv`
- `.config/zsh/**`
- `.ignore`

The source files for these targets live below `home/` because `.chezmoiroot` is set to `home`.

### Chezmoi source-only or script inputs

These files are tracked by chezmoi but are not ordinary destination files:

- `home/.chezmoi.toml.tmpl`
- `home/.chezmoiignore`
- `home/.chezmoiexternal.toml`
- `home/.chezmoiscripts/**`
- `home/.chezmoidata/plugins.yaml`
- `home/.chezmoidata/skills.yaml`
- `home/.chezmoitemplates/**`
- `home/private_dot_config/vscode/**`
- `home/workspace/.keep`

The VS Code files are source inputs for platform-specific copy scripts and are intentionally excluded from ordinary target application by `.chezmoiignore`. This arrangement still needs validation before it is considered complete.

### External repositories

`home/.chezmoiexternal.toml` declares two active Git repositories:

- `~/.config/emacs` -> `https://github.com/doomemacs/doomemacs.git`
- `~/.config/doom` -> `git@github.com:fuzzycode/doom.d.git`

Chezmoi owns the declarations and target locations. Each external directory remains an independent Git repository whose files, commits, branches, and uncommitted changes are owned by that repository. Edit and commit those repositories from their own directories, not from this chezmoi repository.

The `~/.config/doom` checkout currently contains intentional uncommitted work. Do not reset, clean, refresh, or overwrite it as part of chezmoi maintenance; review and commit those changes in the external repository when ready.

Before running `chezmoi apply` or refreshing externals, inspect both external repositories with `git status`. Do not refresh or overwrite a dirty external checkout without reviewing its changes first.

### Legacy reference material and retired copies

The following remain in `~/Workspace/dotfiles` as reference material. Entries
marked retired are no longer active and must not be migrated back into the
managed setup:

- `aliases`
- `antigen` and `antigenrc` (retired from the active setup; legacy submodule remains for later cleanup)
- `ctags` (retired; LSP tooling is preferred)
- `doom.d` (legacy submodule representation; active checkout is managed externally at `~/.config/doom`)
- `fish/config.fish`, `fish/fish_plugins`, `fish/fzf.fish`, and `fish/conf.d/fisher_path.fish` (retired legacy copies replaced by chezmoi)
- `fish/fish_variables` (retired generated state; not managed)
- `fish/functions/{take,backup}.fish` (retired unused helpers; not managed)
- `zsh/zprofile`, `zsh/zshenv`, and `zsh/zshrc` (retired legacy copies replaced by chezmoi; Antigen and NVM are retired)
- `git/**`
- `globalrc` (retired; GNU Global is not used)
- `nvim/**` and `nvim-vanilla/**` (retired experiment; do not migrate into chezmoi)
- `ripgreprc`
- `starship.toml`
- `tmux.conf` (retired; tmux is not used)
- Dotbot bootstrap files and metadata

The legacy repository currently has uncommitted changes. Its working tree must be reviewed before any of these files are migrated.

### Existing or supported local-only targets

These are either present on the current macOS machine or are supported
unmanaged overlay locations:

- `~/.config/fish/local.fish`
- `~/.config/dotfiles-work/**` (private manually managed work overlay)
- `~/.config/dotfiles-local/**` (machine-local overlay)
- `~/.zprofile.local`
- `~/.zshenv.local`
- `~/.zshrc.local`

The local files may contain machine-specific configuration. Review them before
deciding whether they belong in a private repository, a chezmoi template input,
or remain local-only.

## Migration Status Vocabulary

Use these statuses in future inventory updates:

- `managed`: authoritative in chezmoi and validated
- `source-only`: tracked by chezmoi as an input, not installed directly
- `legacy`: still supplied by the old repository or symlinks
- `local-only`: exists on a machine but is intentionally not versioned
- `candidate`: reviewed as a possible migration, but not yet moved
- `retire`: obsolete after a replacement is validated
- `blocked`: requires a decision about privacy, platform, or ownership
