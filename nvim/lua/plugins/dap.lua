return {
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      {
        "rcarriga/nvim-dap-ui",
        dependencies = { "nvim-neotest/nvim-nio" },
        opts = {},
      },
      {
        "theHamsta/nvim-dap-virtual-text",
        opts = {},
      },
      {
        "jay-babu/mason-nvim-dap.nvim",
        dependencies = { "mason-org/mason.nvim" },
        opts = {
          -- Packages installed centrally via mason-tool-installer to prevent race conditions
          automatic_installation = false,
          ensure_installed = {},
          handlers = {},
        },
      },
      "mfussenegger/nvim-dap-python",
      "suketa/nvim-dap-ruby",
    },
    keys = {
      { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Toggle breakpoint" },
      {
        "<leader>dB",
        function()
          require("dap").set_breakpoint(vim.fn.input("Breakpoint condition: "))
        end,
        desc = "Conditional breakpoint",
      },
      { "<leader>dc", function() require("dap").continue() end, desc = "Start / Continue debugging" },
      { "<leader>di", function() require("dap").step_into() end, desc = "Step into" },
      { "<leader>do", function() require("dap").step_over() end, desc = "Step over" },
      { "<leader>dO", function() require("dap").step_out() end, desc = "Step out" },
      { "<leader>dr", function() require("dap").repl.toggle() end, desc = "Toggle debug REPL" },
      { "<leader>dl", function() require("dap").run_last() end, desc = "Run last debug session" },
      { "<leader>dt", function() require("dap").terminate() end, desc = "Terminate debug session" },
      { "<leader>du", function() require("dapui").toggle() end, desc = "Toggle Debug UI" },
      { "<leader>de", function() require("dapui").eval() end, mode = { "n", "v" }, desc = "Evaluate expression" },
      -- Classic IDE function keys
      { "<F5>", function() require("dap").continue() end, desc = "Debug: Start / Continue" },
      { "<F10>", function() require("dap").step_over() end, desc = "Debug: Step Over" },
      { "<F11>", function() require("dap").step_into() end, desc = "Debug: Step Into" },
      { "<F12>", function() require("dap").step_out() end, desc = "Debug: Step Out" },
    },
    config = function()
      local dap = require("dap")
      local dapui = require("dapui")

      -- Breakpoint icons
      vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DiagnosticError" })
      vim.fn.sign_define("DapBreakpointCondition", { text = "◆", texthl = "DiagnosticWarn" })
      vim.fn.sign_define("DapStopped", { text = "▶", texthl = "DiagnosticInfo", linehl = "Visual" })

      -- Auto open/close DAP UI
      dap.listeners.after.event_initialized["dapui_config"] = function()
        dapui.open()
      end
      dap.listeners.before.event_terminated["dapui_config"] = function()
        dapui.close()
      end
      dap.listeners.before.event_exited["dapui_config"] = function()
        dapui.close()
      end

      -- Python (debugpy via Mason venv, fallback to system python3)
      local debugpy_python = vim.fn.stdpath("data") .. "/mason/packages/debugpy/venv/bin/python"
      if vim.fn.executable(debugpy_python) ~= 1 then
        debugpy_python = "python3"
      end
      require("dap-python").setup(debugpy_python)

      -- Ruby (rdbg)
      require("dap-ruby").setup()

      -- Dart (built-in SDK debug adapter)
      if vim.fn.executable("dart") == 1 then
        dap.adapters.dart = {
          type = "executable",
          command = "dart",
          args = { "debug_adapter" },
        }
        dap.configurations.dart = {
          {
            type = "dart",
            request = "launch",
            name = "Launch current file (Dart)",
            program = "${file}",
            cwd = "${workspaceFolder}",
          },
          {
            type = "dart",
            request = "launch",
            name = "Launch bin/main.dart (Dart)",
            program = "${workspaceFolder}/bin/main.dart",
            cwd = "${workspaceFolder}",
          },
        }
      end

      -- TypeScript / JavaScript (js-debug-adapter via Mason)
      local js_debug_path = vim.fn.stdpath("data")
        .. "/mason/packages/js-debug-adapter/js-debug/src/dapDebugServer.js"
      if vim.uv.fs_stat(js_debug_path) then
        dap.adapters["pwa-node"] = {
          type = "server",
          host = "localhost",
          port = "${port}",
          executable = {
            command = "node",
            args = { js_debug_path, "${port}" },
          },
        }
      end

      for _, lang in ipairs({ "typescript", "javascript", "typescriptreact", "javascriptreact" }) do
        dap.configurations[lang] = {
          {
            type = "pwa-node",
            request = "launch",
            name = "Launch current file (Node)",
            program = "${file}",
            cwd = "${workspaceFolder}",
          },
          {
            type = "pwa-node",
            request = "attach",
            name = "Attach to Node process",
            processId = require("dap.utils").pick_process,
            cwd = "${workspaceFolder}",
          },
        }
      end
    end,
  },
}
