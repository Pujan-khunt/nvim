-- Browse, solve, test, and submit LeetCode problems from an existing session
-- or a dedicated `nvim leetcode.nvim` instance. Authentication uses a browser cookie.
---@module "lazy"
---@type LazySpec
return {
  "kawre/leetcode.nvim",
  lazy = vim.fn.argv(0, -1) ~= "leetcode.nvim",
  cmd = "Leet",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "MunifTanjim/nui.nvim",
    "nvim-telescope/telescope.nvim",
  },
  keys = {
    { "<leader>lc", "<cmd>Leet<CR>", desc = "Open LeetCode" },
  },
  opts = {
    lang = "cpp",
    picker = { provider = "telescope" },
    plugins = { non_standalone = true },
  },
}
