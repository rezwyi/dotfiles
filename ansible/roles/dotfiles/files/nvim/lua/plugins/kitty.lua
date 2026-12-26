return {
  {
    "smart-splits-nvim/smart-splits.nvim",
    version = "^3.0.0",
    lazy = false,
    dependencies = {
      {
        "smart-splits-nvim/backend-kitty",
        module = "smart-splits-backend-kitty",
        build = "./kitten/install_relative_resize.lua",
      },
      {
        "smart-splits-nvim/backend-tmux",
        main = "smart-splits-backend-tmux",
      },
    },
    opts = {
      ignored_filetypes = { "NvimTree" },
      move = { at_edge = "wrap" },
      mux = {
        backend = {
          "smart-splits-backend-tmux",
          "smart-splits-backend-kitty",
        },
      },
    },
  },
}
