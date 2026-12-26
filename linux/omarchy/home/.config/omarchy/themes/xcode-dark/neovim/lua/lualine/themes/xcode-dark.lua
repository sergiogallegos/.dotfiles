local colors = require("xcode_dark.palette")
local background = colors.background
local foreground = colors.foreground
local inactive = { fg = colors.comments, bg = colors.cursor_line }
local function section(accent)
  return {
    a = { fg = background, bg = accent, gui = "bold" },
    b = { fg = foreground, bg = colors.selection },
    c = { fg = foreground, bg = background },
  }
end
return {
  normal = section(colors.declarations),
  insert = section(colors.success),
  visual = section(colors.keywords),
  replace = section(colors.error),
  command = section(colors.macros),
  terminal = section(colors.system_identifiers),
  inactive = { a = inactive, b = inactive, c = inactive },
}
