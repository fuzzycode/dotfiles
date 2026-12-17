# Configuration Layers

This document is the operating contract for the public baseline, the private
work overlay, and machine-local configuration. Read it before adding or
changing files in either overlay.

The public chezmoi repository provides the common baseline. Optional private
and machine-specific layers extend that baseline without becoming competing
owners of the same files.

## Precedence

Configuration is loaded in this order:

1. Public baseline from chezmoi
2. Private work overlay, only when the chezmoi profile is `work`
3. Machine-local overlay
4. Existing local compatibility hooks

Later layers can add settings or replace values from earlier layers.

## Overlay Locations

The optional work repository is expected at:

```text
~/.config/dotfiles-work/
```

It is cloned and updated manually for now. It is not managed by the public
chezmoi repository. A future change may declare it as an optional chezmoi
external repository if automatic checkout becomes useful.

The machine-local overlay is expected at:

```text
~/.config/dotfiles-local/
```

It is untracked and belongs to the individual machine.

The work overlay must remain a private repository. Do not use the public
`fuzzycode/dotfiles` repository for work configuration, even when a setting
appears harmless. The local overlay must remain outside Git unless it is
intentionally moved into the private work repository or the public baseline.

Both overlays use paths relative to their root. Supported initial hooks are:

```text
fish/config.fish
zsh/zshenv
zsh/zprofile
zsh/zshrc
git/config
rex/projects
```

Only these files are loaded automatically. Additional files are allowed as
supporting files, but a supported hook must source them explicitly. Do not add
`fish/aliases.fish`, `zsh/tools.zsh`, or another arbitrary file and expect it
to be loaded automatically.

Overlay files are ordinary Fish, Zsh, or Git configuration files, or the plain
Rex project list described below. They are not chezmoi templates and must not
use chezmoi source prefixes such as `private_` or `dot_`.

The Git configuration is included in the order work, machine-local, and then
the legacy `~/.gitconfig.local` hook.

## Runtime Variables

The shell baseline exports:

- `DOTFILES_PROFILE`: the rendered chezmoi profile, currently `personal` or
  `work`
- `DOTFILES_WORK_CONFIG_DIR`: the work overlay directory
- `DOTFILES_LOCAL_CONFIG_DIR`: the machine-local overlay directory

The work overlay is loaded only when `DOTFILES_PROFILE` was rendered as
`work`. Changing the profile requires re-rendering the chezmoi-managed files.

The work repository may exist on a personal machine, but its files are not
loaded unless the rendered profile is `work`. The machine-local overlay is
loaded regardless of profile.

## Rex Project List

The Rex `open_project` picker lists subdirectories of `~/workspace` by
default. When `~/.config/dotfiles-local/rex/projects` exists, it replaces that
default. Only the machine-local overlay is read; the work overlay has no
project list.

Write one entry per line. Blank lines and lines starting with `#` are ignored,
and a leading `~` means the home directory. An entry ending in `/*` adds each
non-hidden subdirectory; any other entry adds that directory itself. Entries
that do not exist are skipped.

```text
~/workspace/*
~/.local/share/chezmoi
```

The file is read each time the picker opens, so no reload is needed.

## Terminal Font Size

`home/.chezmoidata/terminal.yaml` sets the Ghostty and Rex font. On macOS,
`size` applies when any external display is connected and `laptop_size` when
only the built-in display is. `~/.local/bin/terminal-font-size` switches
between them: `external` and `laptop` pick a size, a number sets that point
size, and `auto`, the default, picks by the displays `system_profiler` reports.

Stecker runs it when a monitor connects or disconnects. Stecker only runs
Shortcuts, so it needs two Shortcuts, each with one Run Shell Script action
(Shortcuts Settings > Advanced > Allow Running Scripts must be on):

```sh
"$HOME/.local/bin/terminal-font-size" external   # on connect
"$HOME/.local/bin/terminal-font-size" laptop     # on disconnect
```

Stecker sees USB and Thunderbolt devices, so the monitor, or the dock it hangs
off, must show up as one. Stecker and its Shortcuts are set up by hand and not
managed by chezmoi.

The command writes `font-size` to `~/.local/state/ghostty/font-size`, which the
Ghostty config includes, and sends Ghostty `SIGUSR2` to reload. It also writes
Rex's `Workspace.terminalFontPointSize` default, which Rex reads at launch, and
sends the size to each running Rex app through the
`client.setting.terminal.typography.size` action. Rex accepts that action only
with Remote Control on (Rex Settings > General), which the Rex config script
turns on. A size set by hand lasts until the next time Stecker runs it.

## OpenCode Configuration

OpenCode uses the standard local directory, with only a small portable baseline
managed by chezmoi:

```text
~/.config/opencode/
```

The public repository manages `opencode.json` and `tui.json`, containing
portable formatter/LSP defaults, the shared theme, and the hidden scrollbar
preference. It also manages the install policy for repository-backed skills via
`home/.chezmoidata/skills.yaml`; `npx skills` owns the installed skill contents.
Chezmoi does not manage the remaining OpenCode files or local/work-specific
skill installations.

