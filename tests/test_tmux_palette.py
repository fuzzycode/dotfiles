"""Run with: PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s tests -v."""
from __future__ import annotations

import contextlib
import importlib.util
import io
import json
import os
from pathlib import Path
import re
import shlex
import shutil
import subprocess
import sys
import tempfile
import time
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "home/private_dot_config/tmux/scripts/executable_tmux-palette.py"
spec = importlib.util.spec_from_file_location("tmux_palette", SCRIPT)
palette = importlib.util.module_from_spec(spec)
sys.modules[spec.name] = palette
spec.loader.exec_module(palette)


class PaletteTests(unittest.TestCase):
    def test_commands_and_aliases_are_discovered(self):
        with patch.object(palette, "tmux", side_effect=[
            "rename-window (renamew) [-t target-window] new-name\nnew-window (neww) [-d]",
            "zoom=resize-pane -Z\nrename-window=display-message overridden",
        ]):
            entries = {entry.target: entry for entry in palette.commands()}
        self.assertEqual(set(entries), {"rename-window", "new-window", "zoom"})
        self.assertIn("neww", entries["new-window"].label)
        self.assertIn("resize-pane -Z", entries["zoom"].preview)
        self.assertIn("overridden", entries["rename-window"].preview)

    def test_bindings_preserve_case_and_custom_tables(self):
        data = (
            "prefix\tx\tClose pane\tkill-pane\n"
            "prefix\tX\tClose window\tkill-window\n"
            "root\tC-Left\t\tprevious-window\n"
            "custom\tc\tCustom action\tdisplay-message hi\n"
            "copy-mode\ty\tCopy\tsend-keys -X copy-selection\n"
            "copy-mode-vi\ty\tCopy\tsend-keys -X copy-selection\n"
            "root\tMouseDown1Pane\tMouse\tselect-pane\n"
            "root\tDoubleClick1Pane\tMouse\tselect-pane\n"
            "root\tAny\tFallback\tsend-keys\n"
        )
        with patch.object(palette, "tmux", return_value=data):
            entries = palette.bindings()
        self.assertEqual([json.loads(entry.target) for entry in entries], [
            ["prefix", "x"], ["prefix", "X"], ["root", "C-Left"], ["custom", "c"],
        ])
        self.assertIn("previous-window", entries[2].label)

    def test_preview_is_one_tsv_field_and_never_shell_code(self):
        entry = palette.Entry("test", "command", "test\tlabel\x1b", "quote ' $()\nsecond line")
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            palette.print_entries([entry])
        rows = out.getvalue().splitlines()
        self.assertEqual(len(rows), 1)
        fields = rows[0].split("\t")
        self.assertEqual(len(fields), 4)
        self.assertEqual(json.loads(fields[3]), entry.preview)
        preview = io.StringIO()
        with patch.object(palette.subprocess, "run") as run, contextlib.redirect_stdout(preview):
            palette.preview("command", fields[3])
        run.assert_not_called()
        self.assertEqual(preview.getvalue(), entry.preview + "\n")

    def test_session_preview_keeps_paths_as_single_arguments(self):
        path = "/tmp/a 'quoted' directory; $(echo nope)"
        with patch.object(palette.subprocess, "run") as run:
            palette.preview("project", path)
        run.assert_called_once_with(["sesh", "preview", path], check=False)

    def test_command_selection_only_opens_prompt(self):
        entry = palette.Entry("rename-window", "command", "", "")
        with patch.object(palette, "commands", return_value=[entry]), patch.object(palette, "tmux") as tmux:
            palette.open_entry("command", entry.target, "/dev/ttys-test")
        tmux.assert_called_once_with("command-prompt", "-t", "/dev/ttys-test", "-T", "command", "-I", "rename-window ")

    def test_removed_entries_and_missing_client_are_rejected(self):
        with patch.object(palette, "commands", return_value=[]), patch.object(palette, "tmux") as tmux:
            with self.assertRaises(ValueError):
                palette.open_entry("command", "gone", "/dev/tty-test")
            with self.assertRaises(ValueError):
                palette.open_entry("command", "new-window", "")
        tmux.assert_not_called()
        with patch.object(palette, "bindings", return_value=[]), patch.object(palette, "tmux") as tmux:
            with self.assertRaises(ValueError):
                palette.open_entry("binding", '["prefix", "x"]', "/dev/tty-test")
        tmux.assert_not_called()


