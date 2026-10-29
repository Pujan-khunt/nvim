-- Bootstrap the plugin manager. Every other plugin is declared by workflow below;
-- config modules contain editor behavior and do not install plugins themselves.
local lazypath = vim.fs.joinpath(vim.fn.stdpath("data"), "lazy", "lazy.nvim")

if not vim.uv.fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out =
    vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  -- Explicit imports make the available workflows visible without custom loaders.
  -- Each file owns one plugin's settings; related dependencies stay with its spec.
  spec = {
    { import = "plugins.ui" },
    { import = "plugins.completion" },
    { import = "plugins.editor" },
    { import = "plugins.navigation" },
    { import = "plugins.git" },
    { import = "plugins.languages" },
    { import = "plugins.debugging" },
    { import = "plugins.terminal" },
    { import = "plugins.markdown" },
    { import = "plugins.cphelper" },
    { import = "plugins.leetcode" },
  },
  -- Follow stable releases when available; plugins without release tags use
  -- their maintained branch. Explicit branch/API exceptions are documented inline.
  defaults = { version = "*" },
  ui = { border = "rounded" },
  install = { colorscheme = { "habamax" } },
  -- Check for plugin updates but don't notify to prevent annoying messages.
  checker = { enabled = true, notify = false },
  -- Detect local config edits without interrupting editing with notifications.
  change_detection = { enabled = true, notify = false },
})
