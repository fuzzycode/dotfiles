# Dotfiles Migration Inventory

This inventory records the initial ownership review. It is deliberately conservative: an item is not considered migrated merely because a similar file exists in the chezmoi repository.

## Summary

| Area | Current owner | Status | Next action |
| --- | --- | --- | --- |
| Fish configuration | Chezmoi | `managed` | Legacy configuration and plugin changes reviewed; generated Fish state remains local-only and stale helpers are retired |
| Zsh configuration | Chezmoi baseline with local fragments | `managed` | Zsh remains a maintained fallback; legacy plugin-manager configuration is retired and local fragments stay unmanaged |
| Git configuration | Chezmoi for `.config/git`; legacy `~/.gitconfig` is absent | `managed` | Core config is covered; review legacy helper scripts separately |
| Tmux configuration | Retired | `retire` | Tmux, TPM, and the Homebrew package are no longer used |
| Starship | Chezmoi | `managed` | Check platform-specific behavior |
| VS Code | Chezmoi source-only plus platform scripts | `managed` | Source-only copy workflow renders directly from chezmoi source; macOS validated, Windows remains to be tested |
| Homebrew | Chezmoi on macOS only | `managed` | Confirm profile and platform boundaries |
| Doom Emacs | External Git repositories | `managed` | Chezmoi owns checkout declarations and paths; `~/.config/doom` owns its contents and currently contains intentional uncommitted work |
| Antigen | Retired | `retire` | Removed from managed Zsh configuration, current home directory, and legacy repository |
| Neovim | Retired experiment | `retire` | Do not migrate into chezmoi; if revived, create a dedicated repository like Doom Emacs |
| Git helper scripts | Retired | `retire` | Removed from the legacy repository; `git-amend` was replaced by a native Git alias and remaining helpers were obsolete, destructive, or redundant |
| Work configuration | Private manually managed overlay repository | `local-only` | Baseline loads `~/.config/dotfiles-work` only for the `work` profile; checkout and updates remain manual |
| OpenCode configuration | Chezmoi baseline plus local `~/.config/opencode` content | `managed` | Portable runtime and TUI defaults are managed; instructions, permissions, extensions, and generated state remain local-only |
| Personal AI configuration | Managed OpenCode baseline plus npx-managed repository-backed skills and local `~/.config/opencode` content | `planned` | Add reusable public skills to the manifest; leave machine-local and work-specific skills, state, dependencies, and host-specific data local |
| Copilot to OpenCode migration | `~/.copilot` user configuration | `planned` | Migrate skills, instructions, settings, and permissions one item at a time; leave runtime data until Copilot is retired |
| XDG state migration | Home-directory state and tool caches | `managed` | Safe migrations are complete; remaining tool-specific state has explicit local-only retention or cleanup decisions |

## Chezmoi-Managed Targets

