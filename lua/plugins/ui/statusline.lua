-- One statusline for the whole editor: Git state, diagnostics, file information,
-- and the external formatters Conform can use for the current buffer.
--- @module "lazy"
--- @type LazySpec
return {
  "nvim-lualine/lualine.nvim",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  opts = {
    options = {
      theme = function()
        local theme = vim.deepcopy(require("lualine.themes.kanagawa"))
        for _, sections in pairs(theme) do
          for section, colors in pairs(sections) do
            -- Use the mode accent as text once its colored background is gone.
            if section == "a" and sections.b then
              colors.fg = sections.b.fg
            end
            colors.bg = "NONE"
          end
        end
        return theme
      end,
      globalstatus = true,
      component_separators = { left = "│", right = "│" },
      section_separators = { left = "", right = "" },
    },
    sections = {
      lualine_a = { "mode" },
      lualine_b = { "branch", "diff", "diagnostics" },
      lualine_c = {
        { "filename", path = 1 }, -- path = 1 shows the relative path
      },
      lualine_x = {
        function()
          local conform = require("conform")
          local status, formatters = pcall(conform.list_formatters_to_run, 0)
          if not status then
            return ""
          end

          local fmt_names = {}
          for _, formatter in ipairs(formatters) do
            table.insert(fmt_names, formatter.name)
          end

          if #fmt_names > 0 then
            return "󰷈 " .. table.concat(fmt_names, ", ")
          end
          return ""
        end,
        "encoding",
        "filetype",
      },
      lualine_y = { "progress" },
      lualine_z = { "location" },
    },
  },
}
