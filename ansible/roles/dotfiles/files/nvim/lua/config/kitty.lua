local M = {}

function M.is_kitty()
  return vim.env.KITTY_WINDOW_ID ~= nil or vim.env.TERM == "xterm-kitty"
end

function M.setup()
  vim.opt.title = true
  vim.opt.titlestring = "%{fnamemodify(getcwd(), ':t')} %{expand('%:t')} %m"

  if not M.is_kitty() then
    return
  end

  local ok, osc52 = pcall(require, "vim.ui.clipboard.osc52")
  if ok then
    vim.g.clipboard = {
      name = "kitty-osc52",
      copy = {
        ["+"] = osc52.copy("+"),
        ["*"] = osc52.copy("*"),
      },
      paste = {
        ["+"] = osc52.paste("+"),
        ["*"] = osc52.paste("*"),
      },
    }
  end

  -- Kitty undercurl and colored underlines.
  vim.cmd([[
    let &t_Cs = "\e[4:3m"
    let &t_Ce = "\e[4:0m"
    let &t_Us = "\e[4:2m"
    let &t_ds = "\e[4:4m"
    let &t_Ds = "\e[4:5m"
  ]])
end

return M
