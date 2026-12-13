return {
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      {
        "rcarriga/nvim-dap-ui",
        dependencies = { "nvim-neotest/nvim-nio" },
        opts = {},
        config = function(_, opts)
          local dap, dapui = require("dap"), require("dapui")
          dapui.setup(opts)
          dap.listeners.after.event_initialized["dapui"] = function() dapui.open({}) end
          dap.listeners.before.event_terminated["dapui"] = function() dapui.close({}) end
          dap.listeners.before.event_exited["dapui"] = function() dapui.close({}) end
        end,
      },
    },
    keys = {
      { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Breakpoint" },
      { "<leader>dB", function() require("dap").set_breakpoint(vim.fn.input("Condition: ")) end, desc = "Breakpoint conditionnel" },
      { "<leader>dc", function() require("dap").continue() end, desc = "Continuer / lancer" },
      { "<leader>di", function() require("dap").step_into() end, desc = "Step into" },
      { "<leader>do", function() require("dap").step_over() end, desc = "Step over" },
      { "<leader>dO", function() require("dap").step_out() end, desc = "Step out" },
      { "<leader>dr", function() require("dap").repl.toggle() end, desc = "REPL" },
      { "<leader>dl", function() require("dap").run_last() end, desc = "Relancer" },
      { "<leader>dt", function() require("dap").terminate() end, desc = "Terminer" },
      { "<leader>du", function() require("dapui").toggle({}) end, desc = "UI debug" },
      { "<leader>de", function() require("dapui").eval() end, desc = "Évaluer", mode = { "n", "v" } },
    },
    config = function()
      local dap = require("dap")

      -- JS/TS (js-debug-adapter via Mason)
      dap.adapters["pwa-node"] = {
        type = "server",
        host = "localhost",
        port = "${port}",
        executable = { command = "js-debug-adapter", args = { "${port}" } },
      }
      for _, lang in ipairs({ "javascript", "typescript", "javascriptreact", "typescriptreact" }) do
        dap.configurations[lang] = {
          { type = "pwa-node", request = "launch", name = "Lancer le fichier", program = "${file}", cwd = "${workspaceFolder}" },
          { type = "pwa-node", request = "attach", name = "Attacher (processus)", processId = require("dap.utils").pick_process, cwd = "${workspaceFolder}" },
        }
      end

      -- Godot (éditeur ouvert, DAP sur 6006)
      dap.adapters.godot = { type = "server", host = "127.0.0.1", port = 6006 }
      dap.configurations.gdscript = {
        { type = "godot", request = "launch", name = "Lancer le projet Godot", project = "${workspaceFolder}" },
      }

      vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DiagnosticError" })
      vim.fn.sign_define("DapStopped", { text = "▶", texthl = "DiagnosticOk", linehl = "Visual" })
    end,
  },

  {
    "nvim-neotest/neotest",
    dependencies = {
      "nvim-neotest/nvim-nio",
      "nvim-lua/plenary.nvim",
      "antoinemadec/FixCursorHold.nvim",
      "nvim-treesitter/nvim-treesitter",
      "rcasia/neotest-java",
      "nvim-neotest/neotest-jest",
      "marilari88/neotest-vitest",
    },
    keys = {
      { "<leader>tt", function() require("neotest").run.run() end, desc = "Test le plus proche" },
      { "<leader>tf", function() require("neotest").run.run(vim.fn.expand("%")) end, desc = "Tests du fichier" },
      { "<leader>ta", function() require("neotest").run.run(vim.uv.cwd()) end, desc = "Tous les tests" },
      { "<leader>tl", function() require("neotest").run.run_last() end, desc = "Relancer" },
      { "<leader>td", function() require("neotest").run.run({ strategy = "dap" }) end, desc = "Debug test" },
      { "<leader>ts", function() require("neotest").summary.toggle() end, desc = "Résumé" },
      { "<leader>to", function() require("neotest").output.open({ enter = true, auto_close = true }) end, desc = "Sortie" },
      { "<leader>tO", function() require("neotest").output_panel.toggle() end, desc = "Panneau de sortie" },
      { "<leader>tS", function() require("neotest").run.stop() end, desc = "Stop" },
    },
    config = function()
      require("neotest").setup({
        adapters = {
          require("neotest-java")({}),
          require("neotest-jest")({ jestCommand = "npx jest" }),
          require("neotest-vitest"),
        },
      })
    end,
  },
}
