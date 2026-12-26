local autocmd = vim.api.nvim_create_autocmd
local augroup = vim.api.nvim_create_augroup("dotfiles", { clear = true })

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

autocmd("VimEnter", {
  group = augroup,
  callback = function()
    if vim.fn.argc(-1) == 1 and vim.fn.isdirectory(vim.fn.argv(0)) == 1 then
      vim.cmd.cd(vim.fn.argv(0))
    end
  end,
})