| Destination | Source | Status | Notes |
| --- | --- | --- | --- |
| `~/.config/enchant/**` | `home/private_dot_config/enchant/**` | `managed` | Dictionary files are tracked as configuration data |
| `~/.config/fish/conf.d/fisher_path.fish` | `home/private_dot_config/fish/conf.d/fisher_path.fish` | `managed` | Common Fish support file |
| `~/.config/fish/config.fish` | `home/private_dot_config/fish/executable_config.fish.tmpl` | `managed` | Platform-aware paths and optional-tool guards are rendered; legacy configuration deltas were reviewed |
| `~/.config/fish/fish_plugins` | `home/private_dot_config/fish/fish_plugins` | `managed` | Active plugin manifest matches chezmoi, including `catppuccin/fish` |
| `~/.config/fish/fzf.fish` | `home/private_dot_config/fish/executable_fzf.fish` | `managed` | Verify generated target and platform dependencies |
| `~/.config/gh/config.yml` | `home/private_dot_config/gh/config.yml` | `managed` | No obvious sensitive data found during initial review |
| `~/.config/gh-dash/config.yml` | `home/private_dot_config/gh-dash/config.yml` | `managed` | No obvious sensitive data found during initial review |
| `~/.config/ghostty/config` | `home/private_dot_config/ghostty/config.tmpl` | `managed` | Fish command and macOS-only settings are rendered conditionally |
| `~/.config/git/config` | `home/private_dot_config/git/config.tmpl` | `managed` | Generated config intentionally adds identity and XDG paths; local include remains unmanaged |
| `~/.config/gitui/**` | `home/private_dot_config/gitui/**` | `managed` | GitUI bindings and theme are shared configuration |
| `~/.config/helix/config.toml` | `home/private_dot_config/helix/config.toml` | `managed` | Helix editor configuration is shared configuration |
| `~/.config/helix/languages.toml` | `home/private_dot_config/helix/languages.toml` | `managed` | Requested language servers and formatters are configured; binaries come from Homebrew where available |
| `~/.config/herdr/**` | `home/private_dot_config/herdr/**` | `managed` | Herdr configuration and plugin configuration are shared; shell paths are rendered conditionally |
| `~/.npmrc` | `home/dot_npmrc.tmpl` | `managed` | Shell-independent npm fallback keeps cache and init-module under XDG paths |
| `~/.config/git/commit-template` | `home/private_dot_config/git/commit-template` | `managed` | Validate generated path |
| `~/.config/git/ignore` | `home/private_dot_config/git/ignore` | `managed` | Validate generated path |
| `~/.config/glow/glow.yml` | `home/private_dot_config/glow/glow.yml` | `managed` | Platform-neutral at initial review |
| `~/.config/homebrew/Brewfile` | `home/private_dot_config/homebrew/Brewfile.tmpl` | `managed` | Ignored on non-Darwin systems; profile-dependent contents |
| `~/.config/ripgrep/ripgreprc` | `home/private_dot_config/ripgrep/ripgreprc` | `managed` | Validate environment variable setup |
| `~/.config/starship.toml` | `home/private_dot_config/starship.toml` | `managed` | Contains Windows-related timeout comment only |
| `~/.config/tuicr/**` | `home/private_dot_config/tuicr/**` | `managed` | Tuicr configuration and Rose Pine theme are shared configuration |
| `~/.zshenv` | `home/dot_zshenv.tmpl` | `managed` | Bootstrap sets `ZDOTDIR` and loads the XDG Zsh environment file |
| `~/.config/zsh/.zshenv`, `~/.config/zsh/.zprofile`, `~/.config/zsh/.zshrc` | `home/private_dot_config/zsh/dot_zsh*.tmpl` | `managed` | Base files are platform-aware and omitted on native Windows; local fragments remain separate |
| `~/.config/opencode/opencode.json` | `home/private_dot_config/opencode/dot_opencode.json` | `managed` | Portable formatter and LSP defaults only; local workflow settings remain unmanaged |
| `~/.config/opencode/tui.json` | `home/private_dot_config/opencode/dot_tui.json` | `managed` | Shared Rose Pine theme and hidden scrollbar preference |
| `~/.config/codebook/codebook.toml` | `home/private_dot_config/codebook/codebook.toml` | `managed` | Shared English variants and Swedish code-spelling dictionaries plus project vocabulary |
| `~/.config/yazi/theme.toml` | `home/private_dot_config/yazi/theme.toml` | `managed` | Rose Pine Moon UI theme; no generated Yazi state is managed |
| `~/.ignore` | `home/dot_ignore` | `managed` | Validate target ownership |
| `~/.local/bin/rex` | `home/private_dot_local/bin/symlink_rex.tmpl` | `managed` | macOS-only link to the Rex CLI inside `Rex.app`; removed when Rex is not installed |
| `~/.pi/agent/extensions/btw/**` | `home/dot_pi/agent/extensions/btw/**` | `managed` | Pi `/btw` side-thread extension (alias `/handoff`) that opens Rex split panes; adapted from MIT-licensed `pi-herdr-btw`. Other `~/.pi` content (settings, packages, sessions, auth) stays unmanaged. Test with `node --test tests/pi-btw.test.ts` |

## Chezmoi Source-Only Items

