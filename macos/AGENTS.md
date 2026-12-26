# macOS agent workflow

Read the root AGENTS.md and this directory's README. Confirm Darwin, CPU architecture and `brew --prefix`. Resolve local paths dynamically on Apple Silicon and Intel.

- Audit with `./inventory.sh`. Review candidates against Brewfile. Compare with homebrew-2022.txt for context only. Check Xcode tools, SDKs, language managers, editor packages, Zsh and terminal settings on the current Mac.
- Export only selected settings. Never commit whole Library folders, raw plists, Apple IDs, signing details, private taps, license material or histories. Leave existing shell initialization intact.
- Add preview, backups and temporary-directory tests before restoring config files. Verify package changes with `./restore.sh`. Use `--apply` only for a requested installation. Avoid cleanup and unrelated upgrades.
- Document native results separately from simulation. Run the root public-data checks before delivery.
