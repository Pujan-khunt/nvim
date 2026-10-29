-- Share workspace discovery between the legacy and native TypeScript clients.
-- Selection is based only on the project's compiler, never a global tsc binary.
local M = {}

function M.setup()
  -- Share lspconfig's workspace discovery and Deno exclusions between both servers.
  local root_dir = vim.lsp.config.ts_ls.root_dir
  local native_bins = {}

  local function native_bin(root)
    if native_bins[root] ~= nil then
      return native_bins[root]
    end

    -- Never substitute a global compiler for the project's TypeScript version.
    local bin = vim.fs.joinpath(root, "node_modules", ".bin", "tsc")
    native_bins[root] = false
    if vim.fn.executable(bin) == 1 then
      local ok, result = pcall(function()
        return vim.system({ bin, "--version" }, { text = true }):wait(2000)
      end)
      local version = ok and result and result.code == 0 and vim.version.parse(result.stdout or "")
      if version and version.major >= 7 then
        native_bins[root] = bin
      end
    end

    -- Cache successful and failed probes; restart Neovim after dependency changes.
    return native_bins[root]
  end

  local function select_root(native)
    return function(bufnr, on_dir)
      root_dir(bufnr, function(root)
        if (native_bin(root) ~= false) == native then
          on_dir(root)
        end
      end)
    end
  end

  vim.lsp.config("ts_ls", { root_dir = select_root(false) })
  vim.lsp.config("tsc", {
    root_dir = select_root(true),
    cmd = function(dispatchers, config)
      local bin =
        assert(native_bin(config.root_dir), "No project-local TypeScript 7 compiler found")
      return vim.lsp.rpc.start({ bin, "--lsp", "--stdio" }, dispatchers)
    end,
  })
end

return M
