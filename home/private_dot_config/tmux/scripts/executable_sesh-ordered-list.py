#!/usr/bin/env python3
from __future__ import annotations

import os
import subprocess
import sys
from collections.abc import Iterable
from pathlib import Path

HOME = Path.home()
SCRIPT_DIR = Path(__file__).resolve().parent
TMUX_DIR = SCRIPT_DIR.parent
MODE = sys.argv[1] if len(sys.argv) > 1 else "sessions"
PROJECT_ROOTS_FILE = TMUX_DIR / "sesh-project-roots.txt"

RESET = "\033[0m"
COLORS = {
    "session": "\033[38;2;196;167;231m",  # iris
    "window": "\033[38;2;196;167;231m",   # iris
    "zoxide": "\033[38;2;156;207;216m",   # foam
    "project": "\033[38;2;246;193;119m",  # gold
}
ICONS = {
    "session": "",
    "window": "",
    "zoxide": "",
    "project": "",
}


def run(*args: str) -> list[str]:
    try:
        result = subprocess.run(args, capture_output=True, text=True, check=False)
    except FileNotFoundError:
        return []
    return [line.strip() for line in result.stdout.splitlines() if line.strip()]


def to_path(value: str | Path) -> Path:
    return Path(value).expanduser().resolve()


def tilde(value: str | Path) -> str:
    path = to_path(value)
    try:
        relative = path.relative_to(HOME)
    except ValueError:
        return str(path)
    if str(relative) == ".":
        return "~"
    return f"~/{relative}"


def format_display(kind: str, value: str) -> str:
    return f"{COLORS[kind]}{ICONS[kind]}{RESET} {value}"


def add(
    target: str,
    kind: str,
    seen: set[str],
    items: list[tuple[str, str, str, str]],
    *,
    display: str | None = None,
    preview: str | None = None,
) -> None:
    target = target.strip()
    if not target:
        return
    key = target.lower()
    if key in seen:
        return
    seen.add(key)
    shown = display or target
    preview_target = (preview or target).strip() or target
    items.append((format_display(kind, shown), target, kind, preview_target))


def project_root_candidates() -> list[str]:
    if not PROJECT_ROOTS_FILE.is_file():
        return []
    return [
        line.strip()
        for line in PROJECT_ROOTS_FILE.read_text(encoding="utf-8").splitlines()
        if line.strip() and not line.lstrip().startswith("#")
    ]


def load_project_roots() -> list[Path]:
    roots: list[Path] = []
    seen: set[str] = set()
    for candidate in project_root_candidates():
        path = to_path(candidate)
        key = str(path).lower()
        if key in seen or not path.is_dir():
            continue
        seen.add(key)
        roots.append(path)
    return roots


def is_git_repo(path: Path) -> bool:
    return (path / ".git").is_dir() or (path / ".git").is_file()


def find_projects_under(root: Path) -> list[str]:
    projects: list[str] = []
    for current, dirs, _files in os.walk(root, topdown=True, followlinks=False):
        current_path = Path(current)
        dirs.sort(key=str.lower)
        if is_git_repo(current_path):
            projects.append(tilde(current_path))
            dirs[:] = []
    return projects


def project_dirs() -> list[str]:
    projects: list[str] = []
    for root in load_project_roots():
        projects.extend(find_projects_under(root))
    return projects


def tmux_windows() -> list[tuple[str, str, str]]:
    windows: list[tuple[str, str, str]] = []
    lines = run(
        "tmux",
        "list-windows",
        "-F",
        "#{window_id}\t#{window_index}\t#{window_name}\t#{pane_current_path}\t#{window_active}",
    )
    for line in lines:
        parts = line.split("\t")
        if len(parts) != 5:
            continue
        window_id, index, name, path, active = parts
        path_display = tilde(path) if path else ""
        label = f"{index}:{name}"
        if active == "1":
            label += " •"
        if path_display:
            label += f"  {path_display}"
        windows.append((window_id, label, path_display or "~"))
    return windows


def zoxide_dirs() -> list[str]:
    return [tilde(path) for path in run("zoxide", "query", "-l")]


def print_items(rows: Iterable[tuple[str, str, str, str]]) -> None:
    for display, target, kind, preview in rows:
        print(f"{display}\t{target}\t{kind}\t{preview}")


if MODE == "has-projects":
    raise SystemExit(0 if load_project_roots() else 1)

if MODE == "has-windows":
    raise SystemExit(0 if tmux_windows() else 1)

seen: set[str] = set()
items: list[tuple[str, str, str, str]] = []

if MODE == "sessions":
    for session in run("sesh", "list", "-t"):
        add(session, "session", seen, items)
elif MODE == "windows":
    for window_id, label, preview in tmux_windows():
        add(window_id, "window", seen, items, display=label, preview=preview)
elif MODE == "zoxide":
    for path in zoxide_dirs():
        add(path, "zoxide", seen, items)
elif MODE == "projects":
    for path in project_dirs():
        add(path, "project", seen, items)
else:
    raise SystemExit(f"unknown mode: {MODE}")

print_items(items)
