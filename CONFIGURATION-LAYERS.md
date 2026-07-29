# Configuration Layers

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

Both overlays use paths relative to their root. Supported initial hooks are:

```text
fish/config.fish
zsh/zshenv
zsh/zprofile
zsh/zshrc
git/config
```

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

## Ownership Rules

- The public repository owns the baseline and loading hooks.
- The private work repository owns files below `~/.config/dotfiles-work`.
- Each machine owns files below `~/.config/dotfiles-local`.
- Secrets and credentials remain outside all public configuration layers.
- Do not add a work or local overlay file to the public repository.

The existing `~/.config/fish/local.fish` and `~/.z*.local` files remain
supported as compatibility hooks and are loaded last. They can be migrated to
the dedicated machine-local overlay incrementally.
