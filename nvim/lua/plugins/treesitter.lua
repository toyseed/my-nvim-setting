local parsers = {
  "bash",
  "css",
  "dart",
  "diff",
  "dockerfile",
  "embedded_template",
  "html",
  "javascript",
  "jsdoc",
  "json",
  "lua",
  "luadoc",
  "markdown",
  "markdown_inline",
  "pug",
  "python",
  "query",
  "regex",
  "ruby",
  "scss",
  "toml",
  "tsx",
  "typescript",
  "vim",
  "vimdoc",
  "vue",
  "yaml",
}

return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      local ts = require("nvim-treesitter")
      ts.setup({})

      -- Enable Neovim's built-in Treesitter highlighting & indentation per filetype
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("ide_treesitter", { clear = true }),
        callback = function(args)
          local ok = pcall(vim.treesitter.start, args.buf)
          if ok then
            local lang = vim.treesitter.language.get_lang(args.match) or args.match
            local has_indents, query = pcall(vim.treesitter.query.get, lang, "indents")
            if has_indents and query then
              vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
            end
          end
        end,
      })

      -- Expose helper so scripts/sync-tools.sh can install missing parsers deterministically
      _G.ide_treesitter_parsers = parsers

      -- Auto-install missing parsers only in interactive sessions
      if #vim.api.nvim_list_uis() > 0 and vim.fn.executable("tree-sitter") == 1 then
        local installed = {}
        for _, lang in ipairs(ts.get_installed()) do
          installed[lang] = true
        end
        local missing = {}
        for _, lang in ipairs(parsers) do
          if not installed[lang] then
            table.insert(missing, lang)
          end
        end
        if #missing > 0 then
          pcall(ts.install, missing)
        end
      end
    end,
  },

  -- Auto-close & auto-rename HTML/JSX/TSX/ERB tags
  {
    "windwp/nvim-ts-autotag",
    event = { "BufReadPost", "BufNewFile" },
    opts = {},
  },

  -- Pug indentation support (Treesitter has no indents query for pug)
  {
    "digitaltoad/vim-pug",
    ft = "pug",
  },
}
