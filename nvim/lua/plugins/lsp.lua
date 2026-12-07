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
          map({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, "Code action")
          map("n", "<leader>cr", vim.lsp.buf.rename, "Rename symbol")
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
}
