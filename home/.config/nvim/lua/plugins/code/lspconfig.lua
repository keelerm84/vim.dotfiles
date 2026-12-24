return {
  { "neovim/nvim-lspconfig" },
  {
    "mason-org/mason.nvim",
    dependencies = {
      "mason-org/mason-lspconfig.nvim",
      "neovim/nvim-lspconfig",
      {
        "WhoIsSethDaniel/mason-tool-installer.nvim",
        config = function()
          require("mason").setup()

          -- Mason has no linux-arm64 builds of these tools.
          local no_arm64 = { clangd = true, starpls = true, checkmake = true, fourmolu = true }
          local is_arm64 = vim.uv.os_uname().machine == "aarch64"

          require("mason-tool-installer").setup({
            ensure_installed = vim.tbl_filter(function(tool)
              return not (is_arm64 and no_arm64[tool])
            end, require("config.packs").get_mason_tools()),
          })

          require("mason-lspconfig").setup({
            automatic_enable = {
              exclude = {
                "rust_analyzer", -- rustaceanvim starts its own client
                "phpactor", -- intelephense covers PHP
                "pylsp", -- pyright and ruff cover Python
                "stimulus_ls",
              },
            },
          })

          vim.lsp.config("lua_ls", {
            settings = {
              Lua = {
                diagnostics = { globals = { "vim" } },
                completion = { callSnippet = "Replace" },
              },
            },
          })

          -- The key lives outside the repo; without the file, intelephense runs unlicensed.
          local licence_file = vim.fn.stdpath("config") .. "/intelephense-licence.txt"
          local licence = vim.fn.filereadable(licence_file) == 1 and vim.fn.readfile(licence_file)[1] or nil

          vim.lsp.config("intelephense", {
            init_options = { licenceKey = licence },
            settings = {
              intelephense = {
                format = {
                  enable = false,
                },
              },
            },
          })

          vim.lsp.config("stylua", {
            settings = {
              indent_type = "Spaces",
            },
          })
        end,
      },
    },
    init = function()
      vim.keymap.set("n", "[d", function() vim.diagnostic.jump({ count = -1 }) end, { desc = "Prev diagnostic" })
      vim.keymap.set("n", "]d", function() vim.diagnostic.jump({ count = 1 }) end, { desc = "Next diagnostic" })
      vim.keymap.set("n", "gd", vim.lsp.buf.definition, { desc = "Go to definition" })
    end,
  },
}
