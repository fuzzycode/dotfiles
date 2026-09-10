# tmux picker

Open with **Ctrl-S, then s**. The existing sesh/fzf popup includes navigation
and a live command palette:

| Key inside popup | Category |
| --- | --- |
| Ctrl-S | Sessions |
| Ctrl-W | Windows (when available) |
| Ctrl-F | Zoxide directories |
| Ctrl-P | Projects (when roots are configured) |
| Ctrl-K | Commands |
| Ctrl-B | Bindings |

Type to fuzzy-search, use arrows or Tab/Shift-Tab to select, and press Enter.
Escape or Ctrl-C closes the popup without taking an action. An empty query
preserves source order; searches rank matches by relevance.

## Commands

Commands and their shorthand names come from `tmux list-commands`. Configured
aliases come from `tmux show-options -sv command-alias`. They are loaded again
when entering the category, so there is no hardcoded command catalogue.

The preview shows argument syntax or the configured alias expansion. Enter
closes the popup and opens tmux's normal command prompt with the selected name
filled in. Add arguments and press Enter to run, or Escape to cancel. Selecting
a command in the picker does **not** execute it.

## Bindings

Bindings come from `tmux list-keys`, including plugin bindings and custom key
tables. Search shortcut names, notes, or command text when a note is absent.
The preview shows the full binding command.

Enter invokes the current binding on the client that opened the picker, using
`switch-client -T` and `send-keys -K`. Commands are not reconstructed or evaluated
as shell code. Existing prompts and confirmations are preserved; bindings
without confirmation (including direct kill bindings) still run immediately.
Removed bindings are rejected rather than replayed as ordinary terminal input.

Mouse events, copy-mode bindings, and the `Any` fallback are excluded because
they cannot be replayed as ordinary keyboard actions from this popup.

## Files

- `scripts/sesh-picker.sh`: popup, category shortcuts, appearance, and selection.
- `scripts/sesh-ordered-list.py`: session/window/directory/project navigation.
- `scripts/tmux-palette.py`: live command and binding discovery, previews, dispatch.
- `sesh-project-roots.txt`: directories searched for Git projects.

The palette uses Python 3 and a tmux version with `list-keys -F` and
`send-keys -K -c` support (tested with tmux 3.7c). The picker also requires Bash,
fzf/fzf-tmux, and sesh, as before. It uses fzf's `--with-shell` option so reload
and preview commands work independently of your interactive shell.

After applying changes with chezmoi, reload `~/.config/tmux/tmux.conf` so the
picker receives the invoking client. No additional tmux plugin is required.

Tests, from the chezmoi repository root:

```sh
PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s tests -v
```

Integration tests create private tmux servers and terminal clients. They do not
use your live sessions or history.
