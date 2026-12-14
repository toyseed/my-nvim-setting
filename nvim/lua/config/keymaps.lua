local map = vim.keymap.set

-- Better up/down movement on wrapped lines
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })

-- Clear search highlights
map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })

-- Save & Quit
map({ "i", "x", "n", "s" }, "<C-s>", "<cmd>w<CR><Esc>", { desc = "Save file" })
map("n", "<leader>w", "<cmd>w<CR>", { desc = "Save file" })
map("n", "<leader>ua", function()
  vim.g.disable_autosave = not vim.g.disable_autosave
  local state = vim.g.disable_autosave and "disabled" or "enabled"
  vim.notify("Auto-save " .. state, vim.log.levels.INFO)
end, { desc = "Toggle auto-save" })
map("n", "<leader>q", "<cmd>q<CR>", { desc = "Quit window" })
map("n", "<leader>Q", "<cmd>qa<CR>", { desc = "Quit all" })

-- Window navigation
map("n", "<C-h>", "<C-w>h", { desc = "Move to left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Move to lower window" })
map("n", "<C-k>", "<C-w>k", { desc = "Move to upper window" })
map("n", "<C-l>", "<C-w>l", { desc = "Move to right window" })

-- Window resizing (include <M-b>/<M-f> fallback for macOS terminals that send ESC+b/f for Option+Left/Right)
map("n", "<M-Up>", "<cmd>resize +2<CR>", { desc = "Increase window height" })
map("n", "<M-Down>", "<cmd>resize -2<CR>", { desc = "Decrease window height" })
map("n", "<M-Left>", "<cmd>vertical resize -2<CR>", { desc = "Decrease window width" })
map("n", "<M-Right>", "<cmd>vertical resize +2<CR>", { desc = "Increase window width" })
map("n", "<M-b>", "<cmd>vertical resize -2<CR>", { desc = "Decrease window width" })
map("n", "<M-f>", "<cmd>vertical resize +2<CR>", { desc = "Increase window width" })

-- Window splits
map("n", "<leader>sv", "<C-w>v", { desc = "Split vertically" })
map("n", "<leader>sh", "<C-w>s", { desc = "Split horizontally" })
map("n", "<leader>se", "<C-w>=", { desc = "Equalize splits" })
map("n", "<leader>sx", "<cmd>close<CR>", { desc = "Close split" })

-- Buffer navigation
map("n", "<S-h>", "<cmd>bprevious<CR>", { desc = "Previous buffer" })
map("n", "<S-l>", "<cmd>bnext<CR>", { desc = "Next buffer" })
map("n", "<leader>bd", function()
  if _G.Snacks then
    _G.Snacks.bufdelete()
  else
    vim.cmd("bdelete")
  end
end, { desc = "Delete buffer" })
map("n", "<leader>bo", function()
  if _G.Snacks then
    _G.Snacks.bufdelete.other()
  end
end, { desc = "Delete other buffers" })

-- Stay in visual mode when indenting
map("v", "<", "<gv", { desc = "Indent left" })
map("v", ">", ">gv", { desc = "Indent right" })

-- Move selected lines up/down
map("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move selection down", silent = true })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move selection up", silent = true })

-- Keep cursor centered when scrolling/searching
map("n", "<C-d>", "<C-d>zz", { desc = "Half page down (centered)" })
map("n", "<C-u>", "<C-u>zz", { desc = "Half page up (centered)" })
map("n", "n", "nzzzv", { desc = "Next search result (centered)" })
map("n", "N", "Nzzzv", { desc = "Previous search result (centered)" })

-- Better paste in visual mode without overwriting yank register
map("x", "<leader>p", [["_dP]], { desc = "Paste without overwriting register" })

-- Diagnostic quick navigation
map("n", "[d", function()
  vim.diagnostic.jump({ count = -1, float = true })
end, { desc = "Previous diagnostic" })
map("n", "]d", function()
  vim.diagnostic.jump({ count = 1, float = true })
end, { desc = "Next diagnostic" })
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Line diagnostics" })

-- Escape from terminal mode easily
map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

-- Lazy plugin manager shortcut
map("n", "<leader>l", "<cmd>Lazy<CR>", { desc = "Open Lazy plugin manager" })

-- Workaround for terminals (e.g. herdr) that send <M-`> instead of ` in English layout
map({ "i", "c" }, "<M-`>", "`", { remap = true, desc = "Insert backtick" })

-- Copy @relative/path:line (or :start-end in visual mode) to clipboard for coding agents
local function copy_agent_ref(is_visual)
  local path = vim.fn.expand("%:.")
  if path == "" then
    vim.notify("No file path for current buffer", vim.log.levels.WARN)
    return
  end

  local ref
  if is_visual then
    local start_line = vim.fn.line("v")
    local end_line = vim.fn.line(".")
    if start_line > end_line then
      start_line, end_line = end_line, start_line
    end
    ref = start_line == end_line and string.format("@%s:%d", path, start_line)
      or string.format("@%s:%d-%d", path, start_line, end_line)
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "n", false)
  else
    ref = string.format("@%s:%d", path, vim.fn.line("."))
  end

  vim.fn.setreg("+", ref)
  vim.fn.setreg('"', ref)
  vim.notify("Copied: " .. ref, vim.log.levels.INFO)
end

map("n", "<leader>ay", function()
  copy_agent_ref(false)
end, { desc = "Copy @file:line for AI agent" })

map("x", "<leader>ay", function()
  copy_agent_ref(true)
end, { desc = "Copy @file:start-end for AI agent" })
