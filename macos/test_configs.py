"""Use the installed language tools and an isolated home."""
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile

from configs import GROUPS, ROOT, SUBLIME

with tempfile.TemporaryDirectory() as tmp:
    home = Path(tmp)
    env = dict(os.environ, HOME=tmp)

    def run(*args, ok=True):
        result = subprocess.run([sys.executable, str(ROOT.parent / "configs.py"), *args],
                                env=env, capture_output=True, text=True)
        assert (result.returncode == 0) == ok, result.stderr
        return result.stdout

    names = {name for group in GROUPS.values() for name in group}
    assert names == {str(p.relative_to(ROOT)) for p in ROOT.rglob("*") if p.is_file()}
    for group, files in GROUPS.items():
        run(group)
        assert not any((home / f).exists() for f in files)
        run(group, "--apply")
        assert all((home / f).is_file() for f in files)
        assert run(group, "--apply").count("same ") == len(files)
    assert (home / ".config/tmux/apply-theme.sh").stat().st_mode & 0o100
    servers = json.loads((home / SUBLIME / "LanguageServers.sublime-settings").read_text())
    for server in servers.values():
        for arg in server["command"]:
            assert arg == "--stdio" or Path(arg).is_file()
    target = home / ".tmux.conf"
    target.write_text("local")
    run("tmux", "--apply")
    assert target.read_text() == "local"
    run("tmux", "--replace", "--apply")
    assert next(home.glob(".dotfiles-backup-*/.tmux.conf")).read_text() == "local"
    assert target.read_bytes() == (ROOT / ".tmux.conf").read_bytes()
    target.unlink()
    target.symlink_to(home / "other")
    run("tmux", "--replace", "--apply", ok=False)
    assert not (home / "other").exists()
    print(f"Passed: {len(names)} files, preview, install, repeat, conflicts, backup and symlink refusal")
