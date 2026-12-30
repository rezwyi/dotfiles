local M = {}

local session = nil

local function git(root, args)
  local cmd = { "git", "-C", root }
  vim.list_extend(cmd, args)
  return vim.system(cmd, { text = true }):wait()
end

local function repo_root(path)
  local dir = vim.fn.isdirectory(path) == 1 and path or vim.fn.fnamemodify(path, ":h")
  local result = git(dir, { "rev-parse", "--show-toplevel" })
  if result.code ~= 0 then
    return nil
  end
  return vim.trim(result.stdout)
end

local function relative_path(root, path)
  local normalized_root = root:gsub("\\", "/"):gsub("/$", "")
  local normalized_path = vim.fn.fnamemodify(path, ":p"):gsub("\\", "/")
  if normalized_path:sub(1, #normalized_root + 1) == normalized_root .. "/" then
    return normalized_path:sub(#normalized_root + 2)
  end
  return vim.fn.fnamemodify(path, ":.")
end

local function split_lines(text)
  if text == nil or text == "" then
    return { "" }
  end
  local lines = vim.split(text, "\n", { plain = true })
  if lines[#lines] == "" then
    table.remove(lines)
  end
  if #lines == 0 then
    return { "" }
  end
  return lines
end

local function is_neo_tree(buf)
  return vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].filetype == "neo-tree"
end

local function editor_windows()
  local windows = {}
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local buf = vim.api.nvim_win_get_buf(win)
    if not is_neo_tree(buf) and vim.api.nvim_win_get_config(win).relative == "" then
      table.insert(windows, win)
    end
  end
  return windows
end

local function create_side_buffer(name, lines, filetype)
  local existing = vim.fn.bufnr(name)
  if existing > 0 then
    pcall(vim.api.nvim_buf_delete, existing, { force = true })
  end

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_name(buf, name)
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].swapfile = false
  vim.bo[buf].modifiable = true
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  vim.bo[buf].filetype = filetype or ""
  vim.b[buf].dotfiles_nvimdiff = true
  return buf
end

local function file_filetype(path)
  return vim.filetype.match({ filename = path }) or ""
end

local function head_lines(root, rel)
  local result = git(root, { "show", "HEAD:" .. rel })
  if result.code ~= 0 then
    local rename = git(root, { "status", "--porcelain=v1", "--", rel })
    local old = rename.stdout:match("^R.%s+(.+) %-> ")
    if old then
      result = git(root, { "show", "HEAD:" .. vim.trim(old) })
    end
  end
  if result.code ~= 0 then
    return { "" }
  end
  return split_lines(result.stdout)
end

local function ensure_file_window()
  local windows = editor_windows()
  if #windows > 0 then
    return windows[1]
  end

  vim.cmd("rightbelow vsplit")
  return vim.api.nvim_get_current_win()
end

function M.close()
  if not session then
    return
  end

  local current = session
  session = nil

  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.api.nvim_win_is_valid(win) then
      pcall(vim.api.nvim_win_call, win, function()
        vim.cmd("diffoff")
      end)
    end
  end

  if current.left_win and vim.api.nvim_win_is_valid(current.left_win) then
    if current.right_win and vim.api.nvim_win_is_valid(current.right_win) then
      pcall(vim.api.nvim_win_close, current.left_win, true)
    end
  end

  if current.left_buf and vim.api.nvim_buf_is_valid(current.left_buf) then
    pcall(vim.api.nvim_buf_delete, current.left_buf, { force = true })
  end

  if current.right_scratch and current.right_buf and vim.api.nvim_buf_is_valid(current.right_buf) then
    pcall(vim.api.nvim_buf_delete, current.right_buf, { force = true })
  end
end

function M.open(path)
  path = vim.fn.fnamemodify(path, ":p")
  local root = repo_root(path)
  if not root then
    vim.notify("Not a git repository: " .. path, vim.log.levels.WARN)
    return
  end

  local rel = relative_path(root, path)
  local filetype = file_filetype(path)
  M.close()

  local file_win = ensure_file_window()
  vim.api.nvim_set_current_win(file_win)

  local right_buf
  local right_scratch = false
  if vim.fn.filereadable(path) == 1 then
    vim.cmd.edit(vim.fn.fnameescape(path))
    right_buf = vim.api.nvim_get_current_buf()
  else
    right_buf = create_side_buffer("nvimdiff://WORKTREE/" .. rel, { "" }, filetype)
    vim.api.nvim_win_set_buf(file_win, right_buf)
    right_scratch = true
  end

  vim.cmd("leftabove vsplit")
  local left_win = vim.api.nvim_get_current_win()
  local left_buf = create_side_buffer("nvimdiff://HEAD/" .. rel, head_lines(root, rel), filetype)
  vim.api.nvim_win_set_buf(left_win, left_buf)

  vim.api.nvim_win_call(left_win, function()
    vim.cmd("diffthis")
  end)
  vim.api.nvim_win_call(file_win, function()
    vim.cmd("diffthis")
  end)

  session = {
    left_win = left_win,
    right_win = file_win,
    left_buf = left_buf,
    right_buf = right_buf,
    right_scratch = right_scratch,
  }

  vim.api.nvim_set_current_win(file_win)
end

function M.open_from_neotree(state)
  local node = state.tree and state.tree:get_node()
  if not node or node.type ~= "file" then
    require("neo-tree.sources.git_status.commands").open(state)
    return
  end

  M.open(node.path or node:get_id())
end

function M.on_win_closed(win)
  if not session then
    return
  end
  win = tonumber(win)
  if win == session.left_win or win == session.right_win then
    vim.schedule(M.close)
  end
end

return M
