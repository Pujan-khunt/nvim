-- JDTLS needs fresh root/workspace settings for each Java buffer.
-- Keep the ftplugin small; runtime settings and integration live in one module.
require("config.lsp.java").setup()
