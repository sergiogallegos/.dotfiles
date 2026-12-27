# Windows agent workflow

For Rex and Windows Terminal appearance, follow the README font and terminal
previews. Keep the custom palette aligned with macOS Ghostty Xcode-Dark.
Run `python test_terminals.py` before merging. Keep full app settings, backups
and downloaded fonts outside the public tree.

Read the root AGENTS.md and this directory's README. Confirm native Windows with PowerShell 7. Check Git and WinGet availability. Use full PowerShell command names.

- Audit with `./inventory.ps1`. Compare candidates against packages.txt. Review Visual Studio workloads, Windows SDKs, .NET, Git, CMake, Rust, Python, Node and editor extensions separately. Record public product and component IDs only.
- Keep industrial, VPN, domain, private feed, license and credential details out of Git. Check Terminal profiles for personal paths, connection commands and machine IDs. Extract selected preferences instead of copying whole profiles.
- Before adding config restores, implement preview, per-file backups and isolated tests. Use native environment locations like `$env:APPDATA` and `$HOME`. Never run a full install to audit the machine.
- Preview with `./restore.ps1`. During an authorized restore run with `-Apply` and verify individual packages. Record native test coverage, then run the root public-data checks.
