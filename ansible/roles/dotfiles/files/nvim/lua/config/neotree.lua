local M = {}

function M.is_open()
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local buf = vim.api.nvim_win_get_buf(win)
    if vim.bo[buf].filetype == "neo-tree" then
      return true
    end
  end
  return false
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

return M
