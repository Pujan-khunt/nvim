-- Explain partial key sequences. Only mappings with descriptions appear, so add
-- a useful desc whenever introducing a shortcut elsewhere in the configuration.
return {
  "folke/which-key.nvim",
  event = "VeryLazy",
  opts = {
    preset = "helix",
    -- Don't show keybinds which don't have a description
    filter = function(mapping)
      return mapping.desc and mapping.desc ~= ""
    end,
  },
  keys = {
    {
      "<leader>?",
      function()
        require("which-key").show({ global = false })
      end,
      desc = "Buffer Local Keymaps (which-key)",
    },
  },
}
