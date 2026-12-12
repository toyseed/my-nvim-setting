local augroup = function(name)
  return vim.api.nvim_create_augroup("ide_" .. name, { clear = true })
end

-- Highlight text briefly when yanking
vim.api.nvim_create_autocmd("TextYankPost", {
  group = augroup("highlight_yank"),
  callback = function()
    vim.hl.on_yank({ timeout = 150 })
  end,
})

-- Auto-reload files changed outside Neovim
vim.api.nvim_create_autocmd({ "FocusGained", "TermClose", "TermLeave" }, {
  group = augroup("checktime"),
  callback = function()
    if vim.o.buftype ~= "nofile" then
      vim.cmd("checktime")
    end
  end,
})

-- Equalize splits when terminal window is resized
vim.api.nvim_create_autocmd("VimResized", {
  group = augroup("resize_splits"),
  callback = function()
    local current_tab = vim.fn.tabpagenr()
    vim.cmd("tabdo wincmd =")
    vim.cmd("tabnext " .. current_tab)
  end,
})

-- Restore cursor to last known position when reopening a file
vim.api.nvim_create_autocmd("BufReadPost", {
  group = augroup("last_loc"),
  callback = function(event)
    local exclude = { gitcommit = true, gitrebase = true }
    local buf = event.buf
    if exclude[vim.bo[buf].filetype] or vim.b[buf].ide_last_loc then
      return
    end
    vim.b[buf].ide_last_loc = true
    local mark = vim.api.nvim_buf_get_mark(buf, '"')
    local lcount = vim.api.nvim_buf_line_count(buf)
    if mark[1] > 0 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Close utility windows easily with 'q'
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("close_with_q"),
  pattern = {
    "help",
    "lspinfo",
    "man",
    "notify",
    "qf",
    "query",
    "checkhealth",
    "neotest-output",
    "neotest-output-panel",
    "neotest-summary",
    "dap-float",
  },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<CR>", { buffer = event.buf, silent = true, desc = "Close window" })
  end,
})

-- Delete reviewed entries from Quickfix / Location list with 'dd' (normal) or 'd' (visual)
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("qf_delete_item"),
  pattern = "qf",
  callback = function(event)
    local function remove_qf_items(first, last)
      local wininfo = vim.fn.getwininfo(vim.fn.win_getid())[1]
      local is_loclist = wininfo and wininfo.loclist == 1
      local items = is_loclist and vim.fn.getloclist(0) or vim.fn.getqflist()
      if #items == 0 then
        return
      end
      for i = last, first, -1 do
        table.remove(items, i)
      end
      if is_loclist then
        vim.fn.setloclist(0, {}, "r", { items = items })
      else
        vim.fn.setqflist({}, "r", { items = items })
      end
      if #items > 0 then
        local next_line = math.min(first, #items)
        pcall(vim.api.nvim_win_set_cursor, 0, { next_line, 0 })
      end
    end

    vim.keymap.set("n", "dd", function()
      local line = vim.fn.line(".")
      remove_qf_items(line, line)
    end, { buffer = event.buf, silent = true, desc = "Remove item from quickfix list" })

    vim.keymap.set("x", "d", function()
      local start_line = vim.fn.line("v")
      local end_line = vim.fn.line(".")
      if start_line > end_line then
        start_line, end_line = end_line, start_line
      end
      remove_qf_items(start_line, end_line)
      vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "n", false)
    end, { buffer = event.buf, silent = true, desc = "Remove selected items from quickfix list" })
  end,
})

-- Language-specific indentation
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("python_indent"),
  pattern = { "python" },
  callback = function()
    vim.opt_local.shiftwidth = 4
    vim.opt_local.tabstop = 4
    vim.opt_local.softtabstop = 4
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = augroup("wrap_prose"),
  pattern = { "markdown", "text", "gitcommit" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.spell = false
  end,
})

-- Auto-create parent directories on save
vim.api.nvim_create_autocmd("BufWritePre", {
  group = augroup("auto_create_dir"),
  callback = function(event)
    if event.match:match("^%w%w+:[\\/][\\/]") then
      return
    end
    local file = vim.uv.fs_realpath(event.match) or event.match
    vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
  end,
})

-- Auto-save modified buffers on buffer/focus leave or after edits (toggleable via <leader>ua)
local autosave_timer = nil
local autosave_exclude_ft = {
  gitcommit = true,
  gitrebase = true,
  hgcommit = true,
}

local function can_autosave(buf)
  if vim.g.disable_autosave or vim.b[buf].disable_autosave then
    return false
  end
  if not vim.api.nvim_buf_is_valid(buf) then
    return false
  end
  local bo = vim.bo[buf]
  if bo.buftype ~= "" or not bo.modifiable or bo.readonly or not bo.modified then
    return false
  end
  if autosave_exclude_ft[bo.filetype] then
    return false
  end
  return vim.api.nvim_buf_get_name(buf) ~= ""
end

local function save_buf(buf)
  if not can_autosave(buf) then
    return
  end
  vim.api.nvim_buf_call(buf, function()
    vim.cmd("silent! update")
  end)
end

local autosave_group = augroup("auto_save")

vim.api.nvim_create_autocmd({ "BufLeave", "FocusLost" }, {
  group = autosave_group,
  callback = function(event)
    if autosave_timer then
      autosave_timer:stop()
    end
    save_buf(event.buf)
  end,
})

vim.api.nvim_create_autocmd({ "InsertLeave", "TextChanged" }, {
  group = autosave_group,
  callback = function(event)
    local buf = event.buf
    if not can_autosave(buf) then
      return
    end
    if not autosave_timer then
      autosave_timer = vim.uv.new_timer()
    end
    autosave_timer:stop()
    autosave_timer:start(
      1000,
      0,
      vim.schedule_wrap(function()
        save_buf(buf)
      end)
    )
  end,
})

vim.api.nvim_create_autocmd("InsertEnter", {
  group = autosave_group,
  callback = function()
    if autosave_timer then
      autosave_timer:stop()
    end
  end,
})

vim.api.nvim_create_autocmd("VimLeavePre", {
  group = autosave_group,
  callback = function()
    if autosave_timer then
      autosave_timer:stop()
      autosave_timer:close()
      autosave_timer = nil
    end
  end,
})
