#!/usr/bin/env python3
"""Preview or restore the files explicitly listed in files.txt."""
import argparse
import json
import re
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent


def command(name):
    path = shutil.which(name)
    if not path:
        raise SystemExit(f"Missing {name}. Install it or use --desktop-only.")
    if "/mise/shims/" in path:
        path = subprocess.check_output(["mise", "which", name], text=True).strip()
    return Path(path)


def paths(home):
    node = Path(subprocess.check_output(["node", "-p", "process.execPath"], text=True).strip())
    values = {"@HOME@": home, "@NODE@": node, "@NODE_BIN@": node.parent,
              "@RUST-ANALYZER@": command("rust-analyzer")}
    for name in ("pyright-langserver", "typescript-language-server"):
        script = command(name).resolve()
        if script.suffix not in (".js", ".mjs", ".cjs"):
            raise SystemExit(f"Expected a Node script for {name}, got {script}")
        values[f"@{name.upper()}@"] = script
    return values


def shell_layout(home, text):
    # Preserve local idle rules, world clocks and unrelated shell preferences.
    dest = home / ".config/omarchy/shell.json"
    if not dest.exists():
        return text
    current = json.loads(dest.read_text())
    public = json.loads(text)
    previous = current.get("bar", {}).get("layout", {})
    for section, widgets in public["bar"]["layout"].items():
        old = {item["id"]: item for item in previous.get(section, []) if isinstance(item, dict) and "id" in item}
        for i, widget in enumerate(widgets):
            widgets[i] = {**old.get(widget["id"], {}), **widget}
    current["bar"] = {**current.get("bar", {}), **public["bar"]}
    current["dock"] = {**current.get("dock", {}), **public["dock"]}
    return json.dumps(current, indent=2, ensure_ascii=False) + "\n"


def plan(home, desktop):
    replacements = {}
    # Respect existing, user-namespaced clones of the same widgets.
    plugins = home / ".config/omarchy/plugins"
    aliases = {}
    if re.fullmatch(r"[a-z][a-z0-9_-]*", home.name):
        for widget in ("active-window", "audio"):
            local = f"{home.name}.{widget}"
            manifest = plugins / local / "manifest.json"
            if manifest.is_file() and manifest.resolve() == manifest:
                info = json.loads(manifest.read_text())
                if info.get("omarchy", {}).get("clonedFrom") == "omarchy." + widget:
                    aliases["desktop." + widget] = local
    for entry in (ROOT / "files.txt").read_text().splitlines():
        rel = Path(entry).relative_to("home")
        if ".." in rel.parts or rel.is_absolute():
            raise SystemExit(f"Unsafe entry {entry}")
        source = ROOT / entry
        if source.resolve() != source:
            raise SystemExit(f"Unexpected symlink {source}")
        text = source.read_text()
        if "plugins" in rel.parts or rel.name == "shell.json":
            for public, local in aliases.items():
                rel = Path(str(rel).replace(public, local))
                text = text.replace(public, local)
        if rel == Path(".config/omarchy/shell.json"):
            text = shell_layout(home, text)
        if "sublime-text" in rel.parts or rel.name in ("subl", "sublime_text.desktop"):
            if desktop:
                continue
            if not replacements:
                command("node")
                replacements = paths(home)
            for key, value in replacements.items():
                text = text.replace(key, str(value))
        if re.search(r"@[A-Z][A-Z_-]+@", text):
            raise SystemExit(f"Unresolved variable in {rel}")
        yield rel, text.encode(), source.stat().st_mode & 0o777


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true", help="write files after backing up conflicts")
    parser.add_argument("--desktop-only", action="store_true", help="skip Sublime settings and launcher")
    parser.add_argument("--target", type=Path, default=Path.home(), help="restore into this home directory")
    args = parser.parse_args()
    if args.apply and os.geteuid() == 0:
        parser.error("Run as your desktop user")
    home = args.target.resolve()
    changes = []
    for rel, data, mode in plan(home, args.desktop_only):
        dest = home / rel
        if dest.is_symlink() or dest.parent.resolve() != dest.parent:
            raise SystemExit(f"Refusing to overwrite through symlink {dest}")
        if dest.exists():
            if not dest.is_file():
                raise SystemExit(f"Expected a file at {dest}")
            if dest.read_bytes() == data and (dest.stat().st_mode & 0o111) == (mode & 0o111):
                continue
            mode = (dest.stat().st_mode & 0o666) | (mode & 0o111)
        print("replace" if dest.exists() else "create", rel)
        changes.append((rel, data, mode))

    print(len(changes), "changes" if args.apply else "proposed changes")
    if not args.apply or not changes:
        return
    state = home / ".local/state/dotfiles"
    if state.resolve() != state:
        raise SystemExit("Backup directory contains a symlink")
    state.mkdir(mode=0o700, parents=True, exist_ok=True)
    backup = Path(tempfile.mkdtemp(dir=state, prefix="backup-"))
    print("Backup", backup)
    for rel, _, _ in changes:
        dest = home / rel
        if dest.exists():
            (backup / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(dest, backup / rel)
        else:
            with (backup / "created.txt").open("a") as created:
                print(rel, file=created)
    for rel, data, mode in changes:
        dest = home / rel
        dest.parent.mkdir(parents=True, exist_ok=True)
        with tempfile.NamedTemporaryFile(dir=dest.parent, delete=False) as tmp:
            tmp.write(data)
            os.fchmod(tmp.fileno(), mode)
        os.replace(tmp.name, dest)


if __name__ == "__main__":
    main()