@unittest.skipUnless(os.name == "posix" and shutil.which("tmux"), "requires tmux on a Unix terminal")
class LiveTmuxTests(unittest.TestCase):
    """Use private sockets and PTYs; never touch the user's running tmux server."""

    def setUp(self):
        import fcntl
        import pty
        import struct
        import termios

        self.temp = tempfile.TemporaryDirectory(prefix="palette-test-")
        self.addCleanup(self.temp.cleanup)
        self.socket = str(Path(self.temp.name) / "socket")
        self.env = dict(os.environ, TMUX=f"{self.socket},0,0", TERM="xterm-256color")
        self.tmux("-f", "/dev/null", "new-session", "-d", "-s", "palette", "-n", "original", "/bin/sh")
        self.addCleanup(lambda: subprocess.run(["tmux", "-S", self.socket, "kill-server"], env=self.env, capture_output=True))
        # This integration uses current tmux list-keys formats and client key replay.
        if "-F format" not in self.tmux("list-commands", "list-keys") or "K" not in self.tmux("list-commands", "send-keys"):
            self.skipTest("requires tmux with list-keys -F and send-keys -K")
        self.tmux("set-option", "-g", "status-keys", "emacs")
        self.terminal_fds = []
        self.output = {}
        self.clients = []
        self.addCleanup(self.close_clients)
        environment = patch.dict(os.environ, self.env)
        environment.start()
        self.addCleanup(environment.stop)

        def attach(session):
            master, slave = pty.openpty()
            fcntl.ioctl(slave, termios.TIOCSWINSZ, struct.pack("HHHH", 35, 140, 0, 0))
            tty = os.ttyname(slave)
            env = {key: value for key, value in self.env.items() if key != "TMUX"}
            process = subprocess.Popen(["tmux", "-S", self.socket, "attach-session", "-t", session],
                                       stdin=slave, stdout=slave, stderr=slave, env=env, start_new_session=True)
            self.terminal_fds.extend([master, slave])
            self.output[master] = bytearray()
            self.clients.append(process)
            self.wait_for(lambda: tty in self.tmux("list-clients", "-F", "#{client_name}"))
            return master, tty
        self.attach = attach
        self.master, self.client = attach("palette")

    def close_clients(self):
        for fd in self.terminal_fds:
            os.close(fd)
        for process in self.clients:
            try:
                process.wait(timeout=1)
            except subprocess.TimeoutExpired:
                process.kill()
                process.wait(timeout=2)

    def tmux(self, *args):
        return subprocess.check_output(["tmux", "-S", self.socket, *args], env=self.env, text=True, timeout=5).strip("\n")

    def wait_for(self, predicate):
        import select
        for _ in range(60):
            for fd in self.terminal_fds[::2]:
                while select.select([fd], [], [], 0)[0]:
                    try:
                        data = os.read(fd, 65536)
                        if not data:
                            break
                        self.output[fd].extend(data)
                    except OSError:
                        break
            if predicate():
                return
            time.sleep(0.1)
        tail = bytes(self.output.get(self.master, b""))[-6000:]
        self.fail(f"Timed out waiting for isolated tmux client: {tail!r}")

    def window_name(self):
        return self.tmux("display-message", "-p", "-t", "palette:0", "#{window_name}")

    def open_prompt(self, name):
        # tmux's command-prompt client can remain alive until the prompt closes.
        mark = len(self.output[self.master])
        process = subprocess.Popen([sys.executable, str(SCRIPT), "open", "command", name, self.client], env=self.env)
        def cleanup():
            if process.poll() is None:
                process.kill()
            process.wait(timeout=3)
        self.addCleanup(cleanup)
        self.wait_for(lambda: name.encode() in self.output[self.master][mark:])
        return process

    def test_command_prompt_waits_for_confirmation(self):
        process = self.open_prompt("rename-window")
        self.assertEqual(self.window_name(), "original")
        os.write(self.master, b"palette-renamed\r")
        self.wait_for(lambda: self.window_name() == "palette-renamed")
        self.assertEqual(process.wait(timeout=5), 0)

    def test_runtime_alias_and_cancellation(self):
        self.tmux("set-option", "-s", "command-alias[90]", "palette-alias=rename-window alias-ran")
        self.assertIn("palette-alias", {entry.target for entry in palette.commands()})
        process = self.open_prompt("palette-alias")
        os.write(self.master, b"\x1b")
        self.assertEqual(process.wait(timeout=5), 0)
        self.assertEqual(self.window_name(), "original")
        # A new alias can be used without changing the picker code.
        process = self.open_prompt("palette-alias")
        os.write(self.master, b"\r")
        self.wait_for(lambda: self.window_name() == "alias-ran")
        self.assertEqual(process.wait(timeout=5), 0)

    def test_binding_targets_invoking_client_including_semicolon(self):
        self.tmux("new-session", "-d", "-s", "other", "-n", "untouched", "/bin/sh")
        self.attach("other")
        for table, key in [("prefix", ";"), ("root", "F12"), ("palette-custom", "x")]:
            with self.subTest(table=table, key=key):
                result = "ran-" + table
                self.tmux("bind-key", "-T", table, key if key != ";" else r"\;", "rename-window", result)
                palette.open_entry("binding", json.dumps([table, key]), self.client)
                self.wait_for(lambda: self.window_name() == result)
                self.assertEqual(self.tmux("display-message", "-p", "-t", "other:0", "#{window_name}"), "untouched")

    @unittest.skipUnless(shutil.which("fzf-tmux") and shutil.which("fzf"), "requires fzf")
    def test_picker_ui_commands_bindings_and_cancel(self):
        scripts = Path(self.temp.name) / "scripts with 'quotes'"
        scripts.mkdir()
        for name in ("sesh-picker.sh", "sesh-ordered-list.py", "tmux-palette.py"):
            script = scripts / name
            script.write_text((SCRIPT.parent / ("executable_" + name)).read_text())
            script.chmod(0o755)
        # Do not inspect the user's sesh/zoxide state in this UI test.
        bin_dir = Path(self.temp.name) / "bin"
        bin_dir.mkdir()
        sesh = bin_dir / "sesh"
        sesh.write_text("#!/bin/sh\ncase \"$1\" in\nlist) tmux list-sessions -F '#{session_name}' ;;\npreview) printf 'Test session preview\\n' ;;\nesac\n")
        sesh.chmod(0o755)
        self.tmux("set-environment", "-g", "PATH", str(bin_dir) + os.pathsep + os.environ["PATH"])
        command = f"PATH={shlex.quote(str(bin_dir))}:$PATH {shlex.quote(str(scripts / 'sesh-picker.sh'))} #{{q:client_name}}"
        self.tmux("bind-key", "s", "run-shell", command)
        self.tmux("bind-key", "-N", "Palette test binding", "F9", "rename-window", "binding-picked")

        def output_since(mark):
            raw = bytes(self.output[self.master][mark:]).decode(errors="replace")
            return re.sub(r"\x1b\[[0-?]*[ -/]*[@-~]", "", raw)

        def open_picker():
            mark = len(self.output[self.master])
            os.write(self.master, b"\x02s")
            self.wait_for(lambda: "commands" in output_since(mark) and "bindings" in output_since(mark))

        open_picker()
        mark = len(self.output[self.master])
        os.write(self.master, b"\x0b")  # Ctrl-K: commands
        self.wait_for(lambda: "attach-session" in output_since(mark))
        os.write(self.master, b"rename-window")
        self.wait_for(lambda: "rename-window" in output_since(mark))
        mark = len(self.output[self.master])
        os.write(self.master, b"\r")
        self.wait_for(lambda: re.search(r": ?rename-window", output_since(mark)))
        self.assertEqual(self.window_name(), "original")
        os.write(self.master, b"command-picked\r")
        self.wait_for(lambda: self.window_name() == "command-picked")

        open_picker()
        mark = len(self.output[self.master])
        os.write(self.master, b"\x02")  # Ctrl-B inside the popup: bindings
        self.wait_for(lambda: "Prefix +" in output_since(mark))
        os.write(self.master, b"Palette test binding")
        self.wait_for(lambda: "Palette test binding" in output_since(mark))
        os.write(self.master, b"\r")
        self.wait_for(lambda: self.window_name() == "binding-picked")

        open_picker()
        os.write(self.master, b"\x1b")
        # A command prompt can open again after the cancelled popup is gone.
        process = self.open_prompt("rename-window")
        os.write(self.master, b"\x1b")
        self.assertEqual(process.wait(timeout=5), 0)
        self.assertEqual(self.window_name(), "binding-picked")

    def test_multiline_plugin_binding_is_discovered_and_replayed(self):
        self.tmux("bind-key", "-T", "prefix", "-N", "Plugin note\nsecond line", "F10", "set-option", "-g", "@palette-test", "value\nwith 'quotes' and $(not-a-shell)")
        target = json.dumps(["prefix", "F10"])
        entry = next(entry for entry in palette.bindings() if entry.target == target)
        self.assertIn("Plugin note second line", entry.preview)
        palette.open_entry("binding", target, self.client)
        self.wait_for(lambda: self.tmux("show-option", "-gqv", "@palette-test") == "value\nwith 'quotes' and $(not-a-shell)")


if __name__ == "__main__":
    unittest.main()
