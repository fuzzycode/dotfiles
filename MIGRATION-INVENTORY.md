# Dotfiles Migration Inventory

This inventory records the initial ownership review. It is deliberately conservative: an item is not considered migrated merely because a similar file exists in the chezmoi repository.

## Summary

| Area | Current owner | Status | Next action |
| --- | --- | --- | --- |
| Fish configuration | Chezmoi, with legacy changes still present | `blocked` | Compare current destination and legacy files before consolidating; platform-aware paths are now rendered |
| Zsh configuration | Chezmoi for base files; local files remain unmanaged | `blocked` | Review local fragments; Zsh is omitted on native Windows |
| Git configuration | Chezmoi for `.config/git`; legacy `~/.gitconfig` is absent | `managed` | Validate generated config and local include strategy |
| Tmux configuration | Chezmoi | `managed` | Validate against legacy changes before cleanup |
| Starship | Chezmoi | `managed` | Check platform-specific behavior |
| VS Code | Chezmoi source-only plus platform scripts | `source-only` | Validate ignored-source and copy workflow |
| Homebrew | Chezmoi on macOS only | `managed` | Confirm profile and platform boundaries |
| Doom Emacs | Chezmoi external Git repository | `managed` | Confirm ownership of external personal configuration |
| Antigen | Legacy symlink and submodule | `legacy` | Decide whether Zsh still uses it |
| Neovim | Legacy repository only | `candidate` | Decide whether to migrate or retire |
| Git helper scripts | Legacy repository only | `candidate` | Review for migration into chezmoi |
| Work configuration | No explicit owner | `blocked` | Create private work-repository or local-only policy |

## Chezmoi-Managed Targets

| Destination | Source | Status | Notes |
| --- | --- | --- | --- |
| `~/.config/enchant/**` | `home/private_dot_config/enchant/**` | `managed` | Dictionary files are tracked as configuration data |
| `~/.config/fish/conf.d/fisher_path.fish` | `home/private_dot_config/fish/conf.d/fisher_path.fish` | `managed` | Common Fish support file |
| `~/.config/fish/config.fish` | `home/private_dot_config/fish/executable_config.fish.tmpl` | `blocked` | Platform-aware paths and optional-tool guards are now rendered; compare current destination and legacy file |
| `~/.config/fish/fish_plugins` | `home/private_dot_config/fish/fish_plugins` | `blocked` | Legacy file has uncommitted changes |
| `~/.config/fish/fzf.fish` | `home/private_dot_config/fish/executable_fzf.fish` | `managed` | Verify generated target and platform dependencies |
| `~/.config/gh/config.yml` | `home/private_dot_config/gh/config.yml` | `managed` | No obvious sensitive data found during initial review |
| `~/.config/gh-dash/config.yml` | `home/private_dot_config/gh-dash/config.yml` | `managed` | No obvious sensitive data found during initial review |
| `~/.config/ghostty/config` | `home/private_dot_config/ghostty/config.tmpl` | `managed` | Fish command and macOS-only settings are rendered conditionally |
| `~/.config/git/config` | `home/private_dot_config/git/config.tmpl` | `blocked` | Depends on local data and includes `~/.gitconfig.local` |
| `~/.config/git/commit-template` | `home/private_dot_config/git/commit-template` | `managed` | Validate generated path |
| `~/.config/git/ignore` | `home/private_dot_config/git/ignore` | `managed` | Validate generated path |
| `~/.config/glow/glow.yml` | `home/private_dot_config/glow/glow.yml` | `managed` | Platform-neutral at initial review |
| `~/.config/homebrew/Brewfile` | `home/private_dot_config/homebrew/Brewfile.tmpl` | `managed` | Ignored on Windows; profile-dependent contents |
| `~/.config/ripgrep/ripgreprc` | `home/private_dot_config/ripgrep/ripgreprc` | `managed` | Validate environment variable setup |
| `~/.config/starship.toml` | `home/private_dot_config/starship.toml` | `managed` | Contains Windows-related timeout comment only |
| `~/.config/zsh/**` | `home/private_dot_config/zsh/**` | `blocked` | Omitted on native Windows; local fragments and remaining legacy dependencies still need review |
| `~/.ignore` | `home/dot_ignore` | `managed` | Validate target ownership |
| `~/.tmux.conf` | `home/dot_tmux.conf` | `blocked` | Current destination differs from legacy repository state |

## Chezmoi Source-Only Items

