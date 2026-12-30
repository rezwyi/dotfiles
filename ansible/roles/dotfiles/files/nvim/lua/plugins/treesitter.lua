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
  "jinja",
  "jinja_inline",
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

      -- YAML treats unquoted {{ }} as a flow mapping and then drops highlighting
      -- for the rest of the buffer. Parse YAML as Jinja first and inject YAML
      -- into the non-template regions.
      vim.treesitter.query.add_predicate("dotfiles-yaml-buffer?", function(_, _, bufnr)
        if type(bufnr) ~= "number" or not vim.api.nvim_buf_is_valid(bufnr) then
          return false
        end

        local filetype = vim.bo[bufnr].filetype
        return filetype == "yaml" or vim.startswith(filetype, "yaml.")
      end, { force = true })

      vim.treesitter.query.set(
        "jinja",
        "injections",
        [[
((inline) @injection.content
  (#set! injection.language "jinja_inline"))

((comment) @injection.content
  (#set! injection.language "comment"))

((content) @injection.content
  (#dotfiles-yaml-buffer?)
  (#set! injection.language "yaml")
  (#set! injection.combined))
]]
      )

      vim.api.nvim_create_autocmd("FileType", {
        pattern = highlight_filetypes,
        callback = function(args)
          local lang = vim.bo[args.buf].filetype == "yaml" and "jinja" or nil
          pcall(vim.treesitter.start, args.buf, lang)
        end,
      })
    end,
  },
}