| Source | Status | Notes |
| --- | --- | --- |
| `home/.chezmoi.toml.tmpl` | `managed` | Active local config has been regenerated from this template |
| `home/.chezmoiignore` | `managed` | Keeps VS Code source files out of the intermediate target tree; OpenCode baseline files are managed directly |
| `home/.chezmoiexternal.toml` | `managed` | Declares the Doom Emacs and personal configuration repositories; external contents are owned by their own Git repositories |
| `home/.chezmoidata/terminal.yaml` | `managed` | Shared terminal theme, font family, style, and size used by Ghostty and Rex |
| `home/.chezmoitemplates/rex-custom-themes.json` | `source-only` | Rex custom themes exported from `Workspace.customThemes`; the Rex script writes them and selects `terminal.theme` as the dark theme |
| `home/.chezmoiscripts/common/**` | `managed` | Fisher, plugin, and make-ls bootstrap scripts are conditional on the required tools being available |
| `home/.chezmoiscripts/darwin/**` | `blocked` | Brew, VS Code, and Rex scripts are macOS-specific; the Rex script writes terminal font and theme defaults because Rex `init.lua` cannot set them yet; the Rex skill script runs `rex skill setup --agent pi` to install the shared `~/.agents/skills/rex` skill; macOS defaults script is empty |
| `home/.chezmoiscripts/windows/**` | `blocked` | VS Code, migration, and plugin scripts exist but native Windows behavior remains untested |
| `home/private_dot_config/vscode/**` | `source-only` | Rendered or copied directly by platform scripts; never installed under `~/.config/vscode` |
| `home/workspace/.keep` | `source-only` | Creates or preserves a workspace directory; ownership purpose is unclear |

## Legacy Dotbot Inventory

| Legacy path | Likely destination | Status | Next action |
| --- | --- | --- | --- |
| `aliases` | `~/.aliases` | `candidate` | Portable Fish aliases and helpers migrated; review remaining process helper and Zsh-only entries |
| `antigen` | `~/.antigen` | `retire` | Removed from the legacy repository and active setup |
| `antigenrc` | `~/.antigenrc` | `retire` | Removed from the legacy repository and active setup |
| `ctags` | `~/.ctags` | `retire` | Removed from the legacy repository; LSP tooling is preferred |
| `doom.d` | `~/.config/doom` | `retire` | Legacy Dotbot submodule representation replaced by the external checkout; active uncommitted work belongs to that external repository |
| `fish/config.fish` | `~/.config/fish/config.fish` | `retire` | Replaced by the managed chezmoi template; `FORGIT_NO_ALIASES` was retained and the stale pipx PATH line was not migrated |
| `fish/fish_plugins` | `~/.config/fish/fish_plugins` | `retire` | Replaced by the managed plugin manifest; the Catppuccin addition is already present in chezmoi |
| `fish/fzf.fish` | `~/.config/fish/fzf.fish` | `retire` | Replaced by the managed XDG-aware Fish fzf configuration |
| `fish/conf.d/fisher_path.fish` | `~/.config/fish/conf.d/fisher_path.fish` | `retire` | Replaced by the managed Fisher path file |
| `fish/fish_variables` | Fish generated state | `retire` | Do not migrate or manage generated Fish state; keep the active state local-only |
| `fish/functions/{take,backup}.fish` | Fish functions | `retire` | Not installed or loaded by the active Fish setup; do not migrate unused helpers |
| `git/commit-template` | Git commit template | `managed` | Current chezmoi has an equivalent file |
| `git/gitconfig` | `~/.gitconfig` | `candidate` | Current chezmoi uses `~/.config/git/config`; decide whether to retain or replace |
| `git/gitignore` | Git global excludes | `managed` | Current chezmoi has an equivalent file |
| `git/scripts/git-amend` | `git amend` | `retire` | Removed from the legacy repository; replaced by the managed `alias.amend` Git alias |
| `git/scripts/git-ctags` | `git ctags` | `retire` | Removed from the legacy repository; depended on retired GNU Global/Ctags tooling |
| `git/scripts/git-full-reset` | `git full-reset` | `retire` | Removed from the legacy repository; destructive wrapper replaced by explicit `git reset` and `git clean` commands |
| `git/scripts/git-rename` | `git rename` | `retire` | Removed from the legacy repository; native `git mv` is preferred |
| `git/scripts/git-up` | `git up` / `git reup` | `retire` | Removed from the legacy repository; redundant with configured `pull.rebase` and standard Git commands |
| `git/scripts/git-wtf` | `git wtf` | `retire` | Removed from the legacy repository; no active replacement requirement |
| `globalrc` | `~/.globalrc` | `retire` | Removed from the legacy repository; GNU Global is not part of the active toolchain |
| `ignore` | `~/.ignore` | `managed` | Current chezmoi has an equivalent file |
| `nvim/**` | Neovim experiment | `retire` | Do not migrate into chezmoi; if revived, move it to a dedicated repository |
| `nvim-vanilla/**` | Neovim experiment | `retire` | Do not migrate into chezmoi; if revived, move it to a dedicated repository |
| `ripgreprc` | Ripgrep config | `managed` | Current chezmoi has an equivalent file |
| `starship.toml` | `~/.config/starship.toml` | `managed` | Current chezmoi has an equivalent file |
| `tmux.conf` | `~/.tmux.conf` | `retire` | Tmux is unused and no longer managed |
| `zsh/zprofile` | `~/.config/zsh/zprofile` | `retire` | Replaced by `~/.config/zsh/.zprofile`; local Homebrew initialization remains in `~/.zprofile.local` |
| `zsh/zshenv` | `~/.config/zsh/zshenv` | `retire` | Replaced by `~/.config/zsh/.zshenv`; legacy PATH setup and pipx handling were not migrated |
| `zsh/zshrc` | `~/.config/zsh/zshrc` | `retire` | Replaced by `~/.config/zsh/.zshrc`; Antigen and NVM initialization are retired |
| `bootstrap.sh` | Package installation | `retire` candidate | Replaced conceptually by the chezmoi Brewfile workflow |
| `install`, `install.conf.yaml`, `dotbot/**` | Dotbot bootstrap | `retire` | Removed after chezmoi became the active installation method |
| `.gitmodules` | Doom Emacs submodule only | `retire` | Antigen and Dotbot entries removed; Doom Emacs remains an independent checkout |

