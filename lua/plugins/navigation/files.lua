-- Edit a directory like a buffer; :write applies the filesystem operations.
-- Simple edits skip confirmation and deleted files go to the system trash.
--- @module "lazy"
--- @type LazySpec
return {
  "stevearc/oil.nvim",

  --- @module "oil"
  --- @type oil.SetupOpts
  opts = {
    columns = {
      "icon",
    },
    skip_confirm_for_simple_edits = true,
    delete_to_trash = true,
    watch_for_changes = true,
    keymaps = {
      ["l"] = { "actions.select", mode = "n" },
      ["h"] = { "actions.parent", mode = "n" },
      ["<C-v>"] = { "actions.select", opts = { vertical = true } },
      ["<C-h>"] = { "actions.select", opts = { horizontal = true } },
    },
  },
}
