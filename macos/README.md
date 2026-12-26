# macOS workstation

**Pending native inventory.** The [2022 Homebrew list](homebrew-2022.txt) includes old dependencies. Use it only for comparison. The [Brewfile](Brewfile) starts empty until a Mac has been reviewed.

Run from this directory with Homebrew available on PATH.

```bash
./inventory.sh
./restore.sh
```

Review the ignored formula and cask candidates under `../.local/macos/`. Add approved public entries as `brew "name"` or `cask "name"` in the Brewfile. Review private taps and licensed applications separately. Homebrew leaves can omit explicitly wanted tools that also serve as dependencies.

The preview checks whether the reviewed bundle is satisfied. Missing packages may produce a nonzero exit. After reviewing, run `./restore.sh --apply` to install without requesting upgrades. Verify with another preview. The scripts were tested with simulated Homebrew output on Linux.

Capture the actual editor settings, shell customizations and terminal preferences on the Mac. Store reviewed templates using paths relative to the user's home directory. Leave Keychain, signing identities, account preferences and personal files private.
