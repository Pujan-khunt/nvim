-- Single-file C++ debugging: save, compile asynchronously, then launch CodeLLDB.
-- Keep debug binaries in Neovim's cache, separate from cphelper's test builds.
local M = {}
local building = false

function M.setup(dap)
  local adapter = vim.fs.joinpath(vim.fn.stdpath("data"), "mason", "bin", "codelldb")
  dap.adapters.codelldb = { type = "executable", command = adapter }
  dap.defaults.codelldb.terminal_win_cmd = "botright 12new"

  local function configuration(input_file)
    return setmetatable({
      name = "C++: Debug current file",
      type = "codelldb",
      request = "launch",
      -- CodeLLDB's default "simple" evaluator cannot dereference STL iterators.
      expressions = "native",
    }, {
      -- DAP calls this inside its launch coroutine, before opening the debug UI.
      __call = function(base)
        local config = vim.deepcopy(base)
        setmetatable(config, nil)
        local function abort(message)
          vim.notify(message, vim.log.levels.ERROR, { title = "C++ debug" })
          config.program = dap.ABORT
          return config
        end

        local source = vim.api.nvim_buf_get_name(0)
        if vim.bo.filetype ~= "cpp" or source == "" or vim.bo.buftype ~= "" then
          return abort("Open a saved C++ source file with a main() function first.")
        end
        if building then
          return abort("A C++ debug build is already running.")
        end
        if vim.fn.executable("g++") ~= 1 then
          return abort("g++ is required to build the current C++ file.")
        end
        if vim.fn.executable(adapter) ~= 1 then
          return abort("CodeLLDB is not installed yet. Run :MasonInstall codelldb.")
        end

        local cwd = vim.fs.dirname(source)
        if input_file and input_file ~= "" then
          local path = vim.fn.expand(input_file)
          if not vim.startswith(path, "/") then
            path = vim.fs.joinpath(cwd, path)
          end
          if vim.fn.filereadable(path) ~= 1 then
            return abort("Cannot read input file: " .. path)
          end
          config.stdio = { path, vim.NIL, vim.NIL }
        end

        local saved, save_error = pcall(vim.cmd.update)
        if not saved then
          return abort("Could not save source: " .. tostring(save_error))
        end
        local dir = vim.fs.joinpath(vim.fn.stdpath("cache"), "cpp-debug", vim.fn.sha256(source))
        vim.fn.mkdir(dir, "p")
        local binary = vim.fs.joinpath(dir, "program")
        local command = {
          "g++",
          "-std=c++17",
          "-g",
          "-O0",
          "-fno-omit-frame-pointer",
          "-Wall",
          "-Wextra",
          source,
          "-o",
          binary,
        }
        local co = coroutine.running()
        building = true
        vim.notify("Building " .. vim.fs.basename(source) .. "…", vim.log.levels.INFO, {
          title = "C++ debug",
        })
        local on_exit = vim.schedule_wrap(function(result)
          building = false
          local resumed, resume_error = coroutine.resume(co, result)
          if not resumed then
            vim.notify(tostring(resume_error), vim.log.levels.ERROR, { title = "C++ debug" })
          end
        end)
        local started, process = pcall(vim.system, command, { cwd = cwd, text = true }, on_exit)
        if not started then
          building = false
          return abort("Could not start g++: " .. tostring(process))
        end
        local result = coroutine.yield()
        if result.code ~= 0 then
          vim.fn.setqflist({}, " ", {
            title = "C++ debug build: " .. vim.fs.basename(source),
            lines = vim.split((result.stderr or "") .. (result.stdout or ""), "\n"),
            efm = vim.o.errorformat,
          })
          vim.cmd.copen()
          return abort("Compilation failed. See quickfix; debugging was not started.")
        end

        config.program = binary
        config.cwd = cwd
        config.args = {}
        config.stopOnEntry = false
        config.terminal = "integrated"
        return config
      end,
    })
  end

  dap.configurations.cpp = { configuration() }
  vim.api.nvim_create_user_command("CppDebug", function(opts)
    dap.run(configuration(opts.fargs[1]))
  end, {
    nargs = "?",
    complete = "file",
    desc = "Build/debug current C++ file; optional stdin file relative to the source directory",
  })
end

return M
