return {
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    keys = {
      {
        "<leader>cf",
        function()
          require("conform").format({ async = true, lsp_format = "fallback" })
        end,
        desc = "Format buffer",
      },
    },
    opts = {
      formatters_by_ft = {
        python = { "ruff_organize_imports", "ruff_format" },
        go = { "goimports", "gofumpt" },
        terraform = { "terraform_fmt" },
        ["terraform-vars"] = { "terraform_fmt" },
        hcl = { "terraform_fmt" },
        yaml = { "prettier" },
        json = { "prettier" },
        jsonc = { "prettier" },
        html = { "prettier" },
        css = { "prettier" },
        scss = { "prettier" },
        markdown = { "prettier" },
        sh = { "shfmt" },
        bash = { "shfmt" },
        zsh = { "shfmt" },
        lua = { "stylua" },
        ["yaml.helm-values"] = { "prettier" },
      },
      formatters = {
        shfmt = {
          prepend_args = { "-i", "2", "-ci", "-bn" },
        },
        ruff_format = {
          append_args = { "--line-length", "88" },
        },
      },
      format_on_save = function(bufnr)
        local function ensure_trailing_blank_line()
          require("config.eol").ensure(bufnr)
        end

        local filetype = vim.bo[bufnr].filetype
        if filetype == "helm" or filetype == "csv" then
          return nil, ensure_trailing_blank_line
        end
        return { timeout_ms = 3000, lsp_format = "fallback" }, ensure_trailing_blank_line
      end,
    },
  },
  {
    "mfussenegger/nvim-lint",
    event = { "BufReadPost", "BufNewFile", "BufWritePost" },
    config = function()
      local lint = require("lint")
      lint.linters_by_ft = {
        python = { "ruff" },
        yaml = { "yamllint" },
        sh = { "shellcheck" },
        bash = { "shellcheck" },
        terraform = { "tflint" },
      }

      vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
        callback = function()
          lint.try_lint()
        end,
      })
    end,
  },
}
