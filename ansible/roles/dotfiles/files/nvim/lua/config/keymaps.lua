local map = vim.keymap.set

map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlight" })
map({ "n", "i", "v" }, "<C-s>", "<cmd>write<cr>", { desc = "Save file" })
map("n", "<C-n>", function()
  require("config.neotree").toggle()
end, { desc = "Toggle file explorer" })
map("n", "<leader>e", function()
  require("config.neotree").ensure()
  vim.cmd("Neotree focus filesystem left")
end, { desc = "Focus file explorer" })

map("n", "<C-h>", function()
  require("smart-splits").move_cursor_left()
end, { desc = "Move to left window or Kitty/tmux pane" })
map("n", "<C-j>", function()
  require("smart-splits").move_cursor_down()
end, { desc = "Move to lower window or Kitty/tmux pane" })
map("n", "<C-k>", function()
  require("smart-splits").move_cursor_up()
end, { desc = "Move to upper window or Kitty/tmux pane" })
map("n", "<C-l>", function()
  require("smart-splits").move_cursor_right()
end, { desc = "Move to right window or Kitty/tmux pane" })
map("n", "<M-h>", function()
  require("smart-splits").resize_left()
end, { desc = "Resize left" })
map("n", "<M-j>", function()
  require("smart-splits").resize_down()
end, { desc = "Resize down" })
map("n", "<M-k>", function()
  require("smart-splits").resize_up()
end, { desc = "Resize up" })
map("n", "<M-l>", function()
  require("smart-splits").resize_right()
end, { desc = "Resize right" })

map("n", "<leader>w", "<cmd>write<cr>", { desc = "Save file" })
map("n", "<leader>q", "<cmd>quit<cr>", { desc = "Quit window" })
map("n", "<leader>Q", "<cmd>qa<cr>", { desc = "Quit Neovim" })

map("v", "<", "<gv", { desc = "Indent left" })
map("v", ">", ">gv", { desc = "Indent right" })
map("v", "J", ":m '>+1<cr>gv=gv", { desc = "Move selection down" })
map("v", "K", ":m '<-2<cr>gv=gv", { desc = "Move selection up" })

map("n", "<leader>tn", "<cmd>tabnew<cr>", { desc = "New tab" })
map("n", "<leader>tc", "<cmd>tabclose<cr>", { desc = "Close tab" })
map("n", "<leader>th", "<cmd>tabprevious<cr>", { desc = "Previous tab" })
map("n", "<leader>tl", "<cmd>tabnext<cr>", { desc = "Next tab" })

map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

vim.api.nvim_create_user_command("Theme", function(opts)
  require("config.theme").apply(opts.args)
end, {
  nargs = 1,
  complete = function()
    return require("config.theme").complete()
  end,
  desc = "Switch Neovim colorscheme",
})
