-- lazy.nvim bootstrap + a small, stable plugin set.
-- Needs Neovim >= 0.9 and git; otherwise this file does nothing.
if vim.fn.has("nvim-0.9") == 0 or vim.fn.executable("git") == 0 then return end

local uv = vim.uv or vim.loop
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not uv.fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none", "--branch=stable",
    "https://github.com/folke/lazy.nvim.git", lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  {
    "catppuccin/nvim", name = "catppuccin", priority = 1000,
    config = function()
      require("catppuccin").setup({ flavour = "mocha" })
      vim.cmd.colorscheme("catppuccin")
    end,
  },
  { "nvim-lualine/lualine.nvim", opts = { options = { theme = "auto", globalstatus = true } } },
  {
    "lewis6991/gitsigns.nvim",
    opts = {
      on_attach = function(buf)
        local gs = require("gitsigns")
        local m = function(l, r, d) vim.keymap.set("n", l, r, { buffer = buf, desc = d }) end
        m("]h", function() gs.nav_hunk("next") end, "Next hunk")
        m("[h", function() gs.nav_hunk("prev") end, "Previous hunk")
        m("<leader>hp", gs.preview_hunk, "Preview hunk")
        m("<leader>hs", gs.stage_hunk, "Stage hunk")
        m("<leader>hr", gs.reset_hunk, "Reset hunk")
        m("<leader>hb", gs.blame_line, "Blame line")
      end,
    },
  },
  { "folke/which-key.nvim", event = "VeryLazy", opts = {} },           -- press <leader> and wait: shows all keys
  { "windwp/nvim-autopairs", event = "InsertEnter", opts = {} },        -- auto-close ( [ { " '
  { "kylechui/nvim-surround", event = "VeryLazy", opts = {} },          -- ys{motion}{char}, ds{char}, cs{old}{new}
  { "numToStr/Comment.nvim", event = "VeryLazy", opts = {} },           -- gcc / gc{motion} / gc in visual
  { "lukas-reineke/indent-blankline.nvim", main = "ibl", event = "VeryLazy", opts = { scope = { enabled = false } } },
  { "NvChad/nvim-colorizer.lua", event = "VeryLazy", opts = { user_default_options = { names = false } } },  -- shows #hex colors
  {
    "nvim-telescope/telescope.nvim", branch = "0.1.x",
    dependencies = { "nvim-lua/plenary.nvim" },
    keys = {
      { "<leader>ff", "<cmd>Telescope find_files<CR>", desc = "Find files" },
      { "<leader>fg", "<cmd>Telescope live_grep<CR>",  desc = "Grep (needs ripgrep)" },
      { "<leader>fb", "<cmd>Telescope buffers<CR>",    desc = "Buffers" },
      { "<leader>fh", "<cmd>Telescope help_tags<CR>",  desc = "Help" },
      { "<leader>fr", "<cmd>Telescope oldfiles<CR>",   desc = "Recent files" },
      { "<leader>fw", "<cmd>Telescope grep_string<CR>", desc = "Grep word under cursor" },
      { "<leader>fk", "<cmd>Telescope keymaps<CR>",    desc = "Keymaps" },
      { "<leader>fc", "<cmd>Telescope git_commits<CR>", desc = "Git commits" },
      { "<leader>fs", "<cmd>Telescope git_status<CR>", desc = "Git status" },
      { "<leader>/",  "<cmd>Telescope current_buffer_fuzzy_find<CR>", desc = "Search in buffer" },
    },
  },
}, {
  install = { colorscheme = { "catppuccin", "habamax" } },
  checker = { enabled = false },
  change_detection = { notify = false },
})
