-- Completion UI, source ordering, snippets, and signature help belong together.
-- Language servers supply the results; Blink decides how they are presented.
--- @module "lazy"
--- @type LazySpec
return {
  "saghen/blink.cmp",

  ---@module 'blink.cmp'
  ---@type blink.cmp.Config
  opts = {
    -- No preset: every completion key is intentional. "fallback" lets ordinary
    -- editing continue when the completion/snippet action has nothing to do.
    keymap = {
      preset = "none",
      -- Navigation in completion window
      ["<C-j>"] = { "show", "select_next", "fallback" },
      ["<C-k>"] = { "show", "select_prev", "fallback" },

      -- Accept currently selected entry from completion window
      -- Snippet navigation
      ["<C-l>"] = { "select_and_accept", "snippet_forward", "fallback" },
      ["<C-h>"] = { "snippet_backward", "fallback" },

      ["<C-p>"] = { "show_signature", "hide_signature", "fallback" },

      -- Documentation navigation
      ["<C-u>"] = { "scroll_documentation_up", "fallback" },
      ["<C-d>"] = { "scroll_documentation_down", "fallback" },
    },

    appearance = {
      nerd_font_variant = "normal",
    },

    -- Preselect without inserting a preview. Documentation opens after a short delay.
    completion = {
      accept = { auto_brackets = { enabled = true } },
      list = { selection = { preselect = true, auto_insert = false } },
      ghost_text = { enabled = true, show_with_selection = true },
      menu = {
        border = "rounded",
        scrolloff = 1,
        scrollbar = false,
        draw = {
          padding = 1,
          gap = 1,
          columns = {
            { "kind_icon" },
            { "label", "label_description", gap = 1 },
            { "kind" },
            { "source_name" },
          },
        },
      },
      documentation = {
        window = {
          border = "rounded",
          scrollbar = false,
          winhighlight = "Normal:BlinkCmpDoc,FloatBorder:BlinkCmpDocBorder,EndOfBuffer:BlinkCmpDoc",
        },
        auto_show = true,
        auto_show_delay_ms = 500,
      },
    },
    -- This is the previously merged effective source list, now defined once.
    -- The snippets source uses Neovim's snippet support; no collection is installed.
    sources = {
      per_filetype = {
        lua = { inherit_defaults = true },
      },
      default = { "lazydev", "lsp", "path", "snippets", "buffer" },
      providers = {
        lazydev = {
          name = "LazyDev",
          module = "lazydev.integrations.blink",
          score_offset = 100,
        },
      },
    },

    signature = { enabled = true, window = { show_documentation = false } },
    -- A missing native matcher is an error by choice; see the version/build guide.
    fuzzy = { implementation = "rust" },
  },
}
