-- Reused from the previous Vim defaults, adapted for Neovim.
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.opt.backup = false
vim.opt.hlsearch = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.incsearch = true
vim.opt.history = 4096
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.ruler = true
vim.opt.expandtab = true
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.shiftround = true
vim.opt.splitbelow = true
vim.opt.splitright = true
vim.opt.autoindent = true
vim.opt.smartindent = true
vim.opt.backspace = { "indent", "eol", "start" }
vim.opt.clipboard = "unnamedplus"
vim.opt.showcmd = true
vim.opt.laststatus = 3
vim.opt.swapfile = false
vim.opt.cursorline = true
vim.opt.wrap = true
vim.opt.switchbuf:append("usetab")
vim.opt.fixeol = true
vim.opt.fileformats = { "unix", "mac", "dos" }
vim.opt.showmatch = true
vim.opt.autoread = true
vim.opt.startofline = false
vim.opt.wildmenu = true
vim.opt.wildmode = { "longest:full", "full" }
vim.opt.wildignore:append({
  ".DS_Store",
  "*.jpg",
  "*.png",
  "*.gif",
  "node_modules/**",
  "vendor/bundle/**",
  ".git/**",
})

vim.opt.termguicolors = true
vim.opt.mouse = "a"
require("config.kitty").setup()
vim.opt.mousemoveevent = true
vim.opt.signcolumn = "yes"
vim.opt.updatetime = 250
vim.opt.timeoutlen = 400
vim.opt.scrolloff = 6
vim.opt.sidescrolloff = 8
vim.opt.undofile = true
vim.opt.undolevels = 10000
vim.opt.completeopt = { "menu", "menuone", "noselect" }
vim.opt.pumheight = 12
vim.opt.confirm = true
vim.opt.hidden = true
vim.opt.inccommand = "split"
vim.opt.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
vim.opt.fillchars = { eob = " " }
vim.opt.shortmess:append("c")
vim.opt.winborder = "rounded"
vim.opt.jumpoptions = "stack"
vim.opt.sessionoptions = { "buffers", "curdir", "tabpages", "winsize", "help", "globals", "skiprtp", "folds" }

-- Mason tools used by LSP, formatters and linters.
vim.env.PATH = table.concat({
  vim.fn.stdpath("data") .. "/mason/bin",
  vim.fn.expand("$HOME/.local/bin"),
  "/usr/local/go/bin",
  vim.fn.expand("$HOME/.go/bin"),
  vim.env.PATH,
}, ":")
