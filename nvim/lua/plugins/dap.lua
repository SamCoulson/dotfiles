-- Debugging via the Debug Adapter Protocol.
-- nvim-dap is the client, debugpy (installed by Mason) is the Python adapter,
-- dap-ui gives the variables / stack / breakpoints / REPL panels and
-- virtual-text shows variable values inline while stepping.
return {
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      "rcarriga/nvim-dap-ui",
      "nvim-neotest/nvim-nio",
      "theHamsta/nvim-dap-virtual-text",
      "mfussenegger/nvim-dap-python",
      "mason-org/mason.nvim",
    },
    keys = {
      { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Toggle breakpoint" },
      {
        "<leader>dB",
        function() require("dap").set_breakpoint(vim.fn.input("Condition: ")) end,
        desc = "Conditional breakpoint",
      },
      {
        "<leader>dL",
        function() require("dap").set_breakpoint(nil, nil, vim.fn.input("Log message: ")) end,
        desc = "Logpoint",
      },
      { "<leader>dc", function() require("dap").continue() end, desc = "Start / continue" },
      { "<leader>dC", function() require("dap").run_to_cursor() end, desc = "Run to cursor" },
      { "<leader>dl", function() require("dap").run_last() end, desc = "Re-run last session" },
      { "<leader>dn", function() require("dap").step_over() end, desc = "Step over (next)" },
      { "<leader>di", function() require("dap").step_into() end, desc = "Step into" },
      { "<leader>do", function() require("dap").step_out() end, desc = "Step out" },
      { "<leader>dt", function() require("dap").terminate() end, desc = "Terminate session" },
      { "<leader>dr", function() require("dap").repl.toggle() end, desc = "Toggle REPL" },
      { "<leader>du", function() require("dapui").toggle() end, desc = "Toggle debug UI" },
      { "<leader>de", function() require("dapui").eval() end, mode = { "n", "v" }, desc = "Evaluate expression" },
    },
    config = function()
      local dap = require("dap")
      local dapui = require("dapui")
      local is_win = vim.fn.has("win32") == 1

      dapui.setup()
      require("nvim-dap-virtual-text").setup({})

      -- Open the UI when a session starts and close it when it ends
      dap.listeners.before.attach.dapui_config = function() dapui.open() end
      dap.listeners.before.launch.dapui_config = function() dapui.open() end
      dap.listeners.before.event_terminated.dapui_config = function() dapui.close() end
      dap.listeners.before.event_exited.dapui_config = function() dapui.close() end

      vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DiagnosticError" })
      vim.fn.sign_define("DapBreakpointCondition", { text = "◆", texthl = "DiagnosticWarn" })
      vim.fn.sign_define("DapLogPoint", { text = "◉", texthl = "DiagnosticInfo" })
      vim.fn.sign_define("DapStopped", { text = "▶", texthl = "DiagnosticOk", linehl = "Visual" })
      vim.fn.sign_define("DapBreakpointRejected", { text = "○", texthl = "DiagnosticHint" })

      -- debugpy is a debug adapter, not an LSP, so mason-lspconfig can't install it
      local registry = require("mason-registry")
      registry.refresh(function()
        local ok, pkg = pcall(registry.get_package, "debugpy")
        if ok and not pkg:is_installed() then
          pkg:install()
        end
      end)

      -- Run the adapter with the python from Mason's debugpy venv. Pointing at the
      -- interpreter (rather than the debugpy-adapter shim) avoids .cmd spawning issues on Windows.
      local debugpy_python = vim.fn.stdpath("data")
        .. "/mason/packages/debugpy/venv/"
        .. (is_win and "Scripts/python.exe" or "bin/python")

      local dap_python = require("dap-python")
      dap_python.setup(debugpy_python)
      dap_python.test_runner = "pytest"
      -- The program being debugged runs with the project's interpreter, not debugpy's
      dap_python.resolve_python = function()
        return require("util.python").python_path()
      end

      -- A cold debugpy start on Windows can exceed nvim-dap's 4s initialize timeout,
      -- which raises a spurious "Debug adapter didn't respond" warning
      local python_adapter = dap.adapters.python
      dap.adapters.python = function(cb, config)
        python_adapter(function(adapter)
          adapter.options = vim.tbl_extend("force", adapter.options or {}, { initialize_timeout_sec = 15 })
          cb(adapter)
        end, config)
      end
      dap.adapters.debugpy = dap.adapters.python

      -- On Windows nvim-dap stops the adapter with TerminateProcess, so every session
      -- ends with a bogus "exited with 1" warning. Drop just that message.
      if is_win then
        local utils = require("dap.utils")
        local notify = utils.notify
        utils.notify = function(msg, level)
          if type(msg) == "string" and msg:match("of adapter `[%w_]+` exited with 1%.") then
            return
          end
          notify(msg, level)
        end
      end
    end,
  },
}
