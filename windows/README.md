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

- [Core](packages.txt) installs Git, PowerShell, Windows Terminal, WezTerm, VS Code, Sublime Text and Neovim.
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

- [VS Code](snippets/vscode.json) contains font and minimap preferences for `$env:APPDATA/Code/User/settings.json`. Iosevka Term is optional.
- [Neovim](snippets/nvim.lua) contains editor options for `$env:LOCALAPPDATA/nvim/init.lua`. Set the leader before loading plugins.

## Rex and Windows Terminal

Install Rex separately. Open each terminal once to create its settings, then
close it when convenient. Run from this directory with PowerShell 7 and Python 3.11+.

~~~powershell
./fonts.ps1
python test_terminals.py
python terminals.py
~~~

After preview, run `./fonts.ps1 -Apply` and `python terminals.py --apply`.
The font script downloads the original Android Droid Sans Mono into ignored
storage, checks its SHA-256 and registers it for the current user if missing.
Reopen the apps to check the font and spacing.

The merge skips apps without a settings file. It applies [Rex preferences](config/rex/config.ini)
and a personal Xcode palette under LocalAppData/Superlogical/Rex. The
[Windows Terminal snippet](snippets/terminal.json) targets the stable Store
edition, sets profile defaults and removes font face, weight, size and scheme
overrides from profiles named Windows PowerShell. Other profiles retain their
overrides. The script rewrites JSON formatting and requires strict JSON.
For commented settings, merge the snippet manually after making a backup.

Both terminals use Droid Sans Mono Regular 14 and the macOS Ghostty ANSI colors.
Rex uses a steady caret, 1.05 line height and its built-in icon fallback.
Run the preview again to verify. To roll back, close the apps and copy each
printed private backup over its original file. Remove the personal palette if
newly created. Uninstall the font in Windows Settings only if newly installed.

## Sublime Text 4

Core includes Sublime Text. For just this editor, run
`winget install --id SublimeHQ.SublimeText.4 --exact --source winget --no-upgrade`.
Add the folder containing `subl.exe` (normally `%ProgramFiles%\Sublime Text`) to your
user Path in Windows Environment Variables. Reopen your terminal and run
`subl --version` and `subl .` to open the current directory.

Install Package Control from Sublime's Tools menu, then close Sublime.
With Node.js, npm and a stable Rust toolchain available, install any missing tools
and preview the settings from this directory.

~~~powershell
rustup component add rust-analyzer rustfmt clippy rust-src
npm.cmd install --global typescript typescript-language-server pyright prettier
./configs.ps1 -Sublime
./configs.ps1 -Sublime -Apply
~~~

The Sublime switch selects only the seven editor settings under
`$env:APPDATA/Sublime Text/Packages/User`. The same conflict and backup rules
apply. If Package Control has already created its settings file, merge the
installed package names into it. Restart and verify Alabaster Color Scheme,
JsPrettier and LSP. Hide the minimap and Open Files section using the View menu.
Keep tabs and the status bar visible. Install Cascadia Mono if missing.

The [renderer](sublime.ps1) uses the [macOS templates](../macos/home/Library/Application%20Support/Sublime%20Text/Packages/User)
shared in appearance and behavior with Linux. It resolves Windows executable paths
and selects the global Prettier JavaScript entry point for TypeScript and TSX.
Formatting on save requires a Prettier config for those files. Rust uses LSP formatting.

Run `./test.ps1 -Sublime` with the tools installed to test in a temporary directory.
Native checks covered the launcher, plugin loading and settings restore.
Language servers still need verification in real projects.

## Optional Visual Studio setup

Use Visual Studio Installer for Community and select only the workloads needed. The reviewed machine has these workload IDs with the prefix `Microsoft.VisualStudio.Workload.` including `NativeDesktop`, `ManagedDesktop`, `NetWeb`, `NativeGame`, `NativeCrossPlat` and `Python`. Windows SDK headers for builds 22621 and 26100 were present. Choose SDKs to match the project. WSL distributions and vendor tools are managed separately.

## Audit and test

Run `./inventory.ps1` to refresh the ignored `../.local/windows/winget.json` and `candidates.txt`. Compare IDs against the two WinGet lists. Keep raw exports, personal paths, credentials, licensing and work software out of Git.

Native review used PowerShell 7.6 and WinGet 1.29. All listed WinGet IDs appeared in the public-source export. Extension IDs were checked against local extension directories. Package and extension restores were previewed only. Run `./test.ps1` to exercise config preview, creation, conflict handling, backup and repeated application in a temporary directory.
