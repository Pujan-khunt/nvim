-- Git's repository interface inside Neovim: status, staging, commits, and commands.
-- Keep the existing leader-g entry point while reviewing the broader Git workflow.
--- @module "lazy"
--- @type LazySpec
return {
  "tpope/vim-fugitive",
  keys = {
    {
      "<leader>g",
      "<cmd>Git<CR>",
      mode = { "n", "v" },
      desc = "Open Vim Fugitive",
    },
  },
}
