#!/usr/bin/env python3
"""Live tmux commands/bindings for the sesh picker; no command catalogue to maintain."""
from __future__ import annotations

import json
import re
import subprocess
import sys
from dataclasses import dataclass


@dataclass(frozen=True)
class Entry:
    target: str
    kind: str
    label: str
    preview: str


def tmux(*args: str) -> str:
    return subprocess.check_output(["tmux", *args], text=True).rstrip("\n")


def single_line(value: str) -> str:
    """Keep command text from introducing extra TSV rows or terminal escapes."""
    return re.sub(r"[\x00-\x1f\x7f]", " ", value)


def commands() -> list[Entry]:
    entries: dict[str, Entry] = {}
    for usage in tmux("list-commands").splitlines():
        name, _, _arguments = usage.partition(" ")
        # Keep argument names out of the searchable label ("rename-window"
        # shouldn't also match every command accepting a target-window).
        label = re.match(r"^\S+(?: \([^)]*\))?", usage).group()
        entries[name] = Entry(name, "command", label, usage)

    # -v returns alias=value without the quoting/index used by show-options.
    for definition in tmux("show-options", "-sv", "command-alias").splitlines():
        name, separator, expansion = definition.partition("=")
        if not separator or not name:
            continue
        entries[name] = Entry(
            name, "command", f"{single_line(name)} (configured alias)",
            f"Alias: {single_line(name)}\nExpands to: {single_line(expansion)}",
        )
    return sorted(entries.values(), key=lambda entry: entry.target)


def bindings() -> list[Entry]:
    # Sanitize multiline notes/commands inside tmux, before delimiting the rows.
    # The command text is for display only: dispatch sends the real bound key.
    fmt = "\t".join([
        "#{key_table}", "#{key_string}",
        "#{s|[\t\r\n]| |:key_note}", "#{s|[\t\r\n]| |:key_command}",
    ])
    entries = []
    for line in tmux("list-keys", "-F", fmt).splitlines():
        fields = line.split("\t", 3)
        if len(fields) != 4:
            continue
        table, key, note, command = fields
        # These bindings need a mouse event or an active copy-mode pane, not a
        # normal client key table. Any is a fallback, not a key we can replay.
        if table in {"copy-mode", "copy-mode-vi"} or key == "Any":
            continue
        if re.search(r"Mouse|Wheel|Click", key) or not command:
            continue
        shortcut = f"Prefix + {key}" if table == "prefix" else f"{table}: {key}"
        description = single_line(note or command)
        entries.append(Entry(
            json.dumps([table, key]), "binding", f"{shortcut}  —  {description}",
            f"{shortcut}\n{description}\n\n{single_line(command)}",
        ))
    # Case matters: for example, prefix x and prefix X are different bindings.
    return entries


def print_entries(entries: list[Entry]) -> None:
    for entry in entries:
        icon, color = ("", "196;167;231") if entry.kind == "command" else ("󰌌", "156;207;216")
        display = f"\033[38;2;{color}m{icon}\033[0m {single_line(entry.label)}"
        print("\t".join([display, entry.target, entry.kind, json.dumps(entry.preview)]))


def preview(kind: str, value: str) -> None:
    if kind in {"command", "binding"}:
        print(json.loads(value))
    else:
        # Arguments stay separate; session names/paths are never shell code.
        subprocess.run(["sesh", "preview", value], check=False)


def open_entry(kind: str, target: str, client: str) -> None:
    if not client:
        raise ValueError("No tmux client. Open the picker with the tmux key binding.")
    if kind == "command":
        if not any(entry.target == target for entry in commands()):
            raise ValueError("That command is no longer available; reopen the picker.")
        tmux("command-prompt", "-t", client, "-T", "command", "-I", target + " ")
    elif kind == "binding":
        if not any(entry.target == target for entry in bindings()):
            raise ValueError("That binding is no longer available; reopen the picker.")
        table, key = json.loads(target)
        # Use tmux's binding machinery, not eval or reconstructed shell commands.
        # Escape a literal semicolon so tmux doesn't parse it as a command break.
        key = r"\;" if key == ";" else key
        tmux("switch-client", "-c", client, "-T", table,
             ";", "send-keys", "-K", "-c", client, "--", key)
    else:
        raise ValueError(f"Unknown palette entry kind: {kind}")


def main(args: list[str]) -> None:
    if args == ["commands"]:
        print_entries(commands())
    elif args == ["bindings"]:
        print_entries(bindings())
    elif len(args) == 3 and args[0] == "preview":
        preview(args[1], args[2])
    elif len(args) == 4 and args[0] == "open":
        open_entry(args[1], args[2], args[3])
    else:
        raise ValueError("Usage: tmux-palette.py commands|bindings|preview KIND VALUE|open KIND TARGET CLIENT")


if __name__ == "__main__":
    try:
        main(sys.argv[1:])
    except (ValueError, OSError, subprocess.CalledProcessError) as error:
        print(f"tmux palette: {error}", file=sys.stderr)
        raise SystemExit(1)
