local M = {}

local sep_l = ""
local sep_r = ""

local modes = {
  ["n"] = { "NORMAL", "Normal" },
  ["no"] = { "NORMAL (no)", "Normal" },
  ["nov"] = { "NORMAL (nov)", "Normal" },
  ["noV"] = { "NORMAL (noV)", "Normal" },
  ["noCTRL-V"] = { "NORMAL", "Normal" },
  ["niI"] = { "NORMAL i", "Normal" },
  ["niR"] = { "NORMAL r", "Normal" },
  ["niV"] = { "NORMAL v", "Normal" },
  ["nt"] = { "NTERMINAL", "NTerminal" },
  ["ntT"] = { "NTERMINAL (ntT)", "NTerminal" },
  ["v"] = { "VISUAL", "Visual" },
  ["vs"] = { "V-CHAR (Ctrl O)", "Visual" },
  ["V"] = { "V-LINE", "Visual" },
  ["Vs"] = { "V-LINE", "Visual" },
  ["\22"] = { "V-BLOCK", "Visual" },
  ["i"] = { "INSERT", "Insert" },
  ["ic"] = { "INSERT", "Insert" },
  ["ix"] = { "INSERT", "Insert" },
  ["t"] = { "TERMINAL", "Terminal" },
  ["R"] = { "REPLACE", "Replace" },
  ["Rc"] = { "REPLACE (Rc)", "Replace" },
  ["Rx"] = { "REPLACEa (Rx)", "Replace" },
  ["Rv"] = { "V-REPLACE", "Replace" },
  ["Rvc"] = { "V-REPLACE (Rvc)", "Replace" },
  ["Rvx"] = { "V-REPLACE (Rvx)", "Replace" },
  ["s"] = { "SELECT", "Select" },
  ["S"] = { "S-LINE", "Select" },
  ["\19"] = { "S-BLOCK", "Select" },
  ["c"] = { "COMMAND", "Command" },
  ["cv"] = { "COMMAND", "Command" },
  ["ce"] = { "COMMAND", "Command" },
  ["cr"] = { "COMMAND", "Command" },
  ["r"] = { "PROMPT", "Confirm" },
  ["rm"] = { "MORE", "Confirm" },
  ["r?"] = { "CONFIRM", "Confirm" },
  ["x"] = { "CONFIRM", "Confirm" },
  ["!"] = { "SHELL", "Terminal" },
}

local palettes = {
  ["solarized-dark"] = {
    black = "#002b36",
    white = "#eee8d5",
    grey = "#586e75",
    light_grey = "#93a1a1",
    statusline_bg = "#073642",
    statusline_nc_bg = "#002b36",
    lightbg = "#0d4654",
    one_bg = "#002b36",
    nord_blue = "#268bd2",
    cyan = "#2aa198",
    dark_purple = "#6c71c4",
    green = "#859900",
    yellow = "#b58900",
    orange = "#cb4b16",
    teal = "#2aa198",
    blue = "#268bd2",
    red = "#dc322f",
    purple = "#6c71c4",
  },
  ["solarized-light"] = {
    black = "#002b36",
    white = "#073642",
    grey = "#93a1a1",
    light_grey = "#657b83",
    statusline_bg = "#eee8d5",
    statusline_nc_bg = "#fdf6e3",
    lightbg = "#d6cfb8",
    one_bg = "#fdf6e3",
    nord_blue = "#268bd2",
    cyan = "#2aa198",
    dark_purple = "#6c71c4",
    green = "#859900",
    yellow = "#b58900",
    orange = "#cb4b16",
    teal = "#2aa198",
    blue = "#268bd2",
    red = "#dc322f",
    purple = "#6c71c4",
  },
  catppuccin = {
    black = "#1e1e2e",
    white = "#cdd6f4",
    grey = "#45475a",
    light_grey = "#a6adc8",
    statusline_bg = "#181825",
    statusline_nc_bg = "#11111b",
    lightbg = "#313244",
    one_bg = "#1e1e2e",
    nord_blue = "#89b4fa",
    cyan = "#94e2d5",
    dark_purple = "#cba6f7",
    green = "#a6e3a1",
    yellow = "#f9e2af",
    orange = "#fab387",
    teal = "#94e2d5",
    blue = "#89b4fa",
    red = "#f38ba8",
    purple = "#cba6f7",
  },
  tokyonight = {
    black = "#1a1b26",
    white = "#c0caf5",
    grey = "#3b4261",
    light_grey = "#a9b1d6",
    statusline_bg = "#16161e",
    statusline_nc_bg = "#0c0e14",
    lightbg = "#292e42",
    one_bg = "#1a1b26",
    nord_blue = "#7aa2f7",
    cyan = "#7dcfff",
    dark_purple = "#9d7cd8",
    green = "#9ece6a",
    yellow = "#e0af68",
    orange = "#ff9e64",
    teal = "#1abc9c",
    blue = "#7aa2f7",
    red = "#f7768e",
    purple = "#bb9af7",
  },
  kanagawa = {
    black = "#1f1f28",
    white = "#dcd7ba",
    grey = "#54546d",
    light_grey = "#c8c093",
    statusline_bg = "#1a1a22",
    statusline_nc_bg = "#16161d",
    lightbg = "#2a2a37",
    one_bg = "#1f1f28",
    nord_blue = "#7e9cd8",
    cyan = "#7fb4ca",
    dark_purple = "#957fb8",
    green = "#98bb6c",
    yellow = "#e6c384",
    orange = "#ffa066",
    teal = "#7aa89f",
    blue = "#7e9cd8",
    red = "#ff5d62",
    purple = "#957fb8",
  },
}

