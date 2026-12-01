-- File, text, help, and symbol search. Picker-local mappings are intentionally
-- separate from normal editing mappings; cwd controls file and text searches.
--- @module "lazy"
--- @type LazySpec
local picker_title = "You can't spell advertisements without semen between the tits"

return {
  "nvim-telescope/telescope.nvim",
  cmd = "Telescope", -- Lazy load based on this command.
  dependencies = {
    "nvim-lua/plenary.nvim",
    { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
  },
  keys = {
    {
      "<leader>fd",
      function()
        require("telescope.builtin").find_files({
          cwd = vim.fn.getcwd(),
          hidden = true,
          follow = true, -- Follow symlinks to edit the original file.
        })
      end,
      desc = "Find files in current working directory",
    },
    {
      "<leader>fo",
      function()
        local theme = require("telescope.themes").get_dropdown({
          cwd = vim.fs.joinpath(vim.fn.stdpath("data"), "lazy"),
          hidden = true,
          follow = true, -- Follow symlinks to edit the original file.
          prompt_title = picker_title,
        })
        require("telescope.builtin").find_files(theme)
      end,
      desc = "Find installed plugin files",
    },
    {
      "<leader>lg",
      function()
        local theme = require("telescope.themes").get_dropdown({
          cwd = vim.fn.getcwd(),
          prompt_title = picker_title,
        })
        require("telescope.builtin").live_grep(theme)
      end,
      desc = "Live grep in current working directory",
    },
    {
      "<leader>fr",
      function()
        require("telescope.builtin").resume()
      end,
      desc = "Resume last opened picker",
    },
    {
      "<leader>fh",
      function()
        local theme = require("telescope.themes").get_ivy({
          lang = "en",
          layout_config = { height = 0.5 },
          prompt_title = picker_title,
        })
        require("telescope.builtin").help_tags(theme)
      end,
      desc = "Help tags picker",
    },
    {
      "<leader>ds",
      function()
        require("telescope.builtin").lsp_dynamic_workspace_symbols()
      end,
      mode = { "n" },
      desc = "Fuzzy find dynamic workspace symbols like functions, variables and classes",
    },
  },
  opts = {
    defaults = {
      dynamic_preview_title = true,

      -- Classic.
      results_title = picker_title,

      -- Hide environment files in pickers; this is a search filter, not access control.
      -- Ignore node_modules, .git and .class for obvious reasons
      file_ignore_patterns = { "%.env", "^node_modules/", ".git/", "%.class" },
      mappings = {
        -- See telescope.actions for more
        i = {
          ["<C-j>"] = "move_selection_next",
          ["<C-k>"] = "move_selection_previous",
          ["<C-v>"] = "file_vsplit",
          ["<C-h>"] = "file_split",
          ["<C-l>"] = "select_default",
          ["<C-o>"] = "close",
        },
      },
    },
  },
  config = function(_, opts)
    require("telescope").setup(opts)

    -- Telescope draws its own border windows and titles; a global winborder
    -- adds a native border on top of them that hides the title.
    local group = vim.api.nvim_create_augroup("telescope_winborder", { clear = true })
    local prev_winborder

    vim.api.nvim_create_autocmd("User", {
      group = group,
      pattern = "TelescopeFindPre",
      callback = function()
        if prev_winborder == nil then
          prev_winborder = vim.o.winborder
        end
        vim.o.winborder = "none"
      end,
    })

    vim.api.nvim_create_autocmd("BufWipeout", {
      group = group,
      callback = function(ev)
        if vim.bo[ev.buf].filetype == "TelescopePrompt" and prev_winborder ~= nil then
          vim.o.winborder = prev_winborder
          prev_winborder = nil
        end
      end,
    })
  end,
}