## Current Local-Only or Unmanaged Items

| Path | Current state | Status | Next action |
| --- | --- | --- | --- |
| `~/.config/fish/local.fish` | Local Fish fragment | `local-only` | Contains guarded macOS-only application paths; keep local-only |
| `~/.config/fish/fish_variables` | Generated Fish state | `local-only` | Plugin paths, colors, and Fish initialization state; do not manage or migrate |
| `~/.config/zsh/.zsh_history` | Generated Zsh state | `local-only` | Not managed; active Zsh history uses `$XDG_STATE_HOME/zsh/history` |
| `~/.config/dotfiles-work/**` | Private work overlay | `local-only` | Optional manually managed private repository; loaded only when the chezmoi profile is `work` |
| `~/.config/dotfiles-local/**` | Machine-local overlay | `local-only` | Optional untracked machine-specific layer loaded after the work overlay |
| `~/.zprofile.local` | Local Zsh fragment | `local-only` | Contains Homebrew shell initialization; keep local or make platform-aware |
| `~/.zshenv.local` | Local Zsh fragment | `local-only` | Contains Cargo initialization and a local workspace path; review privacy and portability |
| `~/.zshrc.local` | Local Zsh fragment | `local-only` | Contains prompt customization; likely safe to keep local |
| `~/.authinfo.gpg` | Local encrypted credentials file | `local-only` | Keep out of public repository; evaluate separate secret workflow only if needed |
| `~/.config/gh/hosts.yml` | Local GitHub CLI credentials | `local-only` | Keep out of repository |
| `~/.doom.local.el` | Local Doom customization | `local-only` | Review privacy and ownership before migration |
| `~/.fish_variables` or equivalent Fish state | Generated application state | `local-only` | Do not migrate unless a specific setting requires it |

## Planned XDG State Migration

This phase covers files and directories currently stored directly under `~` that may belong in the XDG configuration, data, cache, or state directories. It is intentionally separate from dotfile configuration migration because many entries are generated state or application-managed data.

### Safe or low-risk candidates

These should be handled first, after confirming each tool's supported environment variable or configuration setting:

- Move the local Fish overlay from `~/.config.local.fish` to `$XDG_CONFIG_HOME/fish/local.fish`, keep it untracked, and update managed Fish configuration to source the new path. **Complete.**
- Set `PYTHON_HISTORY` to `$XDG_STATE_HOME/python/history` and migrate `~/.python_history` if Python history retention is desired. This uses the CPython 3.13+ environment variable; a POSIX compatibility symlink keeps older Python versions on the same history file. The migration script and Python 3.14 interactive behavior have been validated; the legacy path is now a compatibility symlink. **Complete.**
- Confirm the existing `LESSHISTFILE`, Zsh `HISTFILE`, `_Z_DATA`, and `ZDOTDIR` settings are used consistently, then remove stale legacy files such as `~/.lesshst`, `~/.zsh_history`, `~/.zcompdump*`, and `~/.z` only after verification. This cleanup is now complete; Zsh history and completion cache use XDG locations. **Complete.**
- Retire `~/.fasd` and the Homebrew `fasd` package; fasd was not initialized by the active shell configuration and is now removed. **Complete.**
- Retire `~/.bash_history`; interactive Bash is not supported, while Bash remains available for scripts and Fish launchers. **Complete.**
- Review `~/.cups` for relocation to `$XDG_CONFIG_HOME/cups`; macOS `lpoptions` explicitly uses `~/.cups/lpoptions`, so keep this directory in its conventional location. **Complete.**
- Remove `~/.zsh_sessions` after confirming `SHELL_SESSIONS_DISABLE=1` is effective; the managed Zsh environment already sets this flag. **Complete.**
- Remove unused mail tooling (`isync`, `mailutils`, and `mu`) from the Homebrew profile. `unbound` is no longer a direct Brewfile entry, but remains installed as a dependency of Emacs Plus, `gpgmepp`, and `pdf2svg`.

