-- Teach lua_ls about Neovim and installed plugin APIs. Blink's LazyDev provider
-- is configured in completion/blink.lua so its source ordering has one owner.
--- @module "lazy"
--- @type LazySpec
return {
  "folke/lazydev.nvim",
  ft = "lua",
  opts = {},
}