The managed skill hook installs the listed skills globally for OpenCode with
`npx skills`. It is install-only: update or remove skills explicitly with the
`npx skills` CLI. Add public personal skills to the manifest once their
repository exists; install machine-local or work-specific skills manually
instead.

On macOS with Rex installed, chezmoi links `~/.local/bin/rex` to the Rex CLI
and runs `rex skill setup --agent pi`. That installs the Rex skill into the
shared `~/.agents/skills/rex` directory, which Pi and Copilot CLI both read.
Rex owns the skill contents and updates them with Rex.

Do not move the remaining OpenCode directory into `dotfiles-work` or the public
repository. Migrate selectively rather than copying the directory wholesale:
keep generated state, dependencies, package metadata, absolute host paths, and
credentials local.

OpenCode configuration changes should be validated locally with
`opencode debug config`. Restart OpenCode after changing configuration, agents,
commands, plugins, skills, themes, or tools.

## Requirements For Changes

### Ownership

- Put common, non-sensitive behavior in the public baseline.
- Put employer-specific behavior and settings shared by work machines in the
  private work repository.
- Put host-specific paths, one-machine preferences, and temporary experiments
  in the machine-local overlay.
- Do not duplicate a baseline file wholesale in an overlay. Add a focused
  override or extension instead.
- Do not use `chezmoi add` on either overlay directory. They are not chezmoi
  targets.
- If a setting becomes common and stable, move it deliberately to the public
  baseline and remove the duplicate overlay setting.

### Portability

- Use `$HOME`, XDG variables, and the exported `DOTFILES_*` variables instead
  of hardcoded usernames, hostnames, or absolute machine paths.
- Guard optional commands before using them. In Fish, use `type -q`; in Zsh,
  use `(( $+commands[tool] ))` or an equivalent check.
- Guard operating-system-specific behavior and keep the work repository usable
  on every supported work machine.
- Keep hooks small and idempotent. They may be sourced again during a shell
  session or troubleshooting.
- Do not assume that another overlay file exists. Missing files are normal.
- Do not recursively source the public baseline from an overlay; the baseline
  already loaded the overlay at the defined extension point.

### Security And Privacy

- Never commit passwords, tokens, API keys, private keys, certificates,
  credentials, access cookies, or customer or employer data.
- Treat the work repository as private, but still use the OS keychain, a secret
  manager, or environment injection for secrets.
- Keep machine-local secrets and credentials in the local overlay only when the
  tool requires a file, and protect that directory and its files with suitable
  local permissions.
- Do not put employer names, internal URLs, project names, or private paths in
  the public baseline unless they are explicitly approved for publication.

### Git Configuration

- Use `~/.config/dotfiles-work/git/config` for work-specific Git settings and
  `~/.config/dotfiles-local/git/config` for host-specific settings.
- Git loads these in work, local, and legacy `~/.gitconfig.local` order. Later
  values can override earlier values.
- Keep the overlay Git file valid on its own. Do not depend on a path that
  exists only on one host unless it is in the machine-local layer.
- Do not modify the public generated Git config directly. Changes to the
  baseline Git behavior belong in the chezmoi source repository.

## Ownership Rules

- The public repository owns the baseline and loading hooks.
- The private work repository owns files below `~/.config/dotfiles-work`.
- Each machine owns files below `~/.config/dotfiles-local`.
- Secrets and credentials remain outside all public configuration layers.
- Do not add a work or local overlay file to the public repository.

The existing `~/.config/fish/local.fish` and `~/.z*.local` files remain
supported as compatibility hooks and are loaded last. They can be migrated to
the dedicated machine-local overlay incrementally.

## Setup On A New Machine

1. Clone the private work repository to `~/.config/dotfiles-work` when the
   machine is a work machine.
2. Set `profile = "work"` in the machine-local
   `~/.config/chezmoi/chezmoi.toml`.
3. Run `chezmoi apply` so the baseline is rendered with the correct profile.
4. Create `~/.config/dotfiles-local` only when the machine needs local
   overrides.
5. Start a new shell and verify the expected environment and settings.

On a personal machine, use `profile = "personal"`. The work directory may be
absent and the work hook will not load even if it exists.

## Validation Workflow

For a work overlay change, inspect and validate it in the private repository:

```sh
git status --short
fish --no-execute ~/.config/dotfiles-work/fish/config.fish
zsh -n ~/.config/dotfiles-work/zsh/zshenv
zsh -n ~/.config/dotfiles-work/zsh/zprofile
zsh -n ~/.config/dotfiles-work/zsh/zshrc
git config --file ~/.config/dotfiles-work/git/config --list
```

Run only the commands for files that exist. Do not paste command output into
public issues or commits when it could disclose work details.

For a machine-local change, run the same relevant syntax checks and inspect
the resulting behavior in a new shell. Machine-local changes are not commits;
back them up separately if they are important.

After changing the public baseline or the selected profile, also run:

```sh
pre-commit run --all-files
chezmoi verify
chezmoi apply
```

Changes to an existing overlay do not normally require `chezmoi apply`, but a
new shell is required before testing shell behavior. Commit changes to the
private work repository there, never to the public repository. Machine-local
changes remain uncommitted.
