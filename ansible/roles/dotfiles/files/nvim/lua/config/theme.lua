local M = {}

M.themes = {
  ["solarized-dark"] = {
    colorscheme = "solarized",
    background = "dark",
    lualine = "solarized_dark",
  },
  ["solarized-light"] = {
    colorscheme = "solarized",
    background = "light",
    lualine = "solarized_light",
  },
  catppuccin = {
    colorscheme = "catppuccin",
    background = "dark",
    lualine = "auto",
  },
  tokyonight = {
    colorscheme = "tokyonight-night",
    background = "dark",
    lualine = "auto",
  },
  kanagawa = {
    colorscheme = "kanagawa",
    background = "dark",
    lualine = "auto",
  },
}

function M.apply(name)
  local theme = M.themes[name] or M.themes["solarized-light"]
  vim.g.dotfiles_nvim_theme = name
  vim.o.background = theme.background

  if theme.colorscheme == "solarized" then
    vim.g.solarized_contrast = true
    vim.g.solarized_borders = true
    require("solarized").set()
  else
    vim.cmd.colorscheme(theme.colorscheme)
  end

  if package.loaded["lualine"] then
    require("config.lualine").setup(theme.lualine)
  end
end

function M.complete()
  return vim.tbl_keys(M.themes)
end

return M
