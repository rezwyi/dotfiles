local M = {
  repo = "",
  branch = "",
  origin_ahead = 0,
}

local last_refresh = 0

local function git(args)
  local result = vim.system(vim.list_extend({ "git" }, args), { text = true }):wait()
  if result.code ~= 0 then
    return nil
  end
  return vim.trim(result.stdout or "")
end

function M.refresh()
  local inside = git({ "rev-parse", "--is-inside-work-tree" })
  if inside ~= "true" then
    M.repo = ""
    M.branch = ""
    M.origin_ahead = 0
    return
  end

  local root = git({ "rev-parse", "--show-toplevel" })
  M.repo = root and vim.fn.fnamemodify(root, ":t") or ""
  M.branch = git({ "rev-parse", "--abbrev-ref", "HEAD" }) or ""

  local origin_ref = git({ "rev-parse", "--abbrev-ref", "--symbolic-full-name", "origin/HEAD" })
  if not origin_ref or origin_ref == "" then
    local branch = M.branch ~= "" and M.branch or "HEAD"
    origin_ref = "origin/" .. branch
  end

  local count = git({ "rev-list", "--count", "HEAD.." .. origin_ref })
  M.origin_ahead = tonumber(count) or 0
end

function M.maybe_refresh()
  local now = vim.uv.now()
  if now - last_refresh < 4000 then
    return
  end
  last_refresh = now
  M.refresh()
end

function M.repo_name()
  M.maybe_refresh()
  return M.repo
end

function M.branch_name()
  M.maybe_refresh()
  if M.branch == "" then
    return ""
  end
  return M.branch
end

function M.origin_status()
  M.maybe_refresh()
  if M.origin_ahead > 0 then
    return string.format("origin ahead of %d", M.origin_ahead)
  end
  return ""
end

return M
