return {
  {
    -- branche `main` : réécriture complète (nvim >= 0.12, tree-sitter-cli >= 0.26.1 hors npm)
    -- pas de chargement paresseux ; coloration/indentation activées par le FileType ci-dessous
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      local ts = require("nvim-treesitter")
      ts.setup({})

      ts.install({
        "lua", "vim", "vimdoc", "query", "regex", "bash", "diff", "markdown", "markdown_inline",
        "html", "css", "scss", "javascript", "typescript", "tsx", "json", "yaml", "toml",
        "java", "kotlin", "xml", "properties", "groovy",
        "gdscript", "godot_resource", "gdshader",
        "gitcommit", "git_config", "gitignore",
      })

      local function start(buf, lang)
        if not vim.api.nvim_buf_is_valid(buf) then return end
        if not pcall(vim.treesitter.start, buf, lang) then return end
        if vim.treesitter.query.get(lang, "indents") then
          vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("cfg_treesitter", { clear = true }),
        callback = function(ev)
          local lang = vim.treesitter.language.get_lang(ev.match) or ev.match
          local ok, loaded = pcall(vim.treesitter.language.add, lang)
          if ok and loaded then
            return start(ev.buf, lang)
          end
          -- parser absent : l'installer (si connu) puis démarrer, remplace auto_install
          if vim.tbl_contains(ts.get_available(), lang) then
            ts.install({ lang }):await(function()
              vim.schedule(function() start(ev.buf, lang) end)
            end)
          end
        end,
      })
    end,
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
      require("mini.bracketed").setup()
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
    init = function()
      vim.api.nvim_create_autocmd("User", {
        pattern = "OilActionsPost",
        callback = function(event)
          local a = event.data.actions[1]
          if a and a.type == "move" then Snacks.rename.on_rename_file(a.src_url, a.dest_url) end
        end,
      })
    end,
    opts = { view_options = { show_hidden = true }, keymaps = { ["q"] = "actions.close" } },
    keys = { { "-", "<cmd>Oil<cr>", desc = "Dossier parent (oil)" } },
  },

  {
    "mbbill/undotree",
    keys = { { "<leader>uU", "<cmd>UndotreeToggle<cr>", desc = "Undotree" } },
  },
}
