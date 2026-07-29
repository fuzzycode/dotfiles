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
```

Only these files are loaded automatically. Additional files are allowed as
supporting files, but a supported hook must source them explicitly. Do not add
`fish/aliases.fish`, `zsh/tools.zsh`, or another arbitrary file and expect it
to be loaded automatically.

Overlay files are ordinary Fish, Zsh, or Git configuration files. They are not
chezmoi templates and must not use chezmoi source prefixes such as
`private_` or `dot_`.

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

## OpenCode Configuration

The public repository intentionally contains no OpenCode configuration,
agents, commands, skills, plugins, providers, or MCP definitions. OpenCode is
private-first because the work and personal setups are expected to diverge
substantially.

The private work repository owns this subtree:

```text
~/.config/dotfiles-work/opencode/
├── opencode.jsonc       # preferred work configuration file
├── agents/              # optional work agents
├── commands/            # optional work commands
├── plugins/             # optional work plugins
├── skills/              # optional work skills
├── themes/              # optional work themes
└── tools/               # optional work tools
```

`opencode.json` is also supported. If both `opencode.jsonc` and
`opencode.json` exist, the JSONC file is selected. Keep only one of them to
avoid ambiguity.

On a `work` profile, the shell baseline sets:

- `OPENCODE_CONFIG` to the private `opencode.jsonc` or `opencode.json`
- `OPENCODE_CONFIG_DIR` to the private OpenCode directory, which makes its
  agents, commands, plugins, skills, themes, and tools available

The machine-local override is:

```text
~/.config/dotfiles-local/opencode/opencode.json
```

When present, its complete JSON document is supplied through
`OPENCODE_CONFIG_CONTENT` and loaded as the final user-level override. Use it
for host-specific model selection, permissions, or temporary MCP changes. Do
not place a second work configuration file in the local directory.

OpenCode merges configuration objects, but arrays such as `plugin`,
`instructions`, and `skills.paths` should be treated as replacement values.
When overriding one of these arrays, specify the complete desired array.
Use `enabled: false` or `disable: true` to turn off inherited MCP servers or
agents where the schema supports it.

OpenCode project configuration can still add project-specific behavior. Keep
employer-specific defaults and reusable work agents in the private work
repository, and keep project-specific instructions in the project that owns
them. Do not use this layer for credentials: use OpenCode authentication,
environment variables, `{env:NAME}`, or `{file:path}` references instead.

### Work-Machine Setup

The public repository does not clone or update the private work repository.
Set it up manually on each work machine:

1. Clone the private repository to `~/.config/dotfiles-work`.
2. Ensure its OpenCode files are below `~/.config/dotfiles-work/opencode/`.
3. Set `profile = "work"` in `~/.config/chezmoi/chezmoi.toml` while preserving
   the other machine-local data.
4. Run `chezmoi apply` to render the profile-aware shell environment.
5. Start a new shell with `exec fish` or by opening a new terminal.
6. Confirm `OPENCODE_CONFIG` and `OPENCODE_CONFIG_DIR` point into the private
   repository.
7. Run `opencode debug config` and inspect the resolved configuration locally.

Do not publish the private repository URL, its contents, or the output of
`opencode debug config` in this public repository. OpenCode loads configuration
when it starts, so restart OpenCode after changing any config, agent, command,
plugin, skill, theme, or tool file.

### OpenCode Validation

Before committing a private work-repository change:

```sh
git status --short
opencode debug config >/dev/null
```

Also validate any changed shell or JSON files using the relevant tools. The
OpenCode config files must retain the schema declaration:

```json
{
  "$schema": "https://opencode.ai/config.json"
}
```

Use the published schema at `https://opencode.ai/config.json` when adding or
changing fields. OpenCode rejects unknown or invalid configuration fields.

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
