-- Java-specific refactoring, test, and debugger integration on top of JDTLS.
-- after/ftplugin/java.lua starts the server once the Java filetype is available.
--- @module "lazy"
--- @type LazySpec
return {
  "mfussenegger/nvim-jdtls",
  -- Stable 0.2.0 lacks extended_symbols(), which the existing Java workflow uses.
  -- Follow the maintained branch until a compatible stable release is published.
  branch = "master",
  version = false,
  ft = "java",
  -- Java's ftplugin registers DAP integration when the language server attaches.
  dependencies = { "mfussenegger/nvim-dap" },
}
