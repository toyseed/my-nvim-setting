return {
  -- Lua LSP workspace typing for editing Neovim configs
  {
    "folke/lazydev.nvim",
    ft = "lua",
    opts = {
      library = {
        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
        { path = "snacks.nvim", words = { "Snacks" } },
      },
    },
  },

  -- Mason: portable installer for LSPs, formatters, linters, debuggers
  {
    "mason-org/mason.nvim",
    cmd = "Mason",
    keys = {
      { "<leader>cm", "<cmd>Mason<CR>", desc = "Open Mason tool manager" },
    },
    opts = {
      -- Prefer project/environment binaries (venv, rbenv, mise, nvm) and fall back to Mason
      PATH = "append",
      ui = {
        border = "rounded",
        icons = {
          package_installed = "✓",
          package_pending = "➜",
          package_uninstalled = "✗",
        },
      },
    },
  },

  -- Single source of truth for all Mason packages (LSPs, formatters, linters, debuggers)
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = {
      "mason-org/mason.nvim",
      "mason-org/mason-lspconfig.nvim",
    },
    opts = function()
      return {
        ensure_installed = {
          -- TypeScript / JavaScript / Web / Vue LSPs
          "vtsls",
          "vue_ls",
          "html",
          "cssls",
          "jsonls",
          "tailwindcss",
          "eslint",
          -- Python LSPs
          "basedpyright",
          "ruff",
          -- Ruby LSP
          "ruby_lsp",
          -- Config & Docs LSPs
          "lua_ls",
          "marksman",
          -- Formatters & linters
          "prettierd",
          "prettier",
          "stylua",
          "rubocop",
          -- Debuggers
          "debugpy",
          "js-debug-adapter",
        },
        auto_update = false,
        -- Avoid starting background installs during headless Lazy sync; sync-tools.sh runs MasonToolsInstallSync explicitly
        run_on_start = #vim.api.nvim_list_uis() > 0,
        start_delay = 3000,
        integrations = {
          ["mason-lspconfig"] = true,
          ["mason-nvim-dap"] = false,
        },
      }
    end,
  },

  -- LSP Server configurations + Mason-LSP bridge (Neovim 0.11/0.12 native vim.lsp.config API)
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "mason-org/mason.nvim",
      "mason-org/mason-lspconfig.nvim",
      "saghen/blink.cmp",
    },
    config = function()
      -- Diagnostic presentation
      vim.diagnostic.config({
        severity_sort = true,
        float = { border = "rounded", source = "if_many" },
        underline = { severity = vim.diagnostic.severity.ERROR },
        virtual_text = {
          spacing = 4,
          source = "if_many",
          prefix = "●",
        },
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = " ",
            [vim.diagnostic.severity.WARN] = " ",
            [vim.diagnostic.severity.INFO] = " ",
            [vim.diagnostic.severity.HINT] = "󰌵 ",
          },
        },
      })

      -- Global capabilities shared across all LSP servers
      local capabilities = require("blink.cmp").get_lsp_capabilities()
      vim.lsp.config("*", {
        capabilities = capabilities,
      })

      -- TypeScript / JavaScript / React / Vue (hybrid mode via @vue/typescript-plugin + vue_ls)
      local vue_language_server_path = vim.fn.stdpath("data")
        .. "/mason/packages/vue-language-server/node_modules/@vue/language-server"
      local vtsls_global_plugins = {}
      if vim.uv.fs_stat(vue_language_server_path) then
        table.insert(vtsls_global_plugins, {
          name = "@vue/typescript-plugin",
          location = vue_language_server_path,
          languages = { "vue" },
          configNamespace = "typescript",
          enableForWorkspaceTypeScriptVersions = true,
        })
      end

      vim.lsp.config("vtsls", {
        filetypes = { "typescript", "javascript", "javascriptreact", "typescriptreact", "vue" },
        settings = {
          vtsls = {
            tsserver = {
              globalPlugins = vtsls_global_plugins,
            },
          },
          typescript = {
            inlayHints = {
              parameterNames = { enabled = "literals" },
              parameterTypes = { enabled = true },
              variableTypes = { enabled = false },
              propertyDeclarationTypes = { enabled = true },
              functionLikeReturnTypes = { enabled = true },
            },
          },
          javascript = {
            inlayHints = {
              parameterNames = { enabled = "literals" },
            },
          },
        },
      })

      -- Python: type checking via basedpyright, linting/formatting via ruff
      vim.lsp.config("basedpyright", {
        settings = {
          basedpyright = {
            analysis = {
              typeCheckingMode = "standard",
              autoSearchPaths = true,
              useLibraryCodeForTypes = true,
            },
          },
        },
      })

      vim.lsp.config("ruff", {
        on_attach = function(client)
          -- Let basedpyright handle hover documentation
          client.server_capabilities.hoverProvider = false
        end,
      })

      -- Ruby: ruby_lsp (uses project bundler/PATH first due to Mason PATH='append')
      vim.lsp.config("ruby_lsp", {
        init_options = {
          formatter = "auto",
          linters = { "rubocop" },
        },
      })

      -- Dart: dartls (bundled with Dart SDK, not managed by Mason)
      if vim.fn.executable("dart") == 1 then
        vim.lsp.config("dartls", {
          init_options = {
            closingLabels = true,
            outline = true,
            onlyAnalyzeProjectsWithOpenFiles = true,
            suggestFromUnimportedLibraries = true,
          },
          settings = {
            dart = {
              completeFunctionCalls = true,
              showTodos = true,
              updateImportsOnRename = true,
            },
          },
        })
        vim.lsp.enable("dartls")
      end

      -- Lua
      vim.lsp.config("lua_ls", {
        settings = {
          Lua = {
            completion = { callSnippet = "Replace" },
            diagnostics = { disable = { "missing-fields" } },
          },
        },
      })

      -- Auto-enable installed LSP servers via mason-lspconfig (package installation managed by mason-tool-installer)
      require("mason-lspconfig").setup({
        ensure_installed = {},
        automatic_enable = true,
      })

      -- Buffer-local LSP keymaps attached when any language server starts
      local eslint_fix_group = vim.api.nvim_create_augroup("ide_eslint_fix_on_save", { clear = true })
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("ide_lsp_attach", { clear = true }),
        callback = function(event)
          local map = function(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = event.buf, desc = "LSP: " .. desc })
          end

          map("n", "gd", "<cmd>Telescope lsp_definitions<CR>", "Go to definition")
          map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
          map("n", "gr", "<cmd>Telescope lsp_references<CR>", "Find references")
          map("n", "gI", "<cmd>Telescope lsp_implementations<CR>", "Go to implementation")
          map("n", "gy", "<cmd>Telescope lsp_type_definitions<CR>", "Go to type definition")
          map("n", "K", vim.lsp.buf.hover, "Hover documentation")
          map("n", "gK", vim.lsp.buf.signature_help, "Signature help")
          map({ "n", "x" }, "<leader>ca", function()
            require("tiny-code-action").code_action()
          end, "Code action")
          vim.keymap.set("n", "<leader>cr", function()
            require("inc_rename")
            return ":IncRename " .. vim.fn.expand("<cword>")
          end, { buffer = event.buf, expr = true, desc = "LSP: Rename symbol" })
          map("n", "<leader>cl", "<cmd>checkhealth vim.lsp<CR>", "LSP status / health")

          local client = vim.lsp.get_client_by_id(event.data.client_id)
          if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_inlayHint, event.buf) then
            map("n", "<leader>ci", function()
              vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }), { bufnr = event.buf })
            end, "Toggle inlay hints")
          end

          -- ESLint: auto-fix on save (respects <leader>uf autoformat toggle)
          if client and client.name == "eslint" then
            vim.api.nvim_clear_autocmds({ group = eslint_fix_group, buffer = event.buf })
            vim.api.nvim_create_autocmd("BufWritePre", {
              group = eslint_fix_group,
              buffer = event.buf,
              callback = function()
                if vim.g.disable_autoformat or vim.b[event.buf].disable_autoformat then
                  return
                end
                if vim.fn.exists(":LspEslintFixAll") == 2 then
                  vim.cmd("silent! LspEslintFixAll")
                end
              end,
            })
          end
        end,
      })
    end,
  },

  -- Code actions with live diff preview via Telescope
  {
    "rachartier/tiny-code-action.nvim",
    event = "LspAttach",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-telescope/telescope.nvim",
    },
    opts = {
      backend = "vim",
      picker = "telescope",
    },
  },

  -- Live incremental LSP symbol rename preview
  {
    "smjonas/inc-rename.nvim",
    event = "LspAttach",
    cmd = "IncRename",
    opts = {},
  },

  -- Floating preview windows for LSP definitions, implementations, types & references
  {
    "rmagatti/goto-preview",
    dependencies = {
      "rmagatti/logger.nvim",
    },
    keys = {
      {
        "gpd",
        function()
          require("goto-preview").goto_preview_definition()
        end,
        desc = "Preview definition",
      },
      {
        "gpD",
        function()
          require("goto-preview").goto_preview_declaration()
        end,
        desc = "Preview declaration",
      },
      {
        "gpi",
        function()
          require("goto-preview").goto_preview_implementation()
        end,
        desc = "Preview implementation",
      },
      {
        "gpt",
        function()
          require("goto-preview").goto_preview_type_definition()
        end,
        desc = "Preview type definition",
      },
      {
        "gpr",
        function()
          require("goto-preview").goto_preview_references()
        end,
        desc = "Preview references",
      },
      {
        "gP",
        function()
          require("goto-preview").close_all_win()
        end,
        desc = "Close all preview windows",
      },
    },
    opts = function()
      local preview_wins = {}
      local preview_keys = { "<CR>", "<C-v>", "<C-x>", "q" }

      local function feed_normal(key)
        local termcodes = vim.api.nvim_replace_termcodes(key, true, false, true)
        vim.api.nvim_feedkeys(termcodes, "n", false)
      end

      -- Drop the preview keys once no preview window uses the buffer.
      local function release(buf)
        if not vim.api.nvim_buf_is_valid(buf) or vim.tbl_contains(vim.tbl_values(preview_wins), buf) then
          return
        end
        for _, lhs in ipairs(preview_keys) do
          pcall(vim.keymap.del, "n", lhs, { buffer = buf })
        end
      end

      local function open_from_preview(buf, split_cmd, fallback_key)
        local cur_win = vim.api.nvim_get_current_win()
        if not preview_wins[cur_win] then
          feed_normal(fallback_key)
          return
        end

        local pos = vim.api.nvim_win_get_cursor(cur_win)
        require("goto-preview").close_all_win()

        if split_cmd then
          vim.cmd(split_cmd)
        end
        if vim.api.nvim_buf_is_valid(buf) then
          vim.api.nvim_win_set_buf(0, buf)
          pcall(vim.api.nvim_win_set_cursor, 0, pos)
          vim.cmd("normal! zz")
        end
      end

      return {
        width = 110,
        height = 20,
        default_mappings = false,
        focus_on_open = true,
        dismiss_on_move = false,
        force_close = true,
        stack_floating_preview_windows = true,
        references = {
          provider = "telescope",
        },
        post_open_hook = function(buf, win)
          local previous = preview_wins[win]
          preview_wins[win] = buf
          if previous ~= buf then
            if previous then
              release(previous)
            else
              -- goto-preview's close hook also fires for a live preview when any
              -- other window closes or focus leaves, so watch this window itself.
              vim.api.nvim_create_autocmd("WinClosed", {
                pattern = tostring(win),
                once = true,
                callback = function()
                  local last = preview_wins[win]
                  preview_wins[win] = nil
                  release(last)
                end,
              })
            end
          end

          local map = function(lhs, rhs, desc)
            vim.keymap.set("n", lhs, rhs, { buffer = buf, silent = true, desc = desc })
          end

          map("<CR>", function()
            open_from_preview(buf, nil, "<CR>")
          end, "Preview: Open in current window")
          map("<C-v>", function()
            open_from_preview(buf, "vsplit", "<C-v>")
          end, "Preview: Open in vertical split")
          map("<C-x>", function()
            open_from_preview(buf, "split", "<C-x>")
          end, "Preview: Open in horizontal split")
          map("q", function()
            local cur_win = vim.api.nvim_get_current_win()
            if not preview_wins[cur_win] then
              feed_normal("q")
              return
            end
            vim.api.nvim_win_close(cur_win, true)
          end, "Preview: Close window")
        end,
      }
    end,
  },
}
