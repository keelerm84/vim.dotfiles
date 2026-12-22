return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    dependencies = {
      "catppuccin",
    },
    lazy = false,
    config = function()
      local palette = require("catppuccin.palettes").get_palette("mocha")

      vim.api.nvim_set_hl(0, "@variable.php", { fg = palette.blue })

      -- Install parsers
      require("nvim-treesitter").install(require("config.packs").get_parsers())
    end,
    build = ':TSUpdate',
  },
}
