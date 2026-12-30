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

local yaml_highlight_lang = {}

local function is_yaml_filetype(filetype)
  return filetype == "yaml" or vim.startswith(filetype, "yaml.")
end

-- Helm values are opened as YAML, but {{/* ... */}} is a gotmpl comment.
-- Jinja treats {{/* as a broken render expression and then drops YAML
-- highlighting for the rest of the buffer.
local function yaml_has_helm_comment(bufnr)
  for _, line in ipairs(vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)) do
    if line:find("{{%s*/%*") then
      return true
    end
  end
  return false
end

local function highlight_lang(bufnr)
  local filetype = vim.bo[bufnr].filetype
  if not is_yaml_filetype(filetype) then
    return nil
  end
  return yaml_has_helm_comment(bufnr) and "helm" or "jinja"
end

local function start_highlight(bufnr)
  if not vim.api.nvim_buf_is_valid(bufnr) then
    return
  end

  local filetype = vim.bo[bufnr].filetype
  if not vim.tbl_contains(highlight_filetypes, filetype) and not is_yaml_filetype(filetype) then
    return
  end

  local lang = highlight_lang(bufnr)
  if yaml_highlight_lang[bufnr] == lang and vim.treesitter.highlighter.active[bufnr] then
    return
  end

  pcall(vim.treesitter.stop, bufnr)
  pcall(vim.treesitter.start, bufnr, lang)
  yaml_highlight_lang[bufnr] = lang
end

return {
  {
    "nvim-treesitter/nvim-treesitter",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").setup({})
      require("nvim-treesitter").install(parsers)
      require("nvim-treesitter").update(parsers)

      -- YAML treats unquoted {{ }} as a flow mapping and then drops highlighting
      -- for the rest of the buffer. Parse YAML as Jinja first and inject YAML
      -- into the non-template regions.
      vim.treesitter.query.add_predicate("dotfiles-yaml-buffer?", function(_, _, bufnr)
        if type(bufnr) ~= "number" or not vim.api.nvim_buf_is_valid(bufnr) then
          return false
        end

        return is_yaml_filetype(vim.bo[bufnr].filetype)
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

      local group = vim.api.nvim_create_augroup("dotfiles-treesitter", { clear = true })

      vim.api.nvim_create_autocmd("FileType", {
        group = group,
        pattern = highlight_filetypes,
        callback = function(args)
          start_highlight(args.buf)
        end,
      })

      vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI" }, {
        group = group,
        callback = function(args)
          if is_yaml_filetype(vim.bo[args.buf].filetype) then
            start_highlight(args.buf)
          end
        end,
      })

      vim.api.nvim_create_autocmd("BufWipeout", {
        group = group,
        callback = function(args)
          yaml_highlight_lang[args.buf] = nil
        end,
      })
    end,
  },
}
