# Engineering workstation dotfiles

One public repository for three operating systems. Each profile records what a local agent can verify, what to reinstall, and which preferences to keep private.

| Host | Start here | Current coverage |
| --- | --- | --- |
| Arch Linux with Omarchy | [Linux setup](linux/omarchy/README.md) | Desktop, terminals, editor settings, languages and developer packages. Restore tested in a disposable home. |
| Windows | [Windows setup](windows/README.md) | PowerShell inventory and WinGet restore. Waiting for the first Windows review. |
| macOS | [macOS setup](macos/README.md) | Reviewed Homebrew tools, Sublime Text, Zsh, terminals and editor settings. Restore tested in a temporary home on Apple Silicon. |

## Give a local agent a task

Open the repository on the computer you want to inspect. Start with one of these requests.

> Read AGENTS.md. Audit this machine and compare it with its profile. Show missing tools, local changes and safe additions. Leave the machine and Git history unchanged.

> Read AGENTS.md. Update only this OS profile from the current machine. Keep private information local, test the restore, and show me the staged diff before publishing.

> Read AGENTS.md. Set up this new machine from its profile. Start with a dry run, explain any conflicts and preserve my local settings. Apply the reviewed choices, then verify them.

## What travels between machines

The public tree holds portable templates, approved package names and setup instructions. Raw inventories stay under the ignored directory `.local/`. Keep secrets, paid software installers, activation details, wallpapers, personal files, work projects and machine-specific overrides in separate private storage.

Use Python 3.11+ for the repository checks. Run `python3 tools/check.py` after staging selected paths, then inspect `git diff --cached`. The check examines the Git index and reports file names and rule matches without printing suspect values. It cannot establish that every file is safe to publish.

The [2022 tree](https://github.com/sergiogallegos/.dotfiles/tree/2fa6ab45b806a3802f8980d6c31f5c52faaa0774) preserves the earlier screenshots, shell files and linked projects. The [old Homebrew list](macos/homebrew-2022.txt) is historical reference only. A normal clone needs no submodules.
