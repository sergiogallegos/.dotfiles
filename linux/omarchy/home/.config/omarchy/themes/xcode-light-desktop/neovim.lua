return {
  {
    name = "xcode-dark-local",
    dir = vim.fn.expand("~/.config/omarchy/themes/xcode-dark/neovim"),
    lazy = false,
    priority = 1000,
  },
  {
    "LazyVim/LazyVim",
    opts = { colorscheme = "xcode-dark" },
  },
}
