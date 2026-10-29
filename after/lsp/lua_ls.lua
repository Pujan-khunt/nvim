-- lua_ls runs in Neovim's LuaJIT environment. LazyDev supplies workspace types;
-- avoid scanning the entire runtime manually or prompting for third-party libraries.
--- @type vim.lsp.Config
return {
  settings = {
    Lua = {
      hint = {
        enable = true,
      },
      runtime = {
        version = "LuaJIT",
      },
      workspace = {
        library = {},
        checkThirdParty = false,
      },
      telemetry = { enable = false },
    },
  },
}