local mode_colors = {
  Normal = "nord_blue",
  Visual = "cyan",
  Insert = "dark_purple",
  Terminal = "green",
  NTerminal = "yellow",
  Replace = "orange",
  Confirm = "teal",
  Command = "green",
  Select = "blue",
}

local spinners = { "", "󰪞", "󰪟", "󰪠", "󰪡", "󰪢", "󰪣", "󰪤", "󰪥", "" }
local state = { lsp_msg = "" }
local did_setup = false

local function esc(value)
  return (tostring(value):gsub("%%", "%%%%"))
end

local function palette()
  return palettes[vim.g.dotfiles_nvim_theme or "solarized-light"] or palettes["solarized-light"]
end

local function stbufnr()
  return vim.api.nvim_win_get_buf(vim.g.statusline_winid or 0)
end

local function is_activewin()
  return vim.api.nvim_get_current_win() == (vim.g.statusline_winid or vim.api.nvim_get_current_win())
end

local function file_info()
  local icon = "󰈚"
  local path = vim.api.nvim_buf_get_name(stbufnr())
  local name = (path == "" and "Empty") or path:match("([^/\\]+)[/\\]*$")

  if name ~= "Empty" then
    local ok, devicons = pcall(require, "nvim-web-devicons")
    if ok then
      local ft_icon = devicons.get_icon(name)
      icon = ft_icon or icon
    end
  end

  return icon, name
end

local function git()
  local bufnr = stbufnr()
  if not vim.b[bufnr].gitsigns_head or vim.b[bufnr].gitsigns_git_status then
    return ""
  end

  local git_status = vim.b[bufnr].gitsigns_status_dict
  if type(git_status) ~= "table" or not git_status.head then
    return ""
  end

  local added = (git_status.added and git_status.added ~= 0) and ("  " .. git_status.added) or ""
  local changed = (git_status.changed and git_status.changed ~= 0) and ("  " .. git_status.changed) or ""
  local removed = (git_status.removed and git_status.removed ~= 0) and ("  " .. git_status.removed) or ""

  return "  " .. esc(git_status.head) .. added .. changed .. removed
end

local function lsp_msg()
  return vim.o.columns < 120 and "" or state.lsp_msg
end

local function lsp()
  if not rawget(vim, "lsp") then
    return ""
  end

  for _, client in ipairs(vim.lsp.get_clients({ bufnr = stbufnr() })) do
    return (vim.o.columns > 100 and ("  LSP ~ " .. esc(client.name) .. " ")) or "  LSP "
  end

  return ""
end

local function diagnostics()
  if not rawget(vim, "lsp") then
    return ""
  end

  local bufnr = stbufnr()
  local err = #vim.diagnostic.get(bufnr, { severity = vim.diagnostic.severity.ERROR })
  local warn = #vim.diagnostic.get(bufnr, { severity = vim.diagnostic.severity.WARN })
  local hints = #vim.diagnostic.get(bufnr, { severity = vim.diagnostic.severity.HINT })
  local info = #vim.diagnostic.get(bufnr, { severity = vim.diagnostic.severity.INFO })

  err = err > 0 and ("%#St_lspError# " .. err .. " ") or ""
  warn = warn > 0 and ("%#St_lspWarning# " .. warn .. " ") or ""
  hints = hints > 0 and ("%#St_LspHints#󰛩 " .. hints .. " ") or ""
  info = info > 0 and ("%#St_LspInfo#󰋼 " .. info .. " ") or ""

  return " " .. err .. warn .. hints .. info
