return {
  -- Colorscheme: Catppuccin (auto-syncs with macOS Light/Dark mode; manual toggle via <leader>ub)
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    priority = 1000,
    opts = {
      flavour = "auto",
      background = {
        light = "latte",
        dark = "mocha",
      },
      transparent_background = false,
      term_colors = true,
      integrations = {
        blink_cmp = true,
        dap = true,
        dap_ui = true,
        diffview = true,
        dropbar = {
          enabled = true,
          color_mode = true,
        },
        gitsigns = true,
        mason = true,
        mini = { enabled = true },
        native_lsp = {
          enabled = true,
          underlines = {
            errors = { "undercurl" },
            hints = { "undercurl" },
            warnings = { "undercurl" },
            information = { "undercurl" },
          },
        },
        neotest = true,
        neotree = true,
        render_markdown = true,
        snacks = true,
        telescope = { enabled = true },
        treesitter = true,
        which_key = true,
      },
    },
    keys = {
      {
        "<leader>ub",
        function()
          vim.opt.background = vim.o.background == "light" and "dark" or "light"
          vim.cmd.colorscheme("catppuccin")
          local label = vim.o.background == "light" and "Catppuccin Latte (light)" or "Catppuccin Mocha (dark)"
          vim.notify("Theme: " .. label, vim.log.levels.INFO)
        end,
        desc = "Toggle light/dark theme",
      },
    },
    config = function(_, opts)
      local function parse_macos_bg(res)
        if res and res.code == 0 and res.stdout and res.stdout:match("Dark") then
          return "dark"
        end
        return "light"
      end

      local function detect_host_bg_sync()
        if vim.fn.has("mac") == 1 then
          local ok, res = pcall(function()
            return vim.system({ "defaults", "read", "-g", "AppleInterfaceStyle" }, { text = true }):wait()
          end)
          if ok then
            return parse_macos_bg(res)
          end
        end
        return vim.o.background == "light" and "light" or "dark"
      end

      local last_system_bg = detect_host_bg_sync()
      vim.opt.background = last_system_bg
      require("catppuccin").setup(opts)
      vim.cmd.colorscheme("catppuccin")

      -- Live-sync with macOS Light/Dark appearance changes in interactive sessions
      if vim.fn.has("mac") == 1 and #vim.api.nvim_list_uis() > 0 then
        local function sync_host_theme()
          vim.system({ "defaults", "read", "-g", "AppleInterfaceStyle" }, { text = true }, function(res)
            local detected = parse_macos_bg(res)
            if detected == last_system_bg then
              return
            end
            last_system_bg = detected
            vim.schedule(function()
              if vim.o.background ~= detected then
                vim.opt.background = detected
                vim.cmd.colorscheme("catppuccin")
              end
            end)
          end)
        end

        vim.api.nvim_create_autocmd("FocusGained", {
          group = vim.api.nvim_create_augroup("ide_macos_appearance", { clear = true }),
          callback = sync_host_theme,
        })

        local timer = vim.uv.new_timer()
        if timer then
          timer:start(2000, 2000, vim.schedule_wrap(sync_host_theme))
          vim.api.nvim_create_autocmd("VimLeavePre", {
            group = vim.api.nvim_create_augroup("ide_macos_appearance_cleanup", { clear = true }),
            callback = function()
              timer:stop()
              timer:close()
            end,
          })
        end
      end
    end,
  },

  -- Lightweight icon provider (mocks nvim-web-devicons for all plugins)
  {
    "echasnovski/mini.icons",
    lazy = true,
    opts = {},
    init = function()
      package.preload["nvim-web-devicons"] = function()
        require("mini.icons").mock_nvim_web_devicons()
        return package.loaded["nvim-web-devicons"]
      end
    end,
  },

  -- Snacks.nvim: dashboard, notifications, indent guides, terminal, lazygit, bufdelete
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    opts = {
      bigfile = { enabled = true },
      bufdelete = { enabled = true },
      dashboard = {
        enabled = true,
        preset = {
          header = [[
 ███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗    ██╗██████╗ ███████╗
 ████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║    ██║██╔══██╗██╔════╝
 ██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║    ██║██║  ██║█████╗  
 ██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║    ██║██║  ██║██╔══╝  
 ██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║    ██║██████╔╝███████╗
 ╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝    ╚═╝╚═════╝ ╚══════╝]],
          keys = {
            { icon = " ", key = "f", desc = "Find File", action = ":Telescope find_files" },
            { icon = " ", key = "n", desc = "New File", action = ":ene | startinsert" },
            { icon = " ", key = "g", desc = "Find Text", action = ":Telescope live_grep" },
            { icon = " ", key = "r", desc = "Recent Files", action = ":Telescope oldfiles" },
            { icon = "󰒲 ", key = "l", desc = "Lazy Plugins", action = ":Lazy" },
            { icon = "󰏖 ", key = "m", desc = "Mason Tools", action = ":Mason" },
            { icon = " ", key = "q", desc = "Quit", action = ":qa" },
          },
        },
        sections = {
          { section = "header" },
          { section = "keys", gap = 1, padding = 1 },
          { icon = " ", title = "Recent Files", section = "recent_files", indent = 2, padding = 1 },
          { section = "startup" },
        },
      },
      indent = { enabled = true },
      input = { enabled = true },
      lazygit = { enabled = true },
      notifier = { enabled = true, timeout = 3000 },
      quickfile = { enabled = true },
      statuscolumn = { enabled = true },
      terminal = { enabled = true },
      words = { enabled = true },
      zen = { enabled = true },
    },
    keys = {
      {
        "<C-/>",
        function()
          Snacks.terminal()
        end,
        desc = "Toggle terminal",
        mode = { "n", "t" },
      },
      {
        "<leader>un",
        function()
          Snacks.notifier.show_history()
        end,
        desc = "Notification history",
      },
      {
        "<leader>uN",
        function()
          Snacks.notifier.hide()
        end,
        desc = "Dismiss notifications",
      },
      {
        "]]",
        function()
          Snacks.words.jump(vim.v.count1)
        end,
        desc = "Next LSP reference",
      },
      {
        "[[",
        function()
          Snacks.words.jump(-vim.v.count1)
        end,
        desc = "Previous LSP reference",
      },
      {
        "<leader>sz",
        function()
          Snacks.zen.zoom()
        end,
        desc = "Toggle split zoom (maximize/restore)",
      },
    },
  },

  -- Statusline
  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    dependencies = { "echasnovski/mini.icons" },
    opts = function()
      local function lsp_clients()
        local clients = vim.lsp.get_clients({ bufnr = 0 })
        if #clients == 0 then
          return ""
        end
        local names = {}
        for _, client in ipairs(clients) do
          table.insert(names, client.name)
        end
        return " " .. table.concat(names, ", ")
      end

      return {
        options = {
          theme = "catppuccin-nvim",
          globalstatus = true,
          component_separators = { left = "│", right = "│" },
          section_separators = { left = "", right = "" },
          disabled_filetypes = { statusline = { "snacks_dashboard" } },
        },
        sections = {
          lualine_a = { "mode" },
          lualine_b = { "branch", "diff", "diagnostics" },
          lualine_c = { { "filename", path = 1 } },
          lualine_x = { lsp_clients, "encoding", "filetype" },
          lualine_y = { "progress" },
          lualine_z = { "location" },
        },
      }
    end,
  },

  -- IDE-style buffer tabs
  {
    "akinsho/bufferline.nvim",
    version = "*",
    event = "VeryLazy",
    dependencies = { "echasnovski/mini.icons" },
    keys = {
      { "<leader>bp", "<cmd>BufferLineTogglePin<CR>", desc = "Pin/unpin buffer" },
      { "<leader>bP", "<cmd>BufferLineGroupClose ungrouped<CR>", desc = "Close unpinned buffers" },
      { "<leader>bl", "<cmd>BufferLineCloseRight<CR>", desc = "Close buffers to the right" },
      { "<leader>bh", "<cmd>BufferLineCloseLeft<CR>", desc = "Close buffers to the left" },
    },
    opts = {
      options = {
        diagnostics = "nvim_lsp",
        always_show_bufferline = false,
        offsets = {
          {
            filetype = "neo-tree",
            text = "Explorer",
            highlight = "Directory",
            text_align = "left",
            separator = true,
          },
        },
      },
    },
  },

  -- IDE-style winbar breadcrumbs (file path + LSP/Treesitter symbol hierarchy)
  {
    "Bekaboo/dropbar.nvim",
    event = { "BufReadPost", "BufNewFile" },
    opts = {},
    keys = {
      {
        "<leader>;",
        function()
          require("dropbar.api").pick()
        end,
        desc = "Pick symbols in winbar (breadcrumbs)",
      },
      {
        "[;",
        function()
          require("dropbar.api").goto_context_start()
        end,
        desc = "Go to start of current context",
      },
      {
        "];",
        function()
          require("dropbar.api").select_next_context()
        end,
        desc = "Select next context",
      },
    },
  },

  -- Keymap discovery popup
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      preset = "modern",
      spec = {
        { "<leader>a", group = "AI / Agent" },
        { "<leader>b", group = "Buffer" },
        { "<leader>c", group = "Code / LSP" },
        { "<leader>d", group = "Debug (DAP)" },
        { "<leader>f", group = "Find / Search" },
        { "<leader>g", group = "Git" },
        { "<leader>gh", group = "Git Hunks" },
        { "<leader>i", group = "InstantMate" },
        { "<leader>s", group = "Splits" },
        { "<leader>t", group = "Test (Neotest)" },
        { "<leader>u", group = "UI / Toggle" },
        { "<leader>x", group = "Diagnostics / Trouble" },
        { "gp", group = "Goto Preview" },
      },
    },
  },

  -- Smooth cursor smear animation for better jump visibility
  {
    "sphamba/smear-cursor.nvim",
    event = "VeryLazy",
    opts = {
      -- Avoid frozen smear trails during cmdline live previews (e.g. :IncRename / :%s)
      smear_to_cmd = false,
    },
    config = function(_, opts)
      require("smear_cursor").setup(opts)
      vim.api.nvim_create_autocmd("CmdlineEnter", {
        group = vim.api.nvim_create_augroup("ide_smear_cursor_cmdline", { clear = true }),
        callback = function()
          local ok, animation = pcall(require, "smear_cursor.animation")
          if ok and animation.target_position then
            animation.jump(animation.target_position[1], animation.target_position[2])
          end
        end,
      })
    end,
  },
}
