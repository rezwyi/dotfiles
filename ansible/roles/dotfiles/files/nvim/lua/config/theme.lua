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

-- shaunsingh/solarized.nvim uses #073642 for Identifier in dark mode.
-- Object keys map to @property / Identifier, so they match CursorLine
-- (#073642) and almost disappear on Normal (#002b36).
-- Terraform locals/attribute names come from terraform-ls as
-- @lsp.type.property.terraform, which links to Identifier.
-- Dockerfile ENV/ARG names are captured as @property.dockerfile.
local solarized_dark_key = { fg = "#268bd2", italic = false }
local solarized_dark_key_groups = {
  "@property.yaml",
  "@property.lua",
  "@property.json",
  "@property.terraform",
  "@property.hcl",
  "@property.dockerfile",
  "@variable.member.terraform",
  "@variable.member.hcl",
  "@lsp.type.property.yaml",
  "@lsp.type.property.lua",
  "@lsp.type.property.json",
  "@lsp.type.property.terraform",
  "@lsp.type.property.hcl",
  "@lsp.type.property.terraform-vars",
  "@lsp.type.property.dockerfile",
  "yamlMappingKey",
  "yamlBlockMappingKey",
  "yamlFlowMappingKey",
  "hclAttributeName",
}

-- Solarized renders String in italic, and YAML keys/values are captured as @string.
local yaml_no_italic_groups = {
  "@string.yaml",
  "yamlString",
  "yamlFlowString",
}

local function disable_italic(group)
  local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
  hl.italic = false
  vim.api.nvim_set_hl(0, group, hl)
end

-- Solarized dark surfaces. Bufferline shades Normal toward black, and neo-tree
-- falls back to #141414 / default WinBar #07080d for Explorer tabs.
local solarized_dark_bg = "#002b36"
local solarized_dark_bg_alt = "#073642"
local solarized_dark_shaded_bgs = {
  [0x00171d] = solarized_dark_bg_alt,
  [0x002028] = solarized_dark_bg_alt,
  [0x002731] = solarized_dark_bg_alt,
}
local solarized_dark_shaded_hex = {
  ["#00171d"] = solarized_dark_bg_alt,
  ["#002028"] = solarized_dark_bg_alt,
  ["#002731"] = solarized_dark_bg_alt,
}

local function remap_solarized_dark_color(color)
  if type(color) == "number" then
    return solarized_dark_shaded_bgs[color] or color
  end
  if type(color) == "string" then
    return solarized_dark_shaded_hex[color:lower()] or color
  end
  return color
end

-- solarized.nvim applies colors with `hi clear` and never fires ColorScheme.
-- bufferline therefore keeps the default dark palette it captured at startup
-- (#14161b / #0f1014), and real-icons tab highlights inherit that black bg.
local function refresh_bufferline_highlights()
  if not package.loaded["bufferline"] then
    return
  end

  local ok_config, config = pcall(require, "bufferline.config")
  local ok_highlights, highlights = pcall(require, "bufferline.highlights")
  if not (ok_config and ok_highlights) then
    return
  end

  local current = type(config.get) == "function" and config.get()
  if type(current) ~= "table" or current.user == nil then
    return
  end

  if type(highlights.reset_icon_hl_cache) == "function" then
    highlights.reset_icon_hl_cache()
  end

  local conf = config.update_highlights()
  -- Keep bufferline's derived palette so later icon groups are not created
  -- from the unmapped shaded colors (#002028 / #002731).
  if vim.g.dotfiles_nvim_theme == "solarized-dark" and type(conf) == "table" then
    for _, hl in pairs(conf.highlights or {}) do
      if type(hl) == "table" then
        hl.bg = remap_solarized_dark_color(hl.bg)
        hl.fg = remap_solarized_dark_color(hl.fg)
      end
    end
  end
  highlights.set_all(conf)
end

local function bufferline_icon_parent(name)
  if name:match("Selected$") then
    return "BufferLineBufferSelected"
  end
  if name:match("Inactive$") then
    return "BufferLineBufferVisible"
  end
  return "BufferLineBackground"
end

local function remap_solarized_dark_bufferline_groups()
  for name in pairs(vim.api.nvim_get_hl(0, {})) do
    if type(name) == "string" and name:match("^BufferLine") then
      local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
      vim.api.nvim_set_hl(0, name, {
        fg = (name == "BufferLineIndicatorSelected" or name == "BufferLineTabSelected") and "#b58900"
          or remap_solarized_dark_color(hl.fg),
        bg = remap_solarized_dark_color(hl.bg),
        bold = hl.bold,
        italic = hl.italic,
        default = false,
      })
    end
  end
end

local function paint_bufferline_icon_highlights()
  for name in pairs(vim.api.nvim_get_hl(0, {})) do
    if type(name) == "string" and name:match("^BufferLineRealIconsImage") then
      local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
      local parent = vim.api.nvim_get_hl(0, { name = bufferline_icon_parent(name), link = false })
      if hl.fg then
        vim.api.nvim_set_hl(0, name, {
          fg = hl.fg,
          bg = remap_solarized_dark_color(parent.bg) or parent.bg,
          default = false,
        })
      end
    end
  end
end

-- bufferline creates icon highlight groups while rendering the tabline, after
-- the startup remap. Re-apply the inactive tab surface on every redraw.
local function sync_solarized_dark_bufferline_icons()
  if vim.g.dotfiles_nvim_theme ~= "solarized-dark" then
    return
  end
  remap_solarized_dark_bufferline_groups()
  paint_bufferline_icon_highlights()
end

local function ensure_bufferline_render_hook()
  local render = rawget(_G, "nvim_bufferline")
  if type(render) ~= "function" or render == _G.__dotfiles_nvim_bufferline then
    return
  end

  local wrapped = function(...)
    local str, segments = render(...)
    sync_solarized_dark_bufferline_icons()
    return str, segments
  end
  _G.nvim_bufferline = wrapped
  _G.__dotfiles_nvim_bufferline = wrapped
end

local function apply_solarized_bufferline()
  refresh_bufferline_highlights()
  ensure_bufferline_render_hook()
  paint_bufferline_icon_highlights()
  pcall(vim.cmd.redrawtabline)
end

local function apply_solarized_dark_ui()
  vim.api.nvim_set_hl(0, "WinBar", { fg = "#93a1a1", bg = solarized_dark_bg_alt, bold = true })
  vim.api.nvim_set_hl(0, "WinBarNC", { fg = "#839496", bg = solarized_dark_bg_alt })

  vim.api.nvim_set_hl(0, "NeoTreeTabActive", { fg = "#fdf6e3", bg = solarized_dark_bg, bold = true })
  vim.api.nvim_set_hl(0, "NeoTreeTabInactive", { fg = "#839496", bg = solarized_dark_bg_alt })
  vim.api.nvim_set_hl(0, "NeoTreeTabSeparatorActive", { fg = solarized_dark_bg_alt, bg = solarized_dark_bg })
  vim.api.nvim_set_hl(0, "NeoTreeTabSeparatorInactive", { fg = solarized_dark_bg_alt, bg = solarized_dark_bg_alt })

  apply_solarized_bufferline()
  remap_solarized_dark_bufferline_groups()

  -- Icon groups are created during tabline render from bufferline's parent colors.
  paint_bufferline_icon_highlights()

  -- Kitty draws transparent icon pixels with the placeholder cell background.
  -- A forced Normal bg hides CursorLine and leaves a dark rectangle around the icon.
  for name in pairs(vim.api.nvim_get_hl(0, {})) do
    if type(name) == "string" and name:match("^RealIconsImage") then
      local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
      if hl.fg then
        vim.api.nvim_set_hl(0, name, { fg = hl.fg, default = false })
      end
    end
  end
end

local function apply_highlight_overrides()
  for _, group in ipairs(yaml_no_italic_groups) do
    disable_italic(group)
  end

  local theme_name = vim.g.dotfiles_nvim_theme
  if theme_name == "solarized-light" then
    apply_solarized_bufferline()
    vim.schedule(apply_solarized_bufferline)
    vim.defer_fn(apply_solarized_bufferline, 80)
    vim.defer_fn(apply_solarized_bufferline, 250)
    return
  end

  if theme_name ~= "solarized-dark" then
    return
  end

  for _, group in ipairs(solarized_dark_key_groups) do
    vim.api.nvim_set_hl(0, group, solarized_dark_key)
  end

  -- CursorLineNr uses accent #073642, the same as LineNr/CursorLine background.
  vim.api.nvim_set_hl(0, "CursorLineNr", { fg = "#b58900", bg = "#073642", bold = true })

  -- @markup links to Special (#dc322f). Uninjected fences such as ```txt
  -- inherit that red and become hard to read on the dark Solarized background.
  local markdown_raw_block = { fg = "#93a1a1" }
  vim.api.nvim_set_hl(0, "@markup.raw.block", markdown_raw_block)
  vim.api.nvim_set_hl(0, "@markup.raw.block.markdown", markdown_raw_block)

  -- Keep mouse/visual selection aligned with Kitty solarized-dark.
  local selection = { fg = "#fdf6e3", bg = "#586e75" }
  vim.api.nvim_set_hl(0, "Visual", selection)
  vim.api.nvim_set_hl(0, "VisualNOS", selection)

  apply_solarized_dark_ui()
  -- neo-tree, bufferline and real-icons rebuild groups after ColorScheme.
  vim.schedule(apply_solarized_dark_ui)
  vim.defer_fn(apply_solarized_dark_ui, 80)
  vim.defer_fn(apply_solarized_dark_ui, 250)
end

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

  apply_highlight_overrides()
  require("config.statusline").setup()
end

vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("dotfiles_theme", { clear = true }),
  callback = function()
    apply_highlight_overrides()
    require("config.statusline").apply()
  end,
})

local function schedule_solarized_ui()
  local theme_name = vim.g.dotfiles_nvim_theme
  if theme_name == "solarized-light" then
    vim.schedule(apply_solarized_bufferline)
    vim.defer_fn(apply_solarized_bufferline, 60)
    vim.defer_fn(apply_solarized_bufferline, 250)
    return
  end
  if theme_name ~= "solarized-dark" then
    return
  end
  vim.schedule(apply_solarized_dark_ui)
  vim.defer_fn(apply_solarized_dark_ui, 60)
  vim.defer_fn(apply_solarized_dark_ui, 250)
end

vim.api.nvim_create_autocmd("User", {
  group = vim.api.nvim_create_augroup("dotfiles_theme_icons", { clear = true }),
  pattern = { "RealIconsUpdated", "LazyDone" },
  callback = schedule_solarized_ui,
})

vim.api.nvim_create_autocmd({ "VimEnter", "FileType", "BufWinEnter" }, {
  group = vim.api.nvim_create_augroup("dotfiles_theme_ui", { clear = true }),
  callback = function(args)
    if args.event == "VimEnter" or vim.bo[args.buf].filetype:match("^neo%-tree") then
      schedule_solarized_ui()
    end
  end,
})

function M.complete()
  return vim.tbl_keys(M.themes)
end

return M
