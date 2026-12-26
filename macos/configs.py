#!/usr/bin/env python3
"""Preview by default. Only install explicitly listed files."""
import argparse
import json
import os
from pathlib import Path
import shutil
import tempfile

ROOT = Path(__file__).resolve().parent / "home"
SUBLIME = "Library/Application Support/Sublime Text/Packages/User/"
GROUPS = {
    "sublime": [SUBLIME + name + ".sublime-settings" for name in
                ("Preferences", "Package Control", "LSP", "LanguageServers", "Rust", "TypeScript", "TSX")],
    "shell": [".config/zsh/workstation.zsh", ".config/starship.toml"],
    "ghostty": [".config/ghostty/config", ".config/ghostty/themes/Xcode-Dark"],
    "tmux": [".tmux.conf", ".config/tmux/apply-theme.sh"],
    "helix": [".config/helix/config.toml", ".config/helix/languages.toml"],
    "nvim": [".config/nvim/lua/custom/appearance.lua", ".config/nvim/after/ftplugin/typescript.lua",
             ".config/nvim/after/ftplugin/typescriptreact.lua"],
}


def render(src):
    text = src.read_text()
    for tool in ("node", "rust-analyzer", "pyright-langserver", "typescript-language-server"):
        tag = '"@' + tool.upper() + '@"'
        if tag in text:
            exe = shutil.which(tool)
            if not exe:
                raise SystemExit(f"Missing {tool} on PATH. No files written.")
            text = text.replace(tag, json.dumps(os.path.abspath(exe)))
    if src.suffix == ".sublime-settings":
        json.loads(text)
    return text.encode()


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("group", choices=GROUPS)
    cli.add_argument("--apply", action="store_true")
    cli.add_argument("--replace", action="store_true", help="allow full-file replacement with backup")
    args = cli.parse_args()
    home = Path.home().resolve()
    changes = []
    for name in GROUPS[args.group]:
        src, dst = ROOT / name, home / name
        if any(p.is_symlink() for p in (dst, *dst.parents)) or (dst.exists() and not dst.is_file()):
            raise SystemExit(f"Refusing symlink or special path: {name}")
        data = render(src)
        mode = 0o700 if src.stat().st_mode & 0o100 else 0o600
        if dst.exists():
            if data == dst.read_bytes() and (mode == 0o600 or dst.stat().st_mode & 0o100):
                print("same", name)
                continue
            if not args.replace:
                print("keep existing", name)
                continue
            print("back up and replace", name)
        else:
            print("create", name)
        changes.append((dst, data, mode))
    if not args.apply:
        print("Preview only")
        return
    backup = None
    for dst, data, mode in changes:
        dst.parent.mkdir(parents=True, exist_ok=True)
        if dst.exists():
            if not args.replace:
                raise SystemExit("Destination changed since preview")
            if backup is None:
                backup = Path(tempfile.mkdtemp(prefix=".dotfiles-backup-", dir=home))
                print("Backup:", backup)
            old = backup / dst.relative_to(home)
            old.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(dst, old)
        with tempfile.NamedTemporaryFile(dir=dst.parent, delete=False) as stream:
            stream.write(data)
        os.chmod(stream.name, mode)
        os.replace(stream.name, dst)


if __name__ == "__main__":
    main()
