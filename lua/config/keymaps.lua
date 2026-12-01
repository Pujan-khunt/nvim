-- Global editor shortcuts only. Plugin actions stay next to their specifications;
-- LSP buffer-local actions live in config/lsp/attach.lua.
local map = vim.keymap.set

-- Quit everything forcefully.
map("n", "<C-q>", "<cmd>qa!<cr>", { desc = "Quit All" })

-- Move lines(selection) up and down.
map("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })

-- Persist selection while indenting
map("x", ">", ">gv", { desc = "Indent right" })
map("x", "<", "<gv", { desc = "Indent left" })

map("n", "<leader>e", vim.cmd.Oil, { desc = "Open Oil buffer" })
map("n", "<leader>ll", vim.cmd.Lazy, { desc = "Open Lazy UI" })
map("n", "<leader>lm", vim.cmd.Mason, { desc = "Open Mason UI" })

-- Close current (active) window
map({ "n", "v", "x" }, "<leader>q", vim.cmd.q, { desc = "Close current window" })

-- Create window splits
map("n", "<leader>v", vim.cmd.vsplit, { desc = "Create vertical split" })
map("n", "<leader>h", vim.cmd.split, { desc = "Create horizontal split" })

-- Open and close folds easily
map({ "n", "v" }, "H", "zc", { desc = "Close fold under the cursor" })
map({ "n", "v" }, "L", "zo", { desc = "Open fold under the cursor" })

-- Copy contents into clipboard
map({ "v" }, "<leader>y", '"+y', { desc = "Copy selection into clipboard" })

-- Cut contents into clipboard
map({ "x" }, "<leader>d", '"+d', { desc = "Cut selection into clipboard" })

-- Paste contents from clipboard
map({ "n", "x" }, "<leader>p", '"+p', { desc = "Paste from clipboard" })

-- Remap redo to Shift + U
map("n", "<S-u>", "<C-r>", { desc = "Redo" })

map("n", "m", "s", { desc = "Substitute character and enter Insert mode" })
map("n", "'", "/", { desc = "Start forward search" })

-- Scroll using vim motions while keeping things centered.
map({ "n", "t", "v" }, "<C-j>", "<C-d>zz", { desc = "Scroll Down (centered)" })
map({ "n", "t", "v" }, "<C-k>", "<C-u>zz", { desc = "Scroll Up (centered)" })

-- Easier lsp debugging
map("n", "<leader>dl", "<cmd>checkhealth vim.lsp<CR>", { desc = "Check vim.lsp health" })

-- Diffview also declares normal Ctrl-l. Keep that existing overlap visible until
-- the keybinding review; terminal Ctrl-l still navigates to the right window.
map({ "n", "t" }, "<C-h>", "<cmd>wincmd h<CR>", { desc = "Navigate to left window" })
map({ "n", "t" }, "<C-l>", "<cmd>wincmd l<CR>", { desc = "Navigate to right window" })

map("n", "<C-n>", "<cmd>cnext<CR>", { desc = "Navigate to next quickfix list item" })
map("n", "<C-p>", "<cmd>cprevious<CR>", { desc = "Navigate to previous quickfix list item" })
map("n", "<C-y>", function()
  if vim.g.quickfix_enabled == 1 then
    vim.g.quickfix_enabled = 0
    vim.cmd("cclose")
  else
    vim.g.quickfix_enabled = 1
    vim.cmd("copen")
  end
end, { desc = "Toggle quickfix window" })

-- Trouble also owns normal leader-cl; Visual mode retains this code-lens action.
map({ "n", "v" }, "<leader>cl", vim.lsp.codelens.run, { desc = "Open codelens" })

map({ "n", "v" }, "[t", "<cmd>tabprev<CR>", { desc = "Open Previous Tab" })
map({ "n", "v" }, "]t", "<cmd>tabnext<CR>", { desc = "Open Next Tab" })

map("n", "*", "*<S-N>", { desc = "Prevent moving to the next instance" })

map("n", "<Esc>", "<cmd>noh<CR>", { desc = "Remove search highlights" })

map("n", "<leader>tc", "<cmd>tabclose<CR>", { desc = "Close current tab" })

map("n", "<leader>fc", "<cmd>fc<CR>", { desc = "Close current floating window" })
