vim.opt.clipboard = "unnamedplus"
-- Preserve this machine's Wayland + OSC 52 support for SSH/tmux/Herdr.
require("custom.remote_clipboard").setup()
