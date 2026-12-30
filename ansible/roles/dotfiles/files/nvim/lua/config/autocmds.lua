local autocmd = vim.api.nvim_create_autocmd
local augroup = vim.api.nvim_create_augroup("dotfiles", { clear = true })

-- Explorer stays automatic only for directory sessions. A file argument
-- should open that file alone, without neo-tree taking over the layout.
if not require("config.startup").started_with_directory() then
  vim.g.dotfiles_keep_neotree = false
end

vim.filetype.add({
  extension = {
    gotmpl = "helm",
    hcl = "hcl",
    tf = "terraform",
    tfvars = "terraform-vars",
  },
  filename = {
    ["Chart.yaml"] = "yaml",
    ["Chart.lock"] = "yaml",
  },
  pattern = {
    [".*%.ya?ml%.j2"] = "yaml",
    [".*/templates/.*%.ya?ml"] = "helm",
    [".*/templates/.*%.tpl"] = "helm",
    [".*/templates/.*%.txt"] = "helm",
    ["helmfile.*%.ya?ml"] = "helm",
  },
})

autocmd("TextYankPost", {
  group = augroup,
  callback = function()
    vim.hl.on_yank({ timeout = 150 })
  end,
})

autocmd("FileType", {
  group = augroup,
  pattern = { "python" },
  callback = function()
    vim.opt_local.shiftwidth = 4
    vim.opt_local.tabstop = 4
    vim.opt_local.softtabstop = 4
  end,
})

autocmd("FileType", {
  group = augroup,
  pattern = { "go" },
  callback = function()
    vim.opt_local.expandtab = false
    vim.opt_local.shiftwidth = 4
    vim.opt_local.tabstop = 4
    vim.opt_local.softtabstop = 4
  end,
})

autocmd("FileType", {
  group = augroup,
  pattern = { "qf", "help", "man", "checkhealth", "lazy", "mason", "notify" },
  callback = function()
    vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = true, silent = true })
  end,
})

autocmd("BufReadPost", {
  group = augroup,
  callback = function(args)
    local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
    local line_count = vim.api.nvim_buf_line_count(args.buf)
    if mark[1] > 0 and mark[1] <= line_count then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

autocmd("VimResized", {
  group = augroup,
  command = "tabdo wincmd =",
})

autocmd({ "FocusGained", "BufEnter", "CursorHold" }, {
  group = augroup,
  command = "checktime",
})

autocmd({ "BufEnter", "FocusGained", "TermClose" }, {
  group = augroup,
  callback = function()
    require("config.gitstatus").refresh()
  end,
})

-- Terminal buffers are not editable in Normal mode. Enter Terminal-mode so
-- :terminal / :split | terminal can accept input immediately.
autocmd({ "TermOpen", "BufEnter" }, {
  group = augroup,
  callback = function()
    vim.schedule(function()
      if vim.bo.buftype ~= "terminal" then
        return
      end
      if vim.api.nvim_get_mode().mode == "t" then
        return
      end
      if vim.bo.channel == 0 then
        return
      end
      vim.cmd.startinsert()
    end)
  end,
})

autocmd("QuitPre", {
  group = augroup,
  callback = function()
    require("config.neotree").remember_quit()
  end,
})

autocmd("WinClosed", {
  group = augroup,
  callback = function(args)
    require("config.nvimdiff").on_win_closed(args.match)
    vim.schedule(function()
      require("config.neotree").restore_file_window()
    end)
  end,
})

autocmd("VimLeavePre", {
  group = augroup,
  callback = function()
    require("config.neotree").mark_leaving()
  end,
})

autocmd("VimEnter", {
  group = augroup,
  callback = function()
    if require("config.startup").started_with_directory() then
      vim.cmd.cd(vim.fn.argv(0))
    end

    vim.schedule(function()
      require("config.startup").open()
    end)
  end,
})
