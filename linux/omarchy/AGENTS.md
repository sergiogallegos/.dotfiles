# Omarchy agent workflow

Read the root AGENTS.md. Run the commands below from this directory as the desktop user.

1. Confirm Omarchy and inspect `omarchy theme current`, `omarchy bar background` and `hyprctl configerrors` in a running desktop. Keep Papercraft icons, the transparent bar and the user's wallpaper. Reapply with `OMARCHY_THEME_SKIP_BACKGROUND=1 omarchy theme set xcode-light-desktop` only when requested.
2. Run `./inventory.sh`. Review ignored local results and `./packages.sh dev`. Compare mise tools, global Node packages, Rust components, Mason tools and the available Cargo, .NET and Python user tools. Review individual candidates before adding public names. Omit drivers, boot configuration, employer-specific packages and hardware overrides.
3. Compare `./restore.py` with the live machine. Use `--desktop-only` if editor tooling is unavailable. Do not apply a restore to capture updates. Compare the corresponding files directly. Keep the generic desktop widget IDs, remove local clock cities and idle policies, and retain the editor path placeholders. Keep both Xcode theme directories together.
4. Update files.txt for every change to the template file list. A new entry must be a regular file beneath home/. Keep Bash additions separate. Avoid changes to system-owned Omarchy files.
5. Run `shellcheck inventory.sh packages.sh`, then from the repo root run `python3 tools/test_linux.py` and, with the Node and Rust dependencies, `python3 tools/test_linux.py --full`. After a live change verify relevant app settings and report any differences that remain.
