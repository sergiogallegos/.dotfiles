local colors = { ansi = {} }
local section
local path = vim.fn.expand("~/.config/omarchy/themes/xcode-dark/macos-palette.toml")
for _, line in ipairs(vim.fn.readfile(path)) do
  local header = line:match("^%[([^%]]+)%]")
  if header then
    section = header
  else
    local key, value = line:match('^([%w_]+)%s*=%s*"(#[%x]+)"')
    if key and section == "colors" then
      colors[key] = value
    elseif key and section == "colors.ansi" then
      colors.ansi[key] = value
    end
  end
end
return colors
