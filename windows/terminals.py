"""Merge appearance settings only. Requires Python 3.11+ and strict JSON."""
import argparse
import json
import os
import tempfile
from pathlib import Path
from uuid import uuid4

HERE = Path(__file__).resolve().parent


def rex_config(text):
    lines = text.splitlines()
    root = True
    positions = {}
    for i, line in enumerate(lines):
        if line.strip().startswith("["):
            root = line.strip() == "[]"
        elif root and "=" in line:
            positions[line.split("=", 1)[0].strip()] = i
    missing = []
    for line in (HERE / "config/rex/config.ini").read_text().splitlines():
        key = line.split("=", 1)[0].strip()
        if key in positions:
            lines[positions[key]] = line
        else:
            missing.append(line)
    if missing:
        lines.extend(([] if root else ["[]"]) + missing)
    return "\n".join(lines) + "\n"


def unique(pairs):
    obj = dict(pairs)
    if len(obj) != len(pairs):
        raise ValueError("Duplicate JSON keys")
    return obj


def terminal_config(text):
    data = json.loads(text, object_pairs_hook=unique)
    snippet = json.loads((HERE / "snippets/terminal.json").read_text())
    profiles = data["profiles"]
    defaults = profiles.setdefault("defaults", {})
    for key, value in snippet["profiles"]["defaults"].items():
        if key == "font":
            defaults.setdefault(key, {}).update(value)
        else:
            defaults[key] = value
    for profile in profiles.get("list", []):
        if profile.get("name") == "Windows PowerShell":
            for key in ("face", "weight", "size"):
                profile.get("font", {}).pop(key, None)
            if profile.get("font") == {}:
                del profile["font"]
            profile.pop("colorScheme", None)
    scheme = snippet["schemes"][0]
    schemes = data.setdefault("schemes", [])
    for item in schemes:
        if item["name"] == scheme["name"]:
            item.update(scheme)
            break
    else:
        schemes.append(scheme)
    if data == json.loads(text):
        return text
    return json.dumps(data, ensure_ascii=False, indent=4) + "\n"


def restore(base, apply=False):
    rex = base / "Superlogical/Rex"
    wt = base / "Packages/Microsoft.WindowsTerminal_8wekyb3d8bbwe/LocalState/settings.json"
    palette = Path("palettes/xcode_personal.ini")
    plans = []
    if (rex / "config.ini").is_file():
        plans.extend([(rex / palette, lambda _: (HERE / "config/rex" / palette).read_text()),
                      (rex / "config.ini", rex_config)])
    if wt.is_file():
        plans.append((wt, terminal_config))
    if not plans:
        raise FileNotFoundError("Open Rex or Windows Terminal once before restoring")
    changes = []
    for path, render in plans:
        if path.is_symlink() or not path.resolve().is_relative_to(base.resolve()):
            raise ValueError(f"Unexpected destination {path}")
        old = path.read_bytes() if path.exists() else None
        text = (old or b"").decode("utf-8-sig").replace("\r\n", "\n")
        new = render(text)
        if new == text:
            print("Unchanged", path)
            continue
        print("Back up and merge" if old is not None else "Create", path)
        changes.append((path, old, new))
    if not apply:
        return
    for path, old, new in changes:
        path.parent.mkdir(parents=True, exist_ok=True)
        if old is not None:
            backup = path.with_name(path.name + ".bak-" + uuid4().hex)
            with backup.open("xb") as stream:
                stream.write(old)
            print("Backup", backup)
        with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as temp:
            temp.write(new.encode("utf-8"))
        staged = Path(temp.name)
        try:
            if (path.read_bytes() if path.exists() else None) != old:
                raise RuntimeError(f"Changed during restore: {path}")
            staged.replace(path)
        finally:
            staged.unlink(missing_ok=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    restore(Path(os.environ["LOCALAPPDATA"]), parser.parse_args().apply)
