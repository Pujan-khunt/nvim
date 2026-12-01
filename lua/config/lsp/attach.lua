-- Buffer-local language actions are installed only after a client attaches.
-- Keep these out of global keymaps so non-code buffers keep their normal behavior.
local M = {}

function M.setup()
  vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("config_lsp_attach", { clear = true }),
    callback = function(args)
      local bufnr = args.buf
      local client = vim.lsp.get_client_by_id(args.data.client_id)

      if client then
        -- Prevents gopls from attaching onto buffers opened by vim-fugitive plugin.
        if client.name == "gopls" then
          local buf_name = vim.api.nvim_buf_get_name(bufnr)
          if buf_name:match("^fugitive://") then
            vim.lsp.buf_detach_client(bufnr, client.id)
            return
          end
          -- Disable semantic tokens from jdtls
        elseif client.name == "jdtls" then
          client.server_capabilities.semanticTokensProvider = nil
        end
      end

      local function map(mode, keybind, command, description)
        vim.keymap.set(mode, keybind, command, { desc = description, buffer = bufnr })
      end

      map("n", "gd", vim.lsp.buf.definition, "LSP: Go to Definition")
      map("n", "gD", vim.lsp.buf.declaration, "LSP: Go to Declaration")
      map("n", "go", vim.lsp.buf.type_definition, "LSP: Go to Type Definition")
      map("n", "gi", function()
        require("telescope.builtin").lsp_implementations()
      end, "LSP: Go to Implementation")
      map("n", "gr", function()
        require("telescope.builtin").lsp_references()
      end, "LSP: Go to References")
      map(
        "n",
        "<leader>ws",
        "<cmd>Telescope lsp_dynamic_workspace_symbols<cr>",
        "LSP: Show Workspace Symbols"
      )
      map("n", "K", vim.lsp.buf.hover, "LSP: Hover Documentation")
      map("n", "M", vim.lsp.buf.signature_help, "LSP: Signature Help")
      map("n", "<leader>rn", vim.lsp.buf.rename, "LSP: Rename")
      map({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, "LSP: Code Action")

      map("n", "<leader>ld", function()
        local clients = vim.lsp.get_active_clients({ bufnr = 0 })
        if #clients > 0 then
          vim.lsp.buf_detach_client(0, clients[1].id)
        end
      end, "LSP: Disable LSP for buffer")

      -- Keybind to toggle them
      vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
      map("n", "<leader>th", function()
        vim.lsp.inlay_hint.enable(
          not vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr }),
          { bufnr = bufnr }
        )
      end, "LSP: Toggle Inlay Hints")

      map("n", "<leader>tl", function()
        vim.lsp.codelens.enable(
          not vim.lsp.codelens.is_enabled({ bufnr = bufnr }),
          { bufnr = bufnr }
        )
      end, "LSP: Toggle CodeLens")

      map("n", "<leader>of", vim.diagnostic.open_float, "Diagnostic: Show line diagnostics")
      map("n", "<leader>ol", vim.diagnostic.setloclist, "Diagnostic: Open location list")
    end,
  })
end

return M