| Source | Status | Notes |
| --- | --- | --- |
| `home/.chezmoi.toml.tmpl` | `managed` | Active local config has been regenerated from this template |
| `home/.chezmoiignore` | `blocked` | Globally ignores VS Code target files, Homebrew on Windows, and Zsh on native Windows |
| `home/.chezmoiexternal.toml` | `managed` | Declares Doom Emacs, Doom configuration, and TPM repositories |
| `home/.chezmoiscripts/common/**` | `managed` | Fisher update script is conditional on `fisher` being available |
| `home/.chezmoiscripts/darwin/**` | `blocked` | Brew and VS Code scripts are macOS-specific; macOS defaults script is empty |
| `home/.chezmoiscripts/windows/**` | `blocked` | Only VS Code script exists and has not been tested on native Windows |
| `home/private_dot_config/vscode/**` | `source-only` | Used by platform copy scripts; verify source access despite `.chezmoiignore` |
| `home/workspace/.keep` | `source-only` | Creates or preserves a workspace directory; ownership purpose is unclear |

## Legacy Dotbot Inventory

| Legacy path | Likely destination | Status | Next action |
| --- | --- | --- | --- |
| `aliases` | `~/.aliases` | `candidate` | Review content and whether Fish/Zsh still consume it |
| `antigen` | `~/.antigen` | `legacy` | Do not remove until Zsh migration is complete |
| `antigenrc` | `~/.antigenrc` | `candidate` | Review with Zsh configuration |
| `ctags` | `~/.ctags` | `candidate` | Review whether still used |
| `doom.d` | `~/.doom.d` or XDG Doom path | `managed` | Current chezmoi external points to a separate Git repository; reconcile ownership |
| `fish/**` | `~/.config/fish/**` | `blocked` | Legacy files have uncommitted changes; compare individually |
| `git/commit-template` | Git commit template | `managed` | Current chezmoi has an equivalent file |
| `git/gitconfig` | `~/.gitconfig` | `candidate` | Current chezmoi uses `~/.config/git/config`; decide whether to retain or replace |
| `git/gitignore` | Git global excludes | `managed` | Current chezmoi has an equivalent file |
| `git/scripts/**` | `~/.dotfiles/git/scripts/**` | `candidate` | Review scripts and replace hard-coded legacy path references |
| `globalrc` | `~/.globalrc` | `legacy` | Current symlink points to this file; review before migration |
| `ignore` | `~/.ignore` | `managed` | Current chezmoi has an equivalent file |
| `nvim/**` | Neovim config | `candidate` | Separate migration decision; legacy tree has uncommitted changes |
| `nvim-vanilla/**` | Neovim alternate config | `candidate` | Review intended target and profile/platform scope |
| `ripgreprc` | Ripgrep config | `managed` | Current chezmoi has an equivalent file |
| `starship.toml` | `~/.config/starship.toml` | `managed` | Current chezmoi has an equivalent file |
| `tmux.conf` | `~/.tmux.conf` | `blocked` | Current destination and legacy file both have changes or different ownership |
| `zsh/**` | `~/.zprofile`, `~/.zshenv`, `~/.zshrc` | `blocked` | Current chezmoi has replacements, but local fragments remain |
| `bootstrap.sh` | Package installation | `retire` candidate | Replaced conceptually by the chezmoi Brewfile workflow |
| `install`, `install.conf.yaml`, `dotbot/**` | Dotbot bootstrap | `retire` candidate | Retain until clean-machine migration is complete |
| `.gitmodules` | Legacy submodules | `retire` candidate | Replace only after external repository ownership is confirmed |

## Current Local-Only or Unmanaged Items

| Path | Current state | Status | Next action |
| --- | --- | --- | --- |
| `~/.config.local.fish` | Local Fish fragment | `local-only` | Review for private values and platform assumptions |
| `~/.zprofile.local` | Local Zsh fragment | `local-only` | Review before consolidating Zsh configuration |
| `~/.zshenv.local` | Local Zsh fragment | `local-only` | Review before consolidating Zsh configuration |
| `~/.zshrc.local` | Local Zsh fragment | `local-only` | Review before consolidating Zsh configuration |
| `~/.antigen` | Symlink to legacy submodule | `legacy` | Retire after Zsh no longer depends on it |
| `~/.globalrc` | Symlink to legacy file | `legacy` | Decide whether to migrate or retire |
| `~/.authinfo.gpg` | Local encrypted credentials file | `local-only` | Keep out of public repository; evaluate separate secret workflow only if needed |
| `~/.config/gh/hosts.yml` | Local GitHub CLI credentials | `local-only` | Keep out of repository |
| `~/.doom.local.el` | Local Doom customization | `local-only` | Review privacy and ownership before migration |
| `~/.fish_variables` or equivalent Fish state | Generated application state | `local-only` | Do not migrate unless a specific setting requires it |

## Immediate Decisions Required

These are deliberately not resolved by this inventory:

1. Is native Windows a required target, or is Windows support primarily through WSL/Git Bash?
2. Should Zsh remain supported, or is Fish the only maintained shell?
3. Should Neovim be migrated into chezmoi now, or handled as a separate project?
4. Is Doom Emacs configuration owned by the chezmoi repository or by its external Git repository?
5. Where should work-specific configuration live?
6. Which local fragments are safe to migrate and which must remain local-only?
