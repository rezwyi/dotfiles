local M = {}

function M.ensure(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  if not vim.api.nvim_buf_is_valid(bufnr) then
    return
  end

  if vim.bo[bufnr].buftype ~= "" or vim.bo[bufnr].binary or not vim.bo[bufnr].modifiable then
    return
  end

  local line_count = vim.api.nvim_buf_line_count(bufnr)
  local last_line = vim.api.nvim_buf_get_lines(bufnr, line_count - 1, line_count, false)[1] or ""
  if last_line ~= "" then
    vim.api.nvim_buf_set_lines(bufnr, line_count, line_count, false, { "" })
  end
end

return M
