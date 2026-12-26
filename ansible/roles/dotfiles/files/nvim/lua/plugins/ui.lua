return {
  {
    "nvim-tree/nvim-web-devicons",
    lazy = true,
    opts = { default = true },
  },
  {
    "Mirsmog/real-icons.nvim",
    lazy = false,
    priority = 1100,
    build = ":RealIcons install",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
      pack = "material",
      backend = "auto",
      integrations = {
        neo_tree = true,
        telescope = true,
        bufferline = true,
        lualine = true,
      },
    },
  },
  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    lazy = false,
    dependencies = {
      "nvim-lua/plenary.nvim",
      "MunifTanjim/nui.nvim",
      "nvim-tree/nvim-web-devicons",
      "Mirsmog/real-icons.nvim",
    },
    keys = {
      {
        "<C-n>",
        function()
          require("config.neotree").toggle()
        end,
        desc = "Toggle file explorer",
      },
      { "<leader>gs", "<cmd>Neotree git_status left<cr>", desc = "Git status explorer" },
    },
    opts = {
      close_if_last_window = false,
      enable_git_status = true,
      enable_diagnostics = true,
      popup_border_style = "rounded",
      source_selector = {
        winbar = true,
        sources = {
          { source = "filesystem", display_name = " Files " },
          { source = "git_status", display_name = " Git " },
          { source = "buffers", display_name = " Buffers " },
        },
      },
      default_component_configs = {
        indent = { padding = 0 },
        git_status = {
          symbols = {
            added = "+",
            deleted = "-",
            modified = "~",
            renamed = ">",
            untracked = "?",
            ignored = "i",
            unstaged = "!",
            staged = "✓",
            conflict = "x",
          },
        },
      },
      window = {
        position = "left",
        width = 40,
        mappings = {
          ["<space>"] = "noop",
        },
      },
      filesystem = {
        follow_current_file = { enabled = true },
        hijack_netrw_behavior = "open_default",
        filtered_items = {
          visible = true,
          hide_dotfiles = false,
          hide_gitignored = false,
        },
        use_libuv_file_watcher = true,
      },
    },
    config = function(_, opts)
      require("neo-tree").setup(opts)

      vim.api.nvim_create_autocmd({ "VimEnter", "BufWinEnter" }, {
        callback = function()
          vim.schedule(function()
            require("config.neotree").ensure()
          end)
        end,
      })
    end,
  },
  {
    "nvim-lualine/lualine.nvim",
    lazy = false,
    priority = 900,
    dependencies = { "nvim-tree/nvim-web-devicons", "Mirsmog/real-icons.nvim" },
    config = function()
      require("config.theme").apply(vim.g.dotfiles_nvim_theme or "solarized-light")
    end,
  },
  {
    "akinsho/bufferline.nvim",
    version = "*",
    dependencies = { "nvim-tree/nvim-web-devicons", "Mirsmog/real-icons.nvim" },
    event = "VeryLazy",
    opts = {
      options = {
        diagnostics = "nvim_lsp",
        offsets = {
          {
            filetype = "neo-tree",
            text = "Explorer",
            highlight = "Directory",
            separator = true,
          },
        },
        separator_style = "thin",
        show_buffer_close_icons = true,
        always_show_bufferline = true,
      },
    },
  },
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      spec = {
        { "<leader>c", group = "code" },
        { "<leader>f", group = "find" },
        { "<leader>g", group = "git" },
        { "<leader>t", group = "tabs" },
      },
    },
  },
  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    keys = {
      { "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", desc = "Workspace diagnostics" },
      { "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "Buffer diagnostics" },
      { "<leader>xq", "<cmd>Trouble qflist toggle<cr>", desc = "Quickfix list" },
    },
    opts = {},
  },
}
