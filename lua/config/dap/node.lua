-- Node adapter and JavaScript/TypeScript launch profiles. The Iny profile is
-- intentionally project-specific; the attach profiles work with any Node project.
local M = {}

function M.setup(dap)
  local mason_path = vim.fn.stdpath("data") .. "/mason/packages/js-debug-adapter"

  dap.adapters["pwa-node"] = {
    type = "server",
    host = "127.0.0.1",
    port = "${port}",
    executable = {
      command = "node",
      args = {
        mason_path .. "/js-debug/src/dapDebugServer.js",
        "${port}",
        "127.0.0.1",
      },
    },
  }

  local node_configs = {
    {
      type = "pwa-node",
      request = "attach",
      name = "Attach to Node (127.0.0.1:9229)",
      address = "127.0.0.1",
      port = 9229,
      cwd = "${workspaceFolder}",
      sourceMaps = true,
      continueOnAttach = true,
      resolveSourceMapLocations = {
        "${workspaceFolder}/**",
        "!**/node_modules/**",
      },
      skipFiles = {
        "<node_internals>/**",
        "node_modules/**",
      },
    },
    {
      type = "pwa-node",
      request = "attach",
      name = "Attach to Node process (pick PID)",
      processId = require("dap.utils").pick_process,
      cwd = "${workspaceFolder}",
      sourceMaps = true,
      continueOnAttach = true,
      resolveSourceMapLocations = {
        "${workspaceFolder}/**",
        "!**/node_modules/**",
      },
      skipFiles = {
        "<node_internals>/**",
        "node_modules/**",
      },
    },
    {
      type = "pwa-node",
      request = "launch",
      name = "Launch Current File (tsx)",
      program = "${file}",
      runtimeExecutable = "npx",
      runtimeArgs = { "tsx", "--env-file=.env" },
      cwd = "${workspaceFolder}",
      sourceMaps = true,
      resolveSourceMapLocations = {
        "${workspaceFolder}/**",
        "!**/node_modules/**",
      },
      skipFiles = {
        "<node_internals>/**",
        "node_modules/**",
      },
    },
  }

  dap.configurations.javascript = node_configs
  dap.configurations.typescript = node_configs
  dap.configurations.javascriptreact = node_configs
  dap.configurations.typescriptreact = node_configs
end

return M
