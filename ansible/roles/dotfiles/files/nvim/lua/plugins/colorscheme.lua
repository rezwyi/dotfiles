return {
  {
    "shaunsingh/solarized.nvim",
    lazy = false,
    priority = 1000,
  },
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = true,
    opts = {
      flavour = "mocha",
      integrations = {
        blink_cmp = true,
        diffview = true,
        gitsigns = true,
        mason = true,
        neo_tree = true,
        treesitter = true,
        which_key = true,
      },
    },
  },
  {
    "folke/tokyonight.nvim",
    lazy = true,
    opts = { style = "night" },
  },
  {
    "rebelot/kanagawa.nvim",
    lazy = true,
    opts = {},
  },
}
