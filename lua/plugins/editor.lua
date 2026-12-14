return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "master",
    build = ":TSUpdate",
    event = { "BufReadPost", "BufNewFile" },
    cmd = { "TSUpdate", "TSInstall" },
    main = "nvim-treesitter.configs",
    opts = {
      auto_install = true,
      highlight = { enable = true },
      indent = { enable = true },
      ensure_installed = {
        "lua", "vim", "vimdoc", "query", "regex", "bash", "diff", "markdown", "markdown_inline",
        "html", "css", "scss", "javascript", "typescript", "tsx", "json", "jsonc", "yaml", "toml",
        "java", "kotlin", "xml", "properties", "groovy",
        "gdscript", "godot_resource", "gdshader",
        "gitcommit", "git_config", "gitignore",
      },
      incremental_selection = {
        enable = true,
        keymaps = {
          init_selection = "<C-space>",
          node_incremental = "<C-space>",
          node_decremental = "<bs>",
        },
      },
    },
  },
  {
    "nvim-treesitter/nvim-treesitter-context",
    event = { "BufReadPost", "BufNewFile" },
    opts = { max_lines = 3 },
    keys = { { "<leader>ut", "<cmd>TSContext toggle<cr>", desc = "Toggle context" } },
  },
  {
    "windwp/nvim-ts-autotag",
    event = { "BufReadPost", "BufNewFile" },
    opts = {},
  },

  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {},
    keys = {
      { "s", mode = { "n", "x", "o" }, function() require("flash").jump() end, desc = "Flash" },
      { "S", mode = { "n", "x", "o" }, function() require("flash").treesitter() end, desc = "Flash treesitter" },
      { "r", mode = "o", function() require("flash").remote() end, desc = "Flash distant" },
    },
  },

  {
    "echasnovski/mini.nvim",
    version = false,
    event = "VeryLazy",
    config = function()
      require("mini.ai").setup({ n_lines = 500 })
      require("mini.surround").setup()
      require("mini.pairs").setup()
      -- undo = off : sinon mini remappe u / U / Ctrl+r (Ctrl+r sert à la navigation de fenêtres)
      require("mini.bracketed").setup({ undo = { suffix = "" } })
      require("mini.move").setup()
      require("mini.splitjoin").setup()
    end,
  },

  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      signs = {
        add = { text = "▎" }, change = { text = "▎" }, delete = { text = "" },
        topdelete = { text = "" }, changedelete = { text = "▎" }, untracked = { text = "▎" },
      },
      on_attach = function(buf)
        local gs = require("gitsigns")
        local function m(l, r, d) vim.keymap.set("n", l, r, { buffer = buf, desc = d }) end
        m("]h", function() gs.nav_hunk("next") end, "Hunk suivant")
        m("[h", function() gs.nav_hunk("prev") end, "Hunk précédent")
        m("<leader>ghs", gs.stage_hunk, "Stage hunk")
        m("<leader>ghr", gs.reset_hunk, "Reset hunk")
        m("<leader>ghp", gs.preview_hunk_inline, "Preview hunk")
        m("<leader>ghb", function() gs.blame_line({ full = true }) end, "Blame ligne")
        m("<leader>ghd", gs.diffthis, "Diff")
      end,
    },
  },

  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    opts = {},
    keys = {
      { "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", desc = "Diagnostics" },
      { "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "Diagnostics du buffer" },
      { "<leader>cs", "<cmd>Trouble symbols toggle<cr>", desc = "Symboles" },
      { "<leader>xq", "<cmd>Trouble qflist toggle<cr>", desc = "Quickfix" },
    },
  },

  {
    "folke/todo-comments.nvim",
    event = { "BufReadPost", "BufNewFile" },
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {},
    keys = {
      { "<leader>st", function() Snacks.picker.todo_comments() end, desc = "TODOs" },
      { "]t", function() require("todo-comments").jump_next() end, desc = "TODO suivant" },
      { "[t", function() require("todo-comments").jump_prev() end, desc = "TODO précédent" },
    },
  },

  {
    "stevearc/oil.nvim",
    cmd = "Oil",
    opts = { view_options = { show_hidden = true }, keymaps = { ["q"] = "actions.close" } },
    keys = { { "-", "<cmd>Oil<cr>", desc = "Dossier parent (oil)" } },
  },

  {
    "mbbill/undotree",
    keys = { { "<leader>uU", "<cmd>UndotreeToggle<cr>", desc = "Undotree" } },
  },
}
