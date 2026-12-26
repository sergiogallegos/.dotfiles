# Windows workstation

**Pending native inventory.** This profile is ready for PowerShell 7 and WinGet. The reviewed list starts empty. Scripts were exercised with sample WinGet output on Linux.

From this directory on Windows, run the inventory and preview.

```powershell
./inventory.ps1
./restore.ps1
```

Review the ignored `../.local/windows/candidates.txt`. Add selected public WinGet IDs to [packages.txt](packages.txt), one per line. Keep the original export local. Review software that WinGet could not identify separately. Verify package IDs against the public winget source.

Run `./restore.ps1 -Apply` for an approved list. It requests exact IDs without upgrading existing applications. Confirm installation with `winget list`. Installer prompts may require interaction. The script stops on WinGet failures and never removes software.

Capture portable PowerShell, Windows Terminal, editor and build settings individually on the actual machine. Use a separate WSL profile for Linux tools. Keep vendor portals, PLC projects, activation and hardware configuration private.
