-- Minimal, fast Neovim config. Works with zero plugins; lua/plugins.lua adds a few if git is available.
vim.g.mapleader = " "
vim.g.maplocalleader = " "

local o = vim.opt
o.number = true
o.relativenumber = true
o.cursorline = true
o.signcolumn = "yes"
o.scrolloff = 8
o.sidescrolloff = 8
o.wrap = false
o.termguicolors = true
o.mouse = "a"
o.ignorecase = true
o.smartcase = true
o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2
o.smartindent = true
o.splitright = true
o.splitbelow = true
o.undofile = true
o.swapfile = false
o.updatetime = 250
o.timeoutlen = 400
o.completeopt = { "menu", "menuone", "noselect" }
o.confirm = true            -- ask instead of failing on unsaved changes
o.breakindent = true
o.inccommand = "split"      -- live preview of :s substitutions
o.pumheight = 12
o.showmode = false          -- lualine already shows the mode
o.laststatus = 3
o.fillchars = { eob = " " }
o.foldlevelstart = 99
o.virtualedit = "block"
o.colorcolumn = "100"
o.autoread = true
vim.g.netrw_banner = 0      -- tidy :Explore
vim.g.netrw_liststyle = 3
o.list = true
o.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

-- Only use the system clipboard if a provider exists (avoids warnings over SSH)
for _, exe in ipairs({ "pbcopy", "wl-copy", "xclip", "xsel", "win32yank.exe" }) do
  if vim.fn.executable(exe) == 1 then
    o.clipboard = "unnamedplus"
    break
  end
end

-- Keymaps
local map = vim.keymap.set
map("n", "<Esc>", "<cmd>nohlsearch<CR>")
map("n", "<leader>w", "<cmd>write<CR>", { desc = "Save" })
map("n", "<leader>q", "<cmd>quit<CR>", { desc = "Quit" })
map("n", "<leader>e", "<cmd>Explore<CR>", { desc = "File explorer" })
map("n", "<C-h>", "<C-w>h")
map("n", "<C-j>", "<C-w>j")
map("n", "<C-k>", "<C-w>k")
map("n", "<C-l>", "<C-w>l")
map("n", "<S-h>", "<cmd>bprevious<CR>")
map("n", "<S-l>", "<cmd>bnext<CR>")
map("v", "<", "<gv")
map("v", ">", ">gv")
map("v", "J", ":m '>+1<CR>gv=gv")
map("v", "K", ":m '<-2<CR>gv=gv")
map("n", "<C-d>", "<C-d>zz")
map("n", "<C-u>", "<C-u>zz")
map("n", "n", "nzzzv")
map("n", "N", "Nzzzv")
map("x", "<leader>p", [["_dP]], { desc = "Paste without yanking" })

map("n", "<leader>bd", "<cmd>bdelete<CR>", { desc = "Close buffer" })
map("n", "<leader>sv", "<cmd>vsplit<CR>", { desc = "Split right" })
map("n", "<leader>sh", "<cmd>split<CR>", { desc = "Split below" })
map("n", "<leader>sx", "<C-w>c", { desc = "Close split" })
map("n", "<leader>so", "<C-w>o", { desc = "Keep only this split" })
map("n", "<C-Up>", "<cmd>resize +2<CR>")
map("n", "<C-Down>", "<cmd>resize -2<CR>")
map("n", "<C-Left>", "<cmd>vertical resize -2<CR>")
map("n", "<C-Right>", "<cmd>vertical resize +2<CR>")
map("n", "<leader>a", "ggVG", { desc = "Select all" })
map("n", "<leader>y", [["+yy]], { desc = "Yank line to system clipboard" })
map("v", "<leader>y", [["+y]], { desc = "Yank to system clipboard" })
map("n", "<leader>x", "<cmd>!chmod +x %<CR>", { desc = "chmod +x this file" })
map("n", "<leader>rs", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], { desc = "Replace word under cursor" })
map("n", "<leader>d", vim.diagnostic.open_float, { desc = "Show diagnostic" })
map("t", "<Esc><Esc>", [[<C-\><C-n>]], { desc = "Leave terminal mode" })
map("n", "<leader>t", "<cmd>botright 12split | terminal<CR>", { desc = "Terminal" })

-- Autocommands
local aug = vim.api.nvim_create_augroup("user_config", { clear = true })

vim.api.nvim_create_autocmd("TextYankPost", {
  group = aug,
  callback = function()
    (vim.hl or vim.highlight).on_yank({ timeout = 150 })
  end,
})

vim.api.nvim_create_autocmd("BufWritePre", {
  group = aug,
  callback = function()
    if vim.bo.filetype == "markdown" then return end
    local view = vim.fn.winsaveview()
    vim.cmd([[keeppatterns %s/\s\+$//e]])
    vim.fn.winrestview(view)
  end,
})

vim.api.nvim_create_autocmd("BufReadPost", {
  group = aug,
  callback = function()
    local mark = vim.api.nvim_buf_get_mark(0, '"')
    local last = vim.api.nvim_buf_line_count(0)
    if mark[1] > 0 and mark[1] <= last then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

vim.api.nvim_create_autocmd("FocusGained", { group = aug, command = "checktime" })  -- reload files changed outside

vim.api.nvim_create_autocmd("VimResized", { group = aug, command = "wincmd =" })     -- keep splits equal

vim.api.nvim_create_autocmd("FileType", {
  group = aug,
  pattern = { "help", "qf", "man", "checkhealth" },
  callback = function(ev) vim.keymap.set("n", "q", "<cmd>close<CR>", { buffer = ev.buf, silent = true }) end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = aug,
  pattern = { "gitcommit", "markdown", "text" },
  callback = function() vim.opt_local.wrap = true; vim.opt_local.spell = true; vim.opt_local.colorcolumn = "" end,
})

vim.api.nvim_create_autocmd("TermOpen", {
  group = aug,
  callback = function() vim.opt_local.number = false; vim.opt_local.relativenumber = false; vim.cmd("startinsert") end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = aug,
  pattern = { "python", "go", "rust", "c", "cpp" },
  callback = function() vim.opt_local.shiftwidth = 4; vim.opt_local.tabstop = 4 end,
})

-- Fallback colorscheme, then plugins (errors never block startup)
pcall(vim.cmd.colorscheme, "habamax")
local ok, err = pcall(require, "plugins")
if not ok then vim.notify("plugins.lua: " .. tostring(err), vim.log.levels.WARN) end
