local opt = vim.opt

-- UI & Appearance
opt.termguicolors = true
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.signcolumn = "yes"
opt.showmode = false -- Shown by lualine
opt.wrap = false
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.pumheight = 12
opt.laststatus = 3 -- Global statusline
opt.cmdheight = 1
opt.fillchars = { eob = " " }
opt.list = true
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

-- Indentation (default 2 spaces; Python overrides to 4 in autocmds.lua)
opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.softtabstop = 2
opt.smartindent = true
opt.breakindent = true

-- Search
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = true
opt.incsearch = true
opt.inccommand = "split" -- Live preview for :substitute

-- Splits
opt.splitright = true
opt.splitbelow = true

-- Files, Undo & Clipboard
opt.clipboard = "unnamedplus" -- Sync with macOS clipboard
opt.undofile = true
opt.undolevels = 10000
opt.swapfile = false
opt.backup = false
opt.confirm = true -- Prompt to save before closing modified buffers
opt.autoread = true

-- Performance & Timing
opt.updatetime = 200
opt.timeoutlen = 300

-- Completion
opt.completeopt = { "menu", "menuone", "noselect" }

-- Folding (powered by Treesitter / LSP when available, open by default)
opt.foldlevel = 99
opt.foldlevelstart = 99
opt.foldenable = true

-- Mouse support
opt.mouse = "a"

-- Rounded floating windows by default (Neovim 0.11+)
opt.winborder = "rounded"
