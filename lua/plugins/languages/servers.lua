-- Mason installs tools; lspconfig provides server defaults; Neovim runs clients.
-- Custom server startup and attachment behavior live in lua/config/lsp.lua.
--- @module "lazy"
--- @type LazySpec
return {
  "mason-org/mason-lspconfig.nvim",
  dependencies = {
    {
      "mason-org/mason.nvim",
      opts = {
        ui = {
          icons = {
            package_installed = "✓",
            package_pending = "➜",
            package_uninstalled = "✗",
          },
        },
      },
    },
    {
      "neovim/nvim-lspconfig",
    },
  },
  opts = {
    ensure_installed = {
      "astro",
      "ts_ls",
      "dockerls",
      "gopls",
      "lua_ls",
      "yamlls",
      "jdtls",
      "buf_ls",
      "tailwindcss",
      "clangd",
      "jsonls",
    },

    automatic_enable = {
      -- TypeScript servers are configured and enabled in config.lsp.
      exclude = { "lua_ls", "jdtls", "ts_ls", "tsc" },
    },
  },
}