### Tool-specific candidates

These require tool-specific migration and should not be moved by a generic cleanup:

- `~/.nvm`: stale 2022 NVM checkout with no installed Node versions; remove it. Fish `nvm.fish` already uses `$XDG_DATA_HOME/nvm`, while active Node/npm come from Homebrew.
- `~/.npm`: npm cache migration is implemented for `$XDG_CACHE_HOME/npm`; a managed `~/.npmrc` now enforces the XDG cache and init-module paths even when npm is launched outside Fish or Zsh. Global packages remain under the Homebrew prefix. npm temporary files continue to use the platform-standard `TMPDIR`/`TEMP` variables because npm 11 rejects `NPM_CONFIG_TMP`. Legacy cache data is copied when needed and retained for manual removal after verification. **Migration implemented; legacy cleanup pending manual verification.**
- `~/.platformio`: stale duplicate PlatformIO core removed; active PlatformIO uses `$XDG_DATA_HOME/platformio`. **Complete.**
- `~/.cache`: audit application-specific subdirectories; do not move the directory wholesale because macOS uses `~/Library/Caches` as the active XDG cache location. Retired Neovim, Oh My Fish, and empty Starship caches were removed; active AI, package, and Homebrew caches remain tool-managed. **Complete.**
- `~/.cache/uv` and `~/.cache/puppeteer`: removed as stale caches; `uv` already uses `~/Library/Caches/uv`, and Puppeteer is not installed or referenced by the current setup. **Complete.**
- `~/.ollama`: Ollama and its model/data directory are retired and removed.
- `~/.nuget`: no active NuGet package cache or `NUGET_PACKAGES` override was found; retain the small conventional config locally. **Complete.**
- `~/.vscode`: treat as macOS application state and coordinate with the separate VS Code configuration phase.
- `~/.arduinoIDE`: current Arduino IDE state retained in its conventional macOS location; no safe XDG relocation identified. **Complete.**
- `~/.local/pipx`: retired; the two applications were reinstalled with `uv tool` and are now managed by uv. **Complete.**
- `~/.gnupg`: current machine reviewed and intentionally retained in its conventional macOS location. Fresh machines use `GNUPGHOME=$XDG_DATA_HOME/gnupg` only when no legacy `~/.gnupg` exists. Active GnuPG socket paths exist, and `.authinfo.gpg` is a symmetric encrypted file; do not relocate the current machine without a future recovery and socket test. **Complete.**
- `~/.fzf.bash`: retired with the obsolete interactive Bash setup.
- `~/.fzf.zsh`: retired; managed Zsh configuration contains the remaining fzf behavior.
- `~/.viminfo`: Vim is installed but no Vim configuration or supported alternate state path is present; retain the conventional local file. **Complete.**
- `~/.jssc`: retired; stale x86_64 JSSC library with no active reference. **Complete.**
- `~/.aspell.en.pws` and `~/.aspell.en.prepl`: move to `$XDG_DATA_HOME/aspell` using `ASPELL_CONF`; keep these personal dictionaries local-only. **Complete.**

### Keep in conventional home locations

Do not move these as part of generic XDG cleanup:

- `~/.ssh`
- `~/.gnupg` until a complete GnuPG socket migration is tested
- `~/.authinfo.gpg`
- `~/.CFUserTextEncoding`
- `~/.cups` on macOS, because `lpoptions` uses the conventional path
- `~/.trash` on macOS, where the platform may require the conventional location
- `~/.bashrc`, because Bash does not currently provide a portable XDG startup path
- Shell startup entry points such as `.bashrc`, `.zprofile`, `.zshenv`, and `.zshrc`

