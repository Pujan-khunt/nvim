-- Parser installation and syntax features. The rewritten main branch is a
-- deliberate exception to stable tags: old release tags expose a different API.
--- @module "lazy"
--- @type LazySpec
return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  version = false,
  build = ":TSUpdate",
  lazy = false, -- treesitter doesn't support lazy loading
  config = function()
    require("config.treesitter").setup()
  end,
}
