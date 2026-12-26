-- Linux keeps the user's Xcode dark palette independently of desktop themes.
local M = {}
function M.detect()
    return "dark"
end
function M.sync()
    if vim.o.background == "dark" and vim.g.colors_name == "xcode-dark" then
        return false
    end
    vim.o.background = "dark"
    vim.cmd.colorscheme "xcode-dark"
    if vim.g.transparent_background then
        require("custom.transparency").ColorMyPencils()
    end
    return true
end
function M.setup()
    vim.api.nvim_create_user_command("AppearanceSync", M.sync, {
        desc = "Restore the Xcode dark colorscheme",
    })
    local group = vim.api.nvim_create_augroup("SystemAppearance", { clear = true })
    vim.api.nvim_create_autocmd("FocusGained", { group = group, callback = M.sync })
    M.sync()
end
return M
