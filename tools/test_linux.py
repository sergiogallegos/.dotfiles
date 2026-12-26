"""Exercise restore in an isolated home. Requires Python 3.11+ and Linux."""
import json
from pathlib import Path
import subprocess
import sys
import tempfile

profile = Path(__file__).resolve().parents[1] / "linux/omarchy"
with tempfile.TemporaryDirectory() as temp:
    home = Path(temp) / "demo"
    shell = home / ".config/omarchy/shell.json"
    shell.parent.mkdir(parents=True)
    sample = {"idle": {"lock": 123}, "bar": {"layout": {"centerEnd": [
        {"id": "omarchy.elsewhen", "cities": [{"name": "Example"}]}]}}}
    shell.write_text(json.dumps(sample))
    original = shell.read_bytes()

    def run(*flags, ok=True):
        cmd = [sys.executable, profile / "restore.py", "--target", home, *flags]
        result = subprocess.run(cmd, capture_output=True, text=True)
        assert (result.returncode == 0) == ok, result.stderr
        return result.stdout

    flags = [] if "--full" in sys.argv else ["--desktop-only"]
    assert "replace .config/omarchy/shell.json" in run(*flags)
    assert shell.read_bytes() == original and not (home / ".local").exists()
    run(*flags, "--apply")
    saved = next((home / ".local/state/dotfiles").glob("backup-*"))
    assert (saved / shell.relative_to(home)).read_bytes() == original
    after = json.loads(shell.read_text())
    assert after["idle"] == sample["idle"]
    assert after["bar"]["layout"]["centerEnd"][0]["cities"][0]["name"] == "Example"
    assert "0 changes" in run(*flags, "--apply")
    assert (home / ".local/bin/subl").exists() == (not flags)
    ghostty = home / ".config/ghostty/config"
    ghostty.unlink()
    ghostty.symlink_to(shell)
    run(*flags, "--apply", ok=False)
    assert json.loads(shell.read_text()) == after
print("Passed preview, backup, restore, local preferences, repeat run and symlink checks.")
