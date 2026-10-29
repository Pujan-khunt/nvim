-- Kanagawa owns editor colors. Load it before other UI plugins so their highlights
-- inherit the theme; compiled colors need :KanagawaCompile after customization.
--- @module "lazy"
--- @type LazySpec
return {
  "rebelot/kanagawa.nvim",
  priority = 1000,
  --- @module "kanagawa"
  --- @type KanagawaConfig
  opts = {
    -- NOTE: When 'true' the following command needs to be run everytime this config file is changed.
    -- `<cmd>KanagawaCompile<CR>`
    transparent = true,
    compile = true,
    colors = {
      theme = {
        all = {
          ui = {
            bg_gutter = "none",
          },
        },
      },
    },
    overrides = function(colors)
      local theme = colors.theme
      return {
        NormalFloat = { bg = "none" },
        FloatBorder = { bg = "none" },
        FloatTitle = { bg = "none" },

        -- Save an hlgroup with dark background and dimmed foreground
        -- so that you can use it where your still want darker windows.
        -- E.g.: autocmd TermOpen * setlocal winhighlight=Normal:NormalDark
        NormalDark = { fg = theme.ui.fg_dim, bg = theme.ui.bg_m3 },

        -- Popular plugins that open floats will link to NormalFloat by default;
        -- set their background accordingly if you wish to keep them dark and borderless
        LazyNormal = { bg = theme.ui.bg_m3, fg = theme.ui.fg_dim },
        MasonNormal = { bg = theme.ui.bg_m3, fg = theme.ui.fg_dim },
      }
    end,
  },
  config = function(_, opts)
    require("kanagawa").setup(opts)
    vim.api.nvim_create_autocmd("ColorScheme", {
      group = vim.api.nvim_create_augroup("transparent_statusline", { clear = true }),
      callback = function()
        -- The base background shows through Lualine's transparent sections.
        -- Apply after loading so existing compiled themes are covered too.
        for _, name in ipairs({ "StatusLine", "StatusLineNC" }) do
          local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
          hl.bg = nil
          hl.ctermbg = nil
          hl.reverse = nil
          vim.api.nvim_set_hl(0, name, hl)
        end
      end,
    })
    -- Apply colors at priority 1000, before Lualine reads the active palette.
    vim.cmd("colorscheme kanagawa")
  end,
}
