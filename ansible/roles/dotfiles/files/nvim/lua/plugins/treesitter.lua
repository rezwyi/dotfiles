local parsers = {
  "bash",
  "css",
  "csv",
  "dockerfile",
  "go",
  "gomod",
  "gosum",
  "hcl",
  "helm",
  "html",
  "json",
  "lua",
  "markdown",
  "markdown_inline",
  "python",
  "terraform",
  "toml",
  "tsv",
  "vim",
  "vimdoc",
  "yaml",
}

local highlight_filetypes = {
  "bash",
  "css",
  "csv",
  "dockerfile",
  "go",
  "gomod",
  "gosum",
  "hcl",
  "helm",
  "html",
  "json",
  "lua",
  "markdown",
  "python",
  "sh",
  "terraform",
  "toml",
  "tsv",
  "vim",
  "yaml",
}

return {
  {
    "nvim-treesitter/nvim-treesitter",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").setup({})
      require("nvim-treesitter").install(parsers)

      vim.api.nvim_create_autocmd("FileType", {
        pattern = highlight_filetypes,
        callback = function()
          pcall(vim.treesitter.start)
        end,
      })
    end,
  },
}
