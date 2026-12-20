local prettier_formatters = {
  prettierd = true,
  prettier = true,
}

local formatters_by_ft = {
  javascript = { "prettierd", "prettier", stop_after_first = true },
  javascriptreact = { "prettierd", "prettier", stop_after_first = true },
  typescript = { "prettierd", "prettier", stop_after_first = true },
  typescriptreact = { "prettierd", "prettier", stop_after_first = true },
  vue = { "prettierd", "prettier", stop_after_first = true },
  css = { "prettierd", "prettier", stop_after_first = true },
  scss = { "prettierd", "prettier", stop_after_first = true },
  html = { "prettierd", "prettier", stop_after_first = true },
  json = { "prettierd", "prettier", stop_after_first = true },
  jsonc = { "prettierd", "prettier", stop_after_first = true },
  yaml = { "prettierd", "prettier", stop_after_first = true },
  markdown = { "prettierd", "prettier", stop_after_first = true },
  python = { "ruff_organize_imports", "ruff_format" },
  ruby = { "rubocop" },
  dart = { "dart_format" },
  lua = { "stylua" },
}

local function uses_prettier(ft)
  local formatters = formatters_by_ft[ft]
  if type(formatters) ~= "table" then
    return false
  end
  for _, formatter in ipairs(formatters) do
    if prettier_formatters[formatter] then
      return true
    end
  end
  return false
end

return {
  -- Auto-formatting on save (toggleable via <leader>uf)
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    keys = {
      {
        "<leader>cf",
        function()
          require("conform").format({ async = true, lsp_format = "fallback" })
        end,
        mode = { "n", "v" },
        desc = "Format buffer / selection",
      },
      {
        "<leader>uf",
        function()
          vim.g.disable_autoformat = not vim.g.disable_autoformat
          local state = vim.g.disable_autoformat and "disabled" or "enabled"
          vim.notify("Format on save " .. state, vim.log.levels.INFO)
        end,
        desc = "Toggle format on save",
      },
    },
    opts = {
      notify_on_error = false,
      format_on_save = function(bufnr)
        if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
          return nil
        end
        if uses_prettier(vim.bo[bufnr].filetype) then
          return nil
        end
        return {
          timeout_ms = 2000,
          lsp_format = "fallback",
        }
      end,
      formatters_by_ft = formatters_by_ft,
    },
  },

  -- Asynchronous linting (supplementing eslint/ruff LSPs)
  {
    "mfussenegger/nvim-lint",
    event = { "BufReadPost", "BufNewFile", "BufWritePost" },
    config = function()
      local lint = require("lint")
      lint.linters_by_ft = {
        ruby = { "rubocop" },
      }

      vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
        group = vim.api.nvim_create_augroup("ide_nvim_lint", { clear = true }),
        callback = function()
          local ft = vim.bo.filetype
          local linters = lint.linters_by_ft[ft]
          if not linters then
            return
          end
          -- Only run linters whose executable is available
          local available = {}
          for _, name in ipairs(linters) do
            local linter = lint.linters[name]
            local cmd = linter and (type(linter.cmd) == "function" and linter.cmd() or linter.cmd) or name
            if vim.fn.executable(cmd) == 1 then
              table.insert(available, name)
            end
          end
          if #available > 0 then
            lint.try_lint(available)
          end
        end,
      })
    end,
  },
}
