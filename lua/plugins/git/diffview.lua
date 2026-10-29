-- Review repository changes and file history in dedicated diff tabs. Ctrl-l is
-- currently a global panel toggle; its navigation conflict is documented for review.
--- @module "lazy"
--- @type LazySpec
return {
  "sindrets/diffview.nvim",
  lazy = false,
  keys = {
    {
      "<c-l>",
      mode = { "n" },
      "<cmd>DiffviewToggleFiles<CR>",
      desc = "Toggle File Explorer in Diffview",
    },
    {
      "<leader>da",
      mode = { "n" },
      function()
        if require("diffview.lib").get_current_view() then
          vim.cmd("DiffviewClose")
        else
          vim.cmd("DiffviewOpen")
        end
      end,
      desc = "Toggle Diffview for all staged + unstaged changes",
    },
    {
      "<leader>dx",
      mode = { "n" },
      "<cmd>DiffviewClose<CR>",
      desc = "Close Diffview",
    },
    {
      "<leader>fj",
      mode = { "n" },
      "<cmd>DiffviewFileHistory<CR>",
      desc = "View file history for every commit using Diffview",
    },

    {
      "<leader>fk",
      mode = { "n" },
      function()
        local current_file = vim.api.nvim_buf_get_name(0)

        if current_file == "" or vim.fn.filereadable(current_file) == 0 then
          vim.notify("Not a valid file, skipping file history", vim.log.levels.WARN)
          return
        end

        vim.cmd(string.format("DiffviewFileHistory %s", vim.fn.fnameescape(current_file)))
      end,
      desc = "View file history for current file using Diffview",
    },
  },
  opts = {
    keymaps = {
      view = {
        {
          "n",
          "<C-n>",
          function()
            require("diffview.actions").select_next_entry()
          end,
          { desc = "Open the diff for the next file" },
        },
        {
          "n",
          "<C-p>",
          function()
            require("diffview.actions").select_prev_entry()
          end,
          { desc = "Open the diff for the previous file" },
        },
      },
    },
  },
}
