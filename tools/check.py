#!/usr/bin/env python3
"""Check the Git index (or a named commit) without printing suspect values."""
import argparse
import json
from pathlib import Path, PurePosixPath
import re
import subprocess
import tomllib

root = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--ref", help="check a commit instead of staged files")
args = parser.parse_args()


def git(*args):
    return subprocess.check_output(["git", *args], cwd=root)


tree = git("rev-parse", "--verify", "--end-of-options", args.ref + "^{tree}") if args.ref else git("write-tree")
records = git("ls-tree", "-rz", tree.strip().decode()).split(b"\0")
files = {}
errors = []
bad_path = re.compile(
    r"(^|/)(\.local|\.private|\.ssh|\.aws|\.gnupg|\.env[^/]*|\.kube|\.netrc|\.npmrc|\.gitconfig|\.codex|\.claude|"
    r"id_rsa|id_ed25519|credentials[^/]*|secrets?[^/]*|.*\.(?:pem|key|pfx|p12|log|bak|db|sqlite|sublime_session))($|/)", re.I)
rules = {
    "key material": r"-----BEGIN [A-Z ]*PRIVATE KEY-----|\b(?:AKIA|ASIA)[A-Z0-9]{16}\b",
    "access token": r"\b(?:gh[pousr]_|github_pat_|sk-(?:proj-)?|xox[baprs]-)[A-Za-z0-9_-]{20,}",
    "credential assignment": r'''(?i)\b(?:api[_-]?key|password|passwd|secret|access[_-]?token|auth[_-]?token)\b["']?\s*[:=]\s*["']?[^\s"'{}]{5,}''',
    "authenticated URL": r"https?://[^/\s:@]+:[^/\s@]+@",
    "home path": r"(?i)(?<![a-z0-9_])(?:/(?:home|users)/[\w.-]+|[a-z]:[\\/]+users[\\/]+[\w.-]+)",
    "email": r"\b[\w.+-]+@[\w.-]+\.[a-zA-Z]{2,}\b",
    "private IPv4": r"\b(?:10\.\d+|192\.168|172\.(?:1[6-9]|2\d|3[01]))\.\d+\.\d+\b",
}
for record in records:
    if not record:
        continue
    meta, name = record.decode().split("\t", 1)
    mode, _, oid = meta.split()
    permitted_launcher = name in {
        "linux/omarchy/home/.local/bin/subl",
        "linux/omarchy/home/.local/share/applications/sublime_text.desktop",
    }
    if mode not in ("100644", "100755") or (bad_path.search(name) and not permitted_launcher):
        errors.append(f"{name} restricted path or mode")
        continue
    data = git("cat-file", "blob", oid)
    if len(data) > 512000 or b"\0" in data:
        errors.append(f"{name} binary or oversized file")
        continue
    try:
        text = data.decode("utf8")
        files[name] = text
        if name.endswith((".json", ".sublime-settings")):
            json.loads(text)
        if name.endswith(".toml"):
            tomllib.loads(text)
    except (ValueError, UnicodeError):
        errors.append(f"{name} invalid text or structured data")
        continue
    for reason, regex in rules.items():
        hit = re.search(regex, text)
        if hit:
            line = text.count("\n", 0, hit.start()) + 1
            errors.append(f"{name} line {line} possible {reason}")

prefix = "linux/omarchy/"
listed = files.get(prefix + "files.txt", "").splitlines()
actual = sorted(name[len(prefix):] for name in files if name.startswith(prefix + "home/"))
if not actual or sorted(listed) != actual:
    errors.append("Linux files.txt must exactly match the tracked home templates")
seen = set()
for name, text in files.items():
    if name.startswith(prefix + "packages/") or name in (prefix+"npm.txt", prefix+"mason.txt", "windows/packages.txt"):
        for line in text.splitlines():
            if line.startswith("#") and name == "windows/packages.txt":
                continue
            if not re.fullmatch(r"[a-zA-Z0-9][a-zA-Z0-9+._@-]*", line):
                errors.append(f"{name} invalid package ID")
            key = (str(PurePosixPath(name).parent) if name.startswith(prefix + "packages/") else name, line)
            if key in seen:
                errors.append(f"{name} duplicate package ID")
            seen.add(key)
    if name == "macos/Brewfile":
        for line in text.splitlines():
            if line and not line.startswith("#") and not re.fullmatch(r'(brew|cask) "[a-z0-9][a-z0-9+._@-]*"', line):
                errors.append("macos/Brewfile unexpected entry")
if errors:
    raise SystemExit("\n".join(errors))
print(f"Checked {len(files)} tracked text files and {len(actual)} Linux templates. Review the diff manually too.")