### XDG-Ninja findings requiring review

`xdg-ninja` also reported these existing home-directory items:

| Path | Assessment | Planned action |
| --- | --- | --- |
| `~/.bash_history` | Retired history | Removed; interactive Bash is not supported |
| `~/.bashrc` | Retired | Removed because it only loaded the retired fzf Bash integration; Bash remains available for scripts |
| `~/.cups` | macOS CUPS exception | Keep `~/.cups/lpoptions`; macOS `lpoptions` does not use the XDG config path |
| `~/.fzf.bash` | Retired shell integration | Removed; Fish owns the active fzf integration |
| `~/.fzf.zsh` | Retired shell integration | Removed; managed Zsh configuration contains the remaining fzf behavior |
| `~/.gnupg` | Conditional path | Retain current `~/.gnupg`; fresh machines use `$XDG_DATA_HOME/gnupg` via `GNUPGHOME` |
| `~/.arduinoIDE` | macOS Arduino IDE exception | Retain conventional application state; recent serial-monitor and workspace settings are active |
| `~/.jssc` | Retired application library | Removed; no active Arduino or Java configuration references it |
| `~/.aspell.en.pws`, `~/.aspell.en.prepl` | Personal Aspell data | Moved to `$XDG_DATA_HOME/aspell`; `ASPELL_CONF` validated; keep local-only |
| `~/.local/pipx` | Retired pipx installation | Replaced by uv-managed tools in `~/.local/share/uv/tools` |
| `~/.platformio` | Already configured for XDG data | Compare old and new locations before removing the old directory |
| `~/.python_history` | Migrated | Compatibility symlink now points to XDG state |
| `~/.trash` | macOS-specific | Keep in place unless macOS support changes |
| `~/.vscode` | Unsupported by XDG convention | Leave as application state; handle separately |
| `~/.zprofile` | Legacy application PATH entry | Retired; Obsidian PATH is provided by the local Fish overlay |
| `~/.zsh_sessions` | Generated macOS state | Retired after confirming the managed Zsh environment disables sessions |

### Execution order

1. Move and validate the Fish local overlay.
2. Configure Python history and migrate its existing history if desired.
3. Verify existing Zsh, Less, Z, and other state paths; remove only confirmed stale files.
4. Review Bash history, CUPS, Zsh sessions, fzf shell integrations, and the root Zsh profile.
5. Handle npm, NVM, PlatformIO, and the application-specific cache audit separately.
6. Handle pipx, NuGet, VS Code, Arduino IDE, and GnuPG separately.
7. Add only stable, non-sensitive configuration to chezmoi; keep machine-specific state local.

## Immediate Decisions Required

These are deliberately not resolved by this inventory:

1. Is native Windows a required target, or is Windows support primarily through WSL/Git Bash?
2. Should Zsh remain supported, or is Fish the only maintained shell?
3. Which local fragments are safe to migrate and which must remain local-only?

## Planned Private Repositories

### Private Personal AI Repository

This is deferred. Keep the remaining local OpenCode configuration in
`~/.config/opencode` until common personal and work patterns emerge. If a
separate private repository becomes useful, migrate from the current directory
selectively; the portable baseline is already managed by chezmoi:

- Migrate portable configuration and reusable content after removing absolute
  host paths and personal machine assumptions.
- Keep notifier state, `node_modules`, package manager metadata, and generated
  runtime files local or regenerate them on each machine.
- Review personal Obsidian skills separately; they may belong in the private AI
  repository but must not expose vault contents or sensitive paths publicly.
- Keep credentials and provider authentication outside the repository.
- Add any future loader without making it compete with the public chezmoi
  targets or the private work overlay.

The repository name and remote location are intentionally undecided. Do not
create or reference a public repository until its privacy boundary is clear.

The separate Copilot-to-OpenCode migration is tracked in
`AI-CONFIG-MIGRATION.md`. It must be completed selectively before any future
private AI repository is designed.

## Remaining Roadmap

The following order reflects the current machine and timing. Work-repository
setup and native Windows validation are deferred until the separate work
machine is available after vacation.

1. Revisit the private personal AI repository only after common OpenCode
   patterns emerge.
2. Set up and populate the private work repository on the work machine.
3. Validate the chezmoi and VS Code workflows on native Windows and resolve
   the final Windows support decision.
