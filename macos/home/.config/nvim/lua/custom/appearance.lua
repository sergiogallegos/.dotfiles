local M = {}

-- Keep Neovim dark regardless of the terminal or macOS appearance.
function M.detect()
    return "dark"
end

function M.sync()
    local mode = M.detect()
    local colorscheme = "xcode-dark"

    if vim.o.background == mode and vim.g.colors_name == colorscheme then
        return false
    end

    vim.o.background = mode
    vim.cmd.colorscheme(colorscheme)
    return true
end

function M.setup()
    local group = vim.api.nvim_create_augroup("SystemAppearance", { clear = true })

    vim.api.nvim_create_user_command("AppearanceSync", M.sync, {
        desc = "Restore the Xcode dark theme",
    })

    vim.api.nvim_create_autocmd("FocusGained", {
        group = group,
        callback = M.sync,
        desc = "Restore dark colors when Neovim regains focus",
    })
end

return M
