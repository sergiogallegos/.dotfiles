# Omarchy workstation

Xcode Light Desktop uses a transparent bar, adaptive text, Papercraft icons, and dark Ghostty, tmux, Neovim and Sublime palettes. Both Xcode directories are required for the Neovim colors. The custom audio and app-name widgets derive from Omarchy. See [the upstream license](OMARCHY-LICENSE).

## Review an existing computer

From this directory, run the following as your regular user.

```bash
./inventory.sh
./packages.sh dev
./packages.sh desktop
./packages.sh optional
./restore.py --desktop-only
```

The inventory writes package names to ignored `.local/linux/` at the repository root. Review missing and unlisted entries locally. Package groups contain reviewed names. The optional group includes engineering and CAD tools, AI clients, GPU tooling and additional languages. Choose only the ones needed on this computer. OS installation, drivers, firmware and service enablement are separate decisions.

## Set up a fresh installation

1. Install and update Omarchy. Start from a compatible desktop with Git, Python 3.11+ and jq. Review the groups before installing. Run `./packages.sh dev --apply` to add missing development packages via Omarchy. Use the same syntax for other reviewed groups. There is no package removal step.
2. Quit editors and back up local work. Run `./restore.py --desktop-only`, inspect replacements, then add `--apply` to install that selection. This also installs the mise settings, Neovim, terminal configs and theme. It skips Sublime. Compare [bash-extra.sh](bash-extra.sh) with your Bash customizations and merge the desired lines separately.
3. In a fresh shell, review the pinned [mise settings](home/.config/mise/config.toml) and run `mise install` from your home directory. Check `mise current` and `node -p process.execPath`. For a new Rust install select stable with `rustup default stable`. Run `rustup component add rust-analyzer rustfmt clippy rust-src`. Install missing [npm tools](npm.txt) with the user-managed Node environment. TypeScript and its server come from the development group. Check [Mason tools](mason.txt) with Neovim's Mason UI. Keep one active server per language.
4. Restore personal fonts and your wallpaper privately. This setup uses JetBrainsMono Nerd Font, Droid Sans Mono, Cascadia Mono including italics, and optionally SF Pro. Run `fc-cache`, `omarchy icons set papercraft` and `OMARCHY_THEME_SKIP_BACKGROUND=1 omarchy theme set xcode-light-desktop`. Select your wallpaper with `omarchy theme bg set "$HOME/Pictures/wallpaper.png"` using your own file. Verify the bar, focused application label and `hyprctl configerrors`.
5. For Sublime, install its Linux build under `~/.local/opt/sublime_text/` and Package Control. Install Alabaster Color Scheme, LSP and JsPrettier. Put `~/.local/bin` on PATH. Check the local launcher for conflicts with an existing system install. Preview `./restore.py`, then run `./restore.py --apply` if the full scope is correct. Repeat after moving Node. Check `subl --version` and `subl .`. Rust uses Ctrl+S for LSP formatting. TS and TSX require project Prettier settings.

## Recovery and testing

[restore.py](restore.py) writes only the [listed templates](files.txt). It replaces files, merges the bar and dock into existing shell settings, preserves local clock details and reuses matching local widget clones. The layout itself is replaced. Private backup directories under `~/.local/state/dotfiles/` mirror previous files. Copy back only the files you need and review created.txt for new files to remove. Reapply the previous theme after reverting.

Use `./restore.py --target "$(mktemp -d)" --desktop-only --apply` for an isolated file test. The script never runs desktop commands or installs packages. The Linux Neovim snapshot is a local adaptation of [nvim-config](https://github.com/sergiogallegos/nvim-config). Review changes independently before syncing it upstream.
