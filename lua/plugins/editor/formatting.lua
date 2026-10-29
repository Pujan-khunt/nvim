-- Format asynchronously after saving. Prefer an installed external formatter;
-- fall back to the buffer's LSP formatter when no external formatter is available.
--- @module "lazy"
--- @type LazySpec
return {
  "stevearc/conform.nvim",

  --- @module "conform"
  --- @type conform.setupOpts
  opts = {
    formatters_by_ft = {
      lua = { "stylua" },
      html = { "prettier" },
    },
    --- @type conform.FormatOpts
    format_after_save = {
      async = true,
      lsp_format = "fallback",
      stop_after_first = true,
    },
  },
}