end

local function mode()
  if not is_activewin() then
    return ""
  end

  local current = modes[vim.api.nvim_get_mode().mode] or modes["n"]
  return "%#St_"
    .. current[2]
    .. "Mode#  "
    .. current[1]
    .. "%#St_"
    .. current[2]
    .. "ModeSep#"
    .. sep_r
    .. "%#ST_EmptySpace#"
    .. sep_r
end

local function file()
  local icon, name = file_info()
  return "%#St_file# " .. icon .. " " .. esc(name) .. " %#St_file_sep#" .. sep_r
end

local function cwd()
  if vim.o.columns <= 85 then
    return ""
  end

  local name = vim.uv.cwd() or ""
  name = name:match("([^/\\]+)[/\\]*$") or name
  return "%#St_cwd_sep#"
    .. sep_l
    .. "%#St_cwd_icon#󰉋 "
    .. "%#St_cwd_text# "
    .. esc(name)
    .. " "
end

function M.render()
  return table.concat({
    mode(),
    file(),
    "%#St_gitIcons#" .. git(),
    "%=",
    "%#St_LspMsg#" .. lsp_msg(),
    "%=",
    diagnostics(),
    "%#St_Lsp#" .. lsp(),
    cwd(),
    "%#St_pos_sep#" .. sep_l .. "%#St_pos_icon# %#St_pos_text# %l/%v ",
  })
end

function M.apply()
  local colors = palette()
  local set = vim.api.nvim_set_hl

  set(0, "StatusLine", { bg = colors.statusline_bg, fg = colors.light_grey })
  set(0, "StatusLineNC", { bg = colors.statusline_nc_bg, fg = colors.grey })
  set(0, "St_gitIcons", { fg = colors.light_grey, bg = colors.statusline_bg, bold = true })
  set(0, "St_Lsp", { fg = colors.nord_blue, bg = colors.statusline_bg })
  set(0, "St_LspMsg", { fg = colors.green, bg = colors.statusline_bg })
  set(0, "ST_EmptySpace", { fg = colors.grey, bg = colors.lightbg })
  set(0, "St_file", { bg = colors.lightbg, fg = colors.white })
  set(0, "St_file_sep", { bg = colors.statusline_bg, fg = colors.lightbg })
  set(0, "St_cwd_icon", { fg = colors.one_bg, bg = colors.red })
  set(0, "St_cwd_text", { fg = colors.white, bg = colors.lightbg })
  set(0, "St_cwd_sep", { fg = colors.red, bg = colors.statusline_bg })
  set(0, "St_pos_sep", { fg = colors.green, bg = colors.lightbg })
  set(0, "St_pos_icon", { fg = colors.black, bg = colors.green })
  set(0, "St_pos_text", { fg = colors.green, bg = colors.lightbg })
  set(0, "St_lspError", { fg = colors.red, bg = colors.statusline_bg })
  set(0, "St_lspWarning", { fg = colors.yellow, bg = colors.statusline_bg })
  set(0, "St_LspHints", { fg = colors.purple, bg = colors.statusline_bg })
  set(0, "St_LspInfo", { fg = colors.green, bg = colors.statusline_bg })

  for name, key in pairs(mode_colors) do
    local color = colors[key]
    set(0, "St_" .. name .. "Mode", { fg = colors.black, bg = color, bold = true })
    set(0, "St_" .. name .. "ModeSep", { fg = color, bg = colors.grey })
  end
end

function M.setup()
  vim.opt.laststatus = 3
  vim.opt.showmode = false
  vim.opt.ruler = false
  vim.opt.statusline = "%!v:lua.require'config.statusline'.render()"
  M.apply()

  if did_setup then
    return
  end
  did_setup = true

  vim.api.nvim_create_autocmd("LspProgress", {
    group = vim.api.nvim_create_augroup("dotfiles_statusline_lsp", { clear = true }),
    pattern = { "begin", "report", "end" },
    callback = function(args)
      if not args.data or not args.data.params then
        return
      end

      local data = args.data.params.value
      local progress = ""
      if data.percentage then
        local idx = math.max(1, math.floor(data.percentage / 10))
        progress = spinners[idx] .. " " .. data.percentage .. "%% "
      end

      local loaded_count = data.message and string.match(data.message, "^(%d+/%d+)") or ""
      local str = progress .. (data.title or "") .. " " .. (loaded_count or "")
      state.lsp_msg = data.kind == "end" and "" or str
      vim.cmd.redrawstatus()
    end,
  })
end

return M
