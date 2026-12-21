return {
  -- IDE Sidebar File Explorer
  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    cmd = "Neotree",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "MunifTanjim/nui.nvim",
      "echasnovski/mini.icons",
    },
    keys = {
      { "<leader>e", "<cmd>Neotree toggle reveal<CR>", desc = "Toggle file explorer" },
      { "<leader>E", "<cmd>Neotree focus<CR>", desc = "Focus file explorer" },
    },
    opts = {
      close_if_last_window = true,
      popup_border_style = "rounded",
      filesystem = {
        bind_to_cwd = true,
        find_by_full_path_words = true,
        follow_current_file = { enabled = true },
        hijack_netrw_behavior = "open_default",
        use_libuv_file_watcher = true,
        filtered_items = {
          visible = false,
          hide_dotfiles = false,
          hide_gitignored = false,
          never_show = { ".git", ".DS_Store" },
        },
      },
      window = {
        width = 34,
        mappings = {
          ["<space>"] = "none",
          ["l"] = "open",
          ["h"] = "close_node",
        },
      },
      event_handlers = {
        {
          event = "neo_tree_buffer_enter",
          handler = function()
            vim.opt_local.number = true
            vim.opt_local.relativenumber = true
          end,
        },
      },
    },
  },

  -- Fuzzy Finder (Files, Grep, Symbols, Buffers)
  {
    "nvim-telescope/telescope.nvim",
    cmd = "Telescope",
    dependencies = {
      "nvim-lua/plenary.nvim",
      {
        "nvim-telescope/telescope-fzf-native.nvim",
        build = "make",
        cond = function()
          return vim.fn.executable("make") == 1
        end,
      },
    },
    keys = {
      { "<leader><space>", "<cmd>Telescope find_files<CR>", desc = "Find files" },
      { "<leader>ff", "<cmd>Telescope find_files<CR>", desc = "Find files" },
      { "<leader>fg", "<cmd>Telescope live_grep<CR>", desc = "Live grep (ripgrep)" },
      { "<leader>fw", "<cmd>Telescope grep_string<CR>", desc = "Grep word under cursor" },
      { "<leader>fb", "<cmd>Telescope buffers<CR>", desc = "Find open buffers" },
      { "<leader>fr", "<cmd>Telescope oldfiles<CR>", desc = "Recent files" },
      { "<leader>fh", "<cmd>Telescope help_tags<CR>", desc = "Search help" },
      { "<leader>fk", "<cmd>Telescope keymaps<CR>", desc = "Search keymaps" },
      { "<leader>fd", "<cmd>Telescope diagnostics<CR>", desc = "Search diagnostics" },
      { "<leader>fs", "<cmd>Telescope lsp_document_symbols<CR>", desc = "Document symbols" },
      { "<leader>fS", "<cmd>Telescope lsp_dynamic_workspace_symbols<CR>", desc = "Workspace symbols" },
      { "<leader>f/", "<cmd>Telescope current_buffer_fuzzy_find<CR>", desc = "Search in current buffer" },
      { "<leader>fq", "<cmd>Telescope quickfix<CR>", desc = "Search quickfix list" },
      { "<leader>gs", "<cmd>Telescope git_status<CR>", desc = "Git changed files (Telescope)" },
    },
    opts = {
      defaults = {
        prompt_prefix = "  ",
        selection_caret = "❯ ",
        dynamic_preview_title = true,
        path_display = { "filename_first" },
        file_ignore_patterns = { "node_modules/", "%.git/", ".venv/", "__pycache__/" },
        layout_config = {
          horizontal = { preview_width = 0.55 },
        },
      },
      pickers = {
        find_files = {
          hidden = true,
        },
      },
    },
    config = function(_, opts)
      local telescope = require("telescope")
      telescope.setup(opts)
      pcall(telescope.load_extension, "fzf")
    end,
  },

  -- Diagnostics, Symbols & Quickfix Panel
  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    opts = {
      modes = {
        symbols = {
          keys = {
            a = {
              action = function(view)
                if view.state.all_symbols then
                  for idx, section in ipairs(view.sections) do
                    section.section.filter = view.state.saved_symbol_filters[idx]
                  end
                  view.state.all_symbols = false
                  view:filter(function()
                    return true
                  end, { id = "all_symbols", del = true })
                else
                  view.state.saved_symbol_filters = {}
                  for idx, section in ipairs(view.sections) do
                    view.state.saved_symbol_filters[idx] = section.section.filter
                    section.section.filter = { ["not"] = { ft = "lua", kind = "Package" } }
                  end
                  view.state.all_symbols = true
                  view:filter(function()
                    return true
                  end, {
                    id = "all_symbols",
                    template = "{hl:Title}Filter:{hl} All symbols (incl. vars/consts)",
                  })
                end
              end,
              desc = "Toggle all symbols (incl. constants & variables)",
            },
          },
        },
      },
    },
    keys = {
      { "<leader>xx", "<cmd>Trouble diagnostics toggle<CR>", desc = "Workspace diagnostics (Trouble)" },
      { "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<CR>", desc = "Buffer diagnostics (Trouble)" },
      { "<leader>cs", "<cmd>Trouble symbols toggle focus=false<CR>", desc = "Symbols outline (Trouble)" },
      { "<leader>cI", "<cmd>Trouble lsp_incoming_calls toggle<CR>", desc = "Incoming calls (Trouble)" },
      { "<leader>cO", "<cmd>Trouble lsp_outgoing_calls toggle<CR>", desc = "Outgoing calls (Trouble)" },
      { "<leader>xq", "<cmd>Trouble qflist toggle<CR>", desc = "Quickfix list (Trouble)" },
    },
  },

  -- Highlight and search TODO / FIXME / NOTE comments
  {
    "folke/todo-comments.nvim",
    event = { "BufReadPost", "BufNewFile" },
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {},
    keys = {
      {
        "]t",
        function()
          require("todo-comments").jump_next()
        end,
        desc = "Next TODO comment",
      },
      {
        "[t",
        function()
          require("todo-comments").jump_prev()
        end,
        desc = "Previous TODO comment",
      },
      { "<leader>xt", "<cmd>Trouble todo toggle<CR>", desc = "TODOs (Trouble)" },
      { "<leader>ft", "<cmd>TodoTelescope<CR>", desc = "Find TODOs" },
    },
  },

  -- Auto-close brackets & quotes
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    opts = {
      check_ts = true,
    },
  },

  -- Surround text objects (gsa / gsd / gsr)
  {
    "echasnovski/mini.surround",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      mappings = {
        add = "gsa",
        delete = "gsd",
        find = "gsf",
        find_left = "gsF",
        highlight = "gsh",
        replace = "gsr",
        update_n_lines = "gsn",
      },
    },
  },

  -- Treesitter-aware comments enhancing Neovim's built-in gc/gcc
  {
    "folke/ts-comments.nvim",
    event = { "BufReadPost", "BufNewFile" },
    opts = {},
  },

  -- Fast label-based navigation (s / S / r / R)
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {},
    keys = {
      {
        "s",
        mode = { "n", "x", "o" },
        function()
          require("flash").jump()
        end,
        desc = "Flash jump",
      },
      {
        "S",
        mode = { "n", "x", "o" },
        function()
          require("flash").treesitter()
        end,
        desc = "Flash Treesitter",
      },
      {
        "r",
        mode = "o",
        function()
          require("flash").remote()
        end,
        desc = "Remote Flash",
      },
      {
        "R",
        mode = { "o", "x" },
        function()
          require("flash").treesitter_search()
        end,
        desc = "Treesitter Search",
      },
      {
        "<C-s>",
        mode = { "c" },
        function()
          require("flash").toggle()
        end,
        desc = "Toggle Flash Search",
      },
    },
  },

  -- Multi-cursor editing (<C-n> to select next occurrence)
  {
    "mg979/vim-visual-multi",
    branch = "master",
    event = "VeryLazy",
  },

  -- Automatically switch input method to English when not in Insert mode
  {
    "keaising/im-select.nvim",
    main = "im_select",
    event = "VeryLazy",
    cond = function()
      return vim.fn.executable("im-select") == 1 or vim.fn.executable("macism") == 1
    end,
    opts = function()
      return {
        default_im_select = "com.apple.keylayout.ABC",
        default_command = vim.fn.executable("im-select") == 1 and "im-select" or "macism",
        set_default_events = { "InsertLeave", "CmdlineLeave" },
        -- Change to { "InsertEnter" } if you want to restore the previous IME when re-entering Insert mode
        set_previous_events = {},
        keep_quiet_on_no_binary = true,
        async_switch_im = true,
      }
    end,
    config = function(_, opts)
      require("im_select").setup(opts)

      local function switch_to_english()
        if #vim.api.nvim_list_uis() == 0 then
          return
        end
        vim.system({ opts.default_command, opts.default_im_select })
      end

      -- Switch to English on startup when not in an input mode
      if not vim.fn.mode():match("^[iRct]") then
        switch_to_english()
      end

      -- Switch to English whenever Neovim regains focus (slight delay avoids macOS focus/IME race)
      vim.api.nvim_create_autocmd("FocusGained", {
        group = vim.api.nvim_create_augroup("ide_im_select_focus", { clear = true }),
        callback = function()
          vim.defer_fn(switch_to_english, 80)
        end,
      })
    end,
  },
}
