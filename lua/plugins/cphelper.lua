local function problem_dir()
  local dir = vim.fn.expand("%:p:h")
  if vim.fn.fnamemodify(dir, ":t") == "testcases" then
    dir = vim.fn.fnamemodify(dir, ":h")
  end
  return dir
end

local function testcase_dir()
  local dir = vim.fs.joinpath(problem_dir(), "testcases")
  vim.fn.mkdir(dir, "p")
  return dir
end

local keys = {
  {
    "<C-x>",
    function()
      if vim.bo.filetype ~= "cpp" then
        vim.notify("Open a C++ solution first")
        return
      end

      vim.cmd.update()
      local source = vim.fn.expand("%:p")
      local bin_dir = vim.fs.joinpath(problem_dir(), "bin")
      vim.fn.mkdir(bin_dir, "p")
      local binary = vim.fs.joinpath(bin_dir, "cpp.out")

      vim.cmd.lcd({ testcase_dir() })
      vim.g["cph#cpp#compile_command"] = {
        "g++", "-g", "-O0", source, "-o", binary,
      }
      require("cphelper.definitions").run_cmd.cpp = { binary }
      require("cphelper.process_tests").process({})
    end,
    desc = "Test current solution",
  },
}

for i = 1, 9 do
  local case = tostring(i)
  keys[#keys + 1] = {
    "<leader>" .. case,
    function()
      local dir = testcase_dir()
      vim.cmd("tabedit " .. vim.fn.fnameescape(vim.fs.joinpath(dir, "output" .. case)))
      vim.cmd("vsplit " .. vim.fn.fnameescape(vim.fs.joinpath(dir, "input" .. case)))
    end,
    desc = "Edit testcase " .. case,
  }
end

---@module "lazy"
---@type LazyConfig
return {
  "dchinmay2/cphelper.nvim",
  keys = keys,
}
