-- Close and rename markup tags using syntax information. This complements
-- paired-character editing; it understands tag names rather than just brackets.
--- @module "lazy"
--- @type LazySpec
return {
  "windwp/nvim-ts-autotag",
  event = { "BufReadPre", "BufNewFile" },
  opts = {},
}
