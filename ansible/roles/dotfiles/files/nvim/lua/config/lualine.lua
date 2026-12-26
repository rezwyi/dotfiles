local M = {}

function M.opts(theme)
  local gitstatus = require("config.gitstatus")
  local theme_name = theme

  if not theme_name then
    local current = require("config.theme").themes[vim.g.dotfiles_nvim_theme or "solarized-light"]
    theme_name = current and current.lualine or "auto"
  end

  return {
    options = {
      theme = theme_name,
      globalstatus = true,
      component_separators = { left = "|", right = "|" },
      section_separators = { left = "", right = "" },
      disabled_filetypes = {
        statusline = {},
        winbar = { "neo-tree" },
      },
    },
    sections = {
      lualine_a = { "mode" },
      lualine_b = {
        {
          gitstatus.branch_name,
          icon = "git",
        },
        {
          gitstatus.repo_name,
          cond = function()
            return gitstatus.repo_name() ~= ""
          end,
        },
        {
          gitstatus.origin_status,
          cond = function()
            return gitstatus.origin_status() ~= ""
          end,
        },
        "diff",
        "diagnostics",
      },
      lualine_c = {
        { "filename", path = 1 },
      },
      lualine_x = { "encoding", "fileformat", "filetype" },
      lualine_y = { "progress" },
      lualine_z = { "location" },
    },
  }
end

function M.setup(theme)
  require("lualine").setup(M.opts(theme))
end

return M
