# Windows engineering workstation

Run these commands from the windows directory in PowerShell 7 on native Windows.
Start with Git and WinGet available. Each restore command previews by default.

## Choose what to restore

~~~powershell
./restore.ps1
./restore.ps1 -Group Toolchains
./restore.ps1 -Group Extensions
./configs.ps1
~~~

Add `-Apply` to each command you want to run. The groups are independent.

- [Core](packages.txt) installs Git, PowerShell, Windows Terminal, WezTerm, VS Code and Neovim.
- [Toolchains](toolchains.txt) installs Go, CMake, .NET SDKs 8 and 10, Node.js, Python 3.12, Rustup and Zig. Review project SDK requirements separately.
- [Extensions](extensions.txt) installs selected VS Code extensions. Open a new shell after installing VS Code so the `code` command is available.

WinGet uses exact IDs from the public winget source with upgrades disabled. An installer can prompt or fail. The script stops on a nonzero exit. Verify individual packages with `winget list --id Git.Git --exact` (substitute the ID), SDKs with `dotnet --list-sdks` and extensions with `code --list-extensions`.

## Settings and rollback

[configs.ps1](configs.ps1) copies three templates. Run from the PowerShell console to target its current-user profile.

| Template | Destination and behavior |
| --- | --- |
| PowerShell | `$PROFILE.CurrentUserCurrentHost` follows redirected Documents folders. Uses PSReadLine history and plugin suggestions. |
| WezTerm | `$HOME/.wezterm.lua` or `WEZTERM_CONFIG_FILE`. Uses PowerShell 7, Fira Code with fallbacks, and an optional WSL menu item. |
| Starship | `$HOME/.config/starship.toml` honors `XDG_CONFIG_HOME` and `STARSHIP_CONFIG`. Optional. Install Starship separately and add `Invoke-Expression (&starship init powershell)` to your local profile to activate it. |

Existing files with different contents are skipped. Merge them manually to retain local overrides.
Preview all replacements with `./configs.ps1 -Replace`. Only use `./configs.ps1 -Replace -Apply` if you want to replace every conflicting file. Each original is saved beside its destination with a unique `.bak-*` suffix. Keep these backups private. To undo a replacement, copy the printed backup path over the original file and reopen the application. For newly created files, remove only the copies you added.

Merge these snippets manually after backing up the destination files. This preserves local profiles, keybindings and plugins.

- [Windows Terminal](snippets/terminal.json) contains appearance settings for `profiles.defaults` and one Gruvbox Dark entry to merge by name into `schemes`. Open Settings → Open JSON file. Leave account, startup and elevation preferences local.
- [VS Code](snippets/vscode.json) contains font and minimap preferences for `$env:APPDATA/Code/User/settings.json`. Iosevka Term is optional.
- [Neovim](snippets/nvim.lua) contains editor options for `$env:LOCALAPPDATA/nvim/init.lua`. Set the leader before loading plugins.

## Optional Visual Studio setup

Use Visual Studio Installer for Community and select only the workloads needed. The reviewed machine has these workload IDs with the prefix `Microsoft.VisualStudio.Workload.` including `NativeDesktop`, `ManagedDesktop`, `NetWeb`, `NativeGame`, `NativeCrossPlat` and `Python`. Windows SDK headers for builds 22621 and 26100 were present. Choose SDKs to match the project. WSL distributions and vendor tools are managed separately.

## Audit and test

Run `./inventory.ps1` to refresh the ignored `../.local/windows/winget.json` and `candidates.txt`. Compare IDs against the two WinGet lists. Keep raw exports, personal paths, credentials, licensing and work software out of Git.

Native review used PowerShell 7.6 and WinGet 1.29. All listed WinGet IDs appeared in the public-source export. Extension IDs were checked against local extension directories. Package and extension restores were previewed only. Run `./test.ps1` to exercise config preview, creation, conflict handling, backup and repeated application in a temporary directory.
