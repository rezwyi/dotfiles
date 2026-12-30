local M = {}

local leaving = false
local pending_exclude_buf = nil

local function is_neo_tree(buf)
  return vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].filetype == "neo-tree"
end

local function listed_file_buffers(exclude)
  local buffers = {}
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if
      buf ~= exclude
      and vim.api.nvim_buf_is_valid(buf)
      and vim.bo[buf].buflisted
      and vim.bo[buf].buftype == ""
      and not is_neo_tree(buf)
    then
      table.insert(buffers, buf)
    end
  end
  return buffers
end

local function next_file_buffer(exclude)
  local alt = vim.fn.bufnr("#")
  if
    alt > 0
    and alt ~= exclude
    and vim.api.nvim_buf_is_valid(alt)
    and vim.bo[alt].buflisted
    and vim.bo[alt].buftype == ""
    and not is_neo_tree(alt)
  then
    return alt
  end

  return listed_file_buffers(exclude)[1]
end

local function file_windows()
  local windows = {}
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local buf = vim.api.nvim_win_get_buf(win)
    if not is_neo_tree(buf) and vim.api.nvim_win_get_config(win).relative == "" then
      table.insert(windows, win)
    end
  end
  return windows
end

local function neo_tree_window()
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if is_neo_tree(vim.api.nvim_win_get_buf(win)) then
      return win
    end
  end
end

function M.is_open()
  return neo_tree_window() ~= nil
end

function M.ensure()
  if vim.g.dotfiles_keep_neotree == false then
    return
  end
  if vim.o.diff then
    return
  end
  if vim.bo.filetype == "neo-tree" then
    return
  end
  if M.is_open() then
    return
  end
  pcall(vim.cmd, "Neotree show filesystem left")
end

function M.toggle()
  if M.is_open() then
    vim.g.dotfiles_keep_neotree = false
    vim.cmd("Neotree close")
    return
  end

  vim.g.dotfiles_keep_neotree = true
  vim.cmd("Neotree show filesystem left")
end

function M.remember_quit()
  pending_exclude_buf = nil
  if leaving or vim.o.diff or vim.bo.filetype == "neo-tree" then
    return
  end
  if #file_windows() == 1 and M.is_open() then
    pending_exclude_buf = vim.api.nvim_get_current_buf()
  end
end

function M.restore_file_window()
  if leaving or vim.g.dotfiles_keep_neotree == false or vim.o.diff then
    pending_exclude_buf = nil
    return
  end

  local tree_win = neo_tree_window()
  if not tree_win or #file_windows() > 0 then
    pending_exclude_buf = nil
    return
  end

  local exclude = pending_exclude_buf
  pending_exclude_buf = nil

  local buf = next_file_buffer(exclude)
  if not buf then
    buf = vim.api.nvim_create_buf(true, false)
  end

  vim.api.nvim_set_current_win(tree_win)
  vim.cmd("rightbelow vsplit")
  local file_win = vim.api.nvim_get_current_win()
  vim.api.nvim_win_set_buf(file_win, buf)
  pcall(vim.api.nvim_win_set_width, tree_win, 40)
  vim.api.nvim_set_current_win(file_win)
end

function M.close_buffer(buf)
  buf = buf or vim.api.nvim_get_current_buf()
  if not vim.api.nvim_buf_is_valid(buf) then
    return
  end

  local replacement = next_file_buffer(buf)
  if not replacement then
    replacement = vim.api.nvim_create_buf(true, false)
  end

  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_buf(win) == buf then
      pcall(vim.api.nvim_win_set_buf, win, replacement)
    end
  end

  pcall(vim.api.nvim_buf_delete, buf, { force = true })
end

function M.mark_leaving()
  leaving = true
end

return M
