-- Debug Adapter Protocol client and UI. Language-specific launch configurations
-- live under lua/config/dap/; adapters are executables, not language servers.
return {
  "mfussenegger/nvim-dap",
  -- 0.10.0 reuses an open terminal channel on Neovim 0.12. The maintained
  -- branch fixes this by using native terminal jobs; lock the tested revision.
  branch = "master",
  version = false,
  cmd = {
    "DapContinue",
    "DapToggleBreakpoint",
    "DapStepOver",
    "DapStepInto",
    "DapStepOut",
    "DapTerminate",
  },
  keys = {
    {
      "<F5>",
      function()
        require("dap").continue()
      end,
      desc = "Debug: Start/Continue",
    },
    {
      "<F10>",
      function()
        require("dap").step_over()
      end,
      desc = "Debug: Step Over",
    },
    {
      "<F11>",
      function()
        require("dap").step_into()
      end,
      desc = "Debug: Step Into",
    },
    {
      "<F12>",
      function()
        require("dap").step_out()
      end,
      desc = "Debug: Step Out",
    },
    {
      "<leader>b",
      function()
        require("dap").toggle_breakpoint()
      end,
      desc = "Debug: Toggle Breakpoint",
    },
    {
      "<leader>duc",
      function()
        local dap = require("dap")
        if dap.session() then
          dap.terminate()
        end
        require("dapui").close()
      end,
      desc = "Stop debugging and close UI",
    },
    {
      "<leader>B",
      function()
        require("dap").set_breakpoint(vim.fn.input("Breakpoint condition: "))
      end,
      desc = "Debug: Conditional Breakpoint",
    },
  },
  dependencies = {
    "rcarriga/nvim-dap-ui",
    "nvim-neotest/nvim-nio", -- dependency for nvim-dap-ui
    {
      "jay-babu/mason-nvim-dap.nvim",
      -- This bridge needs Mason to be configured before it resolves packages.
      dependencies = { "mason-org/mason.nvim" },
      opts = {
        -- These are bridge adapter identifiers, not Mason package names.
        ensure_installed = {
          "codelldb", -- Mason package: codelldb (single-file C++)
          "delve", -- Mason package: delve
          "javadbg", -- Mason package: java-debug-adapter
          "javatest", -- Mason package: java-test
          "js", -- Mason package: js-debug-adapter
        },
      },
    },
  },
  config = function()
    local dap = require("dap")
    local dapui = require("dapui")

    --------------------------------------------------------------------
    -- Highlight colors and signs
    --------------------------------------------------------------------
    vim.api.nvim_set_hl(0, "DapBreakpoint", { link = "DiagnosticError" })
    vim.api.nvim_set_hl(0, "DapStopped", { link = "String" })
    vim.fn.sign_define(
      "DapBreakpoint",
      { text = "●", texthl = "DapBreakpoint", linehl = "", numhl = "" }
    )
    vim.fn.sign_define(
      "DapBreakpointCondition",
      { text = "◆", texthl = "DapBreakpoint", linehl = "", numhl = "" }
    )
    vim.fn.sign_define(
      "DapStopped",
      { text = "▶", texthl = "DapStopped", linehl = "CursorLine", numhl = "" }
    )

    dapui.setup()

    -- Automatically toggle the UI
    dap.listeners.before.attach.dapui_config = function()
      dapui.open()
    end
    dap.listeners.before.launch.dapui_config = function()
      dapui.open()
    end
    dap.listeners.before.event_terminated.dapui_config = function()
      dapui.close()
    end
    dap.listeners.before.event_exited.dapui_config = function()
      dapui.close()
    end

    --------------------------------------------------------------------
    -- Node.js / JavaScript / TypeScript
    --------------------------------------------------------------------
    require("config.dap.node").setup(dap)
    require("config.dap.cpp").setup(dap)
  end,
}
