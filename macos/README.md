# macOS workstation

Reviewed on Apple Silicon in December 2026. The [Brewfile](Brewfile) contains 26 selected packages. The [home](home/) tree mirrors the destination paths of 18 configuration files. Keep the [2022 list](homebrew-2022.txt) for historical comparison only.

## Preview first

Run from `macos/` with Homebrew and Python 3.11+ available. Use the Homebrew prefix reported by this machine. On a new Mac, install the Xcode command line tools before setting up Homebrew.

```sh
./inventory.sh
./restore.sh
python3 configs.py shell
```

Inventory writes formula and cask names to the ignored `../.local/macos/` folder. The bundle check can return nonzero for missing packages. Review the Brewfile before running `./restore.sh --apply` to install missing tools with upgrades disabled. This step does not install the configuration files.

## Choose one group at a time

| Group | Contents and prerequisites |
| --- | --- |
| `sublime` | Sublime Text 4 with Package Control, Cascadia Mono 20, Adaptive, Alabaster Dark, square tabs, line highlight and a 100-column ruler. See setup below. |
| `shell` | Starship and an optional Zsh fragment with history search, fzf previews, eza aliases, Neovim as editor and zoxide on cd. Load once after Homebrew is available. |
| `ghostty` | Install Ghostty and Droid Sans Mono separately. Xcode-Dark, 14 pt, 98% opacity, left Option as Alt and automatic clipboard copy on selection. |
| `tmux` | Ctrl-Space prefix, vi keys, mouse menus and a top status bar. Borders follow system appearance. TPM is optional. Pane capture and automatic session restore are disabled in this template. |
| `helix` | Emacs theme, auto-save and language formatters. Provide Black, clang-format, rustfmt and jq as needed. |
| `nvim` | Overlay only. Start with the separate Neovim checkout that provides the Xcode colorscheme. Review its Git diff before applying. These three files keep dark mode and use two spaces for TS and TSX. |

For example, after setting up the Sublime prerequisites, close Sublime and run the following commands.

```sh
python3 configs.py sublime
python3 configs.py sublime --apply
```

By default, existing files with differences are kept. Inspect conflicts and merge settings by hand to retain local customizations. To intentionally replace **whole files** in one group, preview with `python3 configs.py sublime --replace` and append `--apply` to proceed. Replacements go through a private backup directory under your home folder. Symlinks are refused. Use these commands with the standard macOS home layout only.

For rollback, close the affected app and copy the original files from the printed backup directory to the matching paths under your home. Remove only newly created files identified in the preview. Package installation is independent. Keep backups outside Git.

The shell group leaves `~/.zshrc` intact. On a fresh setup, add the following line once. If you already initialize plugins, merge only the missing parts.

```zsh
source "$HOME/.config/zsh/workstation.zsh"
```

## Sublime Text

Install Sublime Text and Package Control. Use rustup with a stable Rust toolchain and Node.js with npm. Install only missing components in your chosen tool environment.

```sh
rustup component add rust-analyzer rustfmt clippy rust-src
npm install --global typescript typescript-language-server pyright prettier
```

The installer resolves rust-analyzer, Node and both npm language servers from PATH. Use Node-compatible server scripts or symlinks to them. If a version manager supplies shell wrappers, point Node to the package's actual JavaScript entry point. Preview again after changing toolchains.

On launch check Package Control for Alabaster Color Scheme, LSP and JsPrettier. The original Mac had a manual JsPrettier installation. Avoid installing a second copy. Keep the minimap and Open Files section hidden, tabs and status bar visible. Toggle the sidebar as needed. Inlay hints and semantic highlighting are off.

Check Rust format-on-save in a Cargo project and TypeScript or TSX in a project with a Prettier configuration. Unconfigured projects should keep their TypeScript spacing. Language server paths are local, while the appearance matches the Omarchy templates.

## Verification and maintenance

Run `python3 test_configs.py` with the language tools on PATH. The test installs all groups in a disposable home, checks repeat runs, confirms executable paths and exercises conflict handling, backups and symlink refusal. Run the repository checks from the root before publishing.

Native checks covered the existing Homebrew bundle, temporary-home file restore, interactive Zsh, Ghostty validation and isolated tmux startup. A fresh Mac installation, Intel hardware and full editor plugin installation remain untested. The original shell startup, accounts, command histories, editor sessions, terminal captures, private package lists and local project data stay on the machine.
