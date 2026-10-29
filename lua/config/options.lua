-- Global editor defaults. Set the leader before loading any plugin key handlers.
vim.g.mapleader = " "

local opt = vim.opt

-- Editing: spaces everywhere; Java's ftplugin overrides the width to four.
opt.expandtab = true
opt.tabstop = 2
opt.softtabstop = 2
opt.shiftwidth = 2
opt.confirm = true

-- Search: uppercase characters make an otherwise case-insensitive search exact.
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = true
opt.inccommand = "nosplit"

-- Navigation and layout. Preserve the screen position when opening splits.
opt.jumpoptions = "stack,view"
opt.splitbelow = true
opt.splitright = true
opt.splitkeep = "screen"
opt.linebreak = true
opt.foldlevel = 99
opt.foldlevelstart = 99

-- Presentation. Two sign columns prevent diagnostics and Git signs shifting text.
-- opt.number = true
-- opt.relativenumber = true
opt.signcolumn = "yes:2"
opt.termguicolors = true
opt.winborder = "rounded"

-- Keep undo history across sessions while avoiding swap files. stdpath respects
-- XDG directories and NVIM_APPNAME, unlike a hard-coded ~/.local/share/nvim path.
local undodir = vim.fs.joinpath(vim.fn.stdpath("data"), "undo")
vim.fn.mkdir(undodir, "p")
opt.undodir = undodir
opt.undofile = true
opt.swapfile = false
