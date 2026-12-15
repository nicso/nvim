return {
  -- sessions
  {
    "folke/persistence.nvim",
    event = "BufReadPre",
    opts = {},
    keys = {
      { "<leader>qs", function() require("persistence").load() end, desc = "Restaurer la session" },
      { "<leader>qS", function() require("persistence").select() end, desc = "Choisir une session" },
      { "<leader>ql", function() require("persistence").load({ last = true }) end, desc = "Dernière session" },
      { "<leader>qd", function() require("persistence").stop() end, desc = "Ne pas sauver la session" },
    },
  },

  -- chercher / remplacer projet
  {
    "MagicDuck/grug-far.nvim",
    cmd = "GrugFar",
    opts = { headerMaxWidth = 80 },
    keys = {
      {
        "<leader>sr",
        function() require("grug-far").open({ transient = true }) end,
        mode = { "n", "v" },
        desc = "Chercher / remplacer",
      },
    },
  },

  -- diffs git
  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory" },
    opts = {},
    keys = {
      { "<leader>gd", "<cmd>DiffviewOpen<cr>", desc = "Diffview" },
      { "<leader>gh", "<cmd>DiffviewFileHistory %<cr>", desc = "Historique du fichier" },
      { "<leader>gH", "<cmd>DiffviewFileHistory<cr>", desc = "Historique du projet" },
      { "<leader>gq", "<cmd>DiffviewClose<cr>", desc = "Fermer diffview" },
    },
  },

  -- markdown
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown" },
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
    opts = { code = { sign = false, width = "block", right_pad = 1 }, heading = { sign = false } },
    keys = { { "<leader>um", "<cmd>RenderMarkdown toggle<cr>", desc = "Toggle markdown rendu" } },
  },

  -- commentaires contextuels (tsx/html/…) via commentstring builtin
  { "folke/ts-comments.nvim", event = "VeryLazy", opts = {} },

  -- couleurs (hex, rgb, tailwind)
  {
    "brenoprata10/nvim-highlight-colors",
    event = { "BufReadPost", "BufNewFile" },
    opts = { render = "virtual", virtual_symbol = "■", enable_tailwind = true },
  },

  -- cmdline / messages / popups
  {
    "folke/noice.nvim",
    event = "VeryLazy",
    dependencies = { "MunifTanjim/nui.nvim" },
    opts = {
      lsp = {
        override = {
          ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
          ["vim.lsp.util.stylize_markdown"] = true,
          ["cmp.entry.get_documentation"] = true,
        },
      },
      presets = { bottom_search = true, command_palette = true, long_message_to_split = true, lsp_doc_border = true },
      routes = {
        { filter = { event = "msg_show", kind = "", find = "written" }, opts = { skip = true } },
      },
    },
    keys = {
      { "<leader>snl", function() require("noice").cmd("last") end, desc = "Dernier message" },
      { "<leader>snh", function() require("noice").cmd("history") end, desc = "Historique messages" },
      { "<leader>snd", function() require("noice").cmd("dismiss") end, desc = "Fermer les messages" },
    },
  },

  -- curseur animé
  { "sphamba/smear-cursor.nvim", event = "VeryLazy", opts = {} },

  -- aide :help rendue
  { "OXY2DEV/helpview.nvim", lazy = false, dependencies = { "nvim-treesitter/nvim-treesitter" } },

  -- aide aux motions
  {
    "tris203/precognition.nvim",
    event = "VeryLazy",
    opts = { startVisible = false },
    keys = { { "<leader>up", function() require("precognition").toggle() end, desc = "Toggle precognition" } },
  },

  -- entraînement aux motions vim (:VimBeGood)
  { "ThePrimeagen/vim-be-good", cmd = "VimBeGood" },

  -- puzzles de motions notés au nombre de frappes (:Nvimble ; ex-vimdojo)
  { "navasvarela/nvimble", cmd = { "Nvimble", "VimDojo" }, opts = {} },

  -- détecte l'indentation de chaque fichier (équipes en 2 ou 4 espaces, tabs)
  { "NMAC427/guess-indent.nvim", event = { "BufReadPost", "BufNewFile" }, opts = {} },

  -- Claude Code (et autres CLI d'IA) dans un panneau nvim, avec le contexte du fichier.
  -- Next Edit Suggestions désactivées : copilot.lua s'en charge déjà.
  {
    "folke/sidekick.nvim",
    opts = {
      nes = { enabled = false },
      cli = {
        win = {
          keys = { -- la navigation entre fenêtres reste sur Ctrl+flèches
            nav_left = false, nav_down = false, nav_up = false, nav_right = false,
          },
        },
      },
    },
    keys = {
      { "<leader>ac", function() require("sidekick.cli").toggle({ name = "claude", focus = true }) end, desc = "Claude Code" },
      { "<leader>aa", function() require("sidekick.cli").toggle() end, desc = "Assistant IA (dernier utilisé)" },
      { "<leader>as", function() require("sidekick.cli").select() end, desc = "Choisir l'assistant" },
      { "<leader>ad", function() require("sidekick.cli").close() end, desc = "Détacher la session" },
      { "<leader>at", function() require("sidekick.cli").send({ msg = "{this}" }) end, mode = { "n", "x" }, desc = "Envoyer ceci (position / sélection)" },
      { "<leader>af", function() require("sidekick.cli").send({ msg = "{file}" }) end, desc = "Envoyer le fichier" },
      { "<leader>av", function() require("sidekick.cli").send({ msg = "{selection}" }) end, mode = "x", desc = "Envoyer la sélection" },
      { "<leader>ap", function() require("sidekick.cli").prompt() end, mode = { "n", "x" }, desc = "Prompts prêts à l'emploi" },
    },
  },

  -- versions npm dans package.json
  {
    "vuki656/package-info.nvim",
    dependencies = { "MunifTanjim/nui.nvim" },
    event = "BufRead package.json",
    opts = { hide_up_to_date = true },
    keys = {
      { "<leader>ns", function() require("package-info").show({ force = true }) end, desc = "Versions npm" },
      { "<leader>nu", function() require("package-info").update() end, desc = "Mettre à jour le paquet" },
      { "<leader>ni", function() require("package-info").install() end, desc = "Installer un paquet" },
      { "<leader>nd", function() require("package-info").delete() end, desc = "Supprimer le paquet" },
      { "<leader>nv", function() require("package-info").change_version() end, desc = "Changer de version" },
    },
  },

  -- Copilot (:Copilot auth au premier lancement)
  {
    "zbirenbaum/copilot.lua",
    cmd = "Copilot",
    event = "InsertEnter",
    opts = {
      suggestion = {
        enabled = true,
        auto_trigger = true,
        hide_during_completion = true,
        debounce = 75,
        keymap = {
          accept = "<C-l>",
          accept_word = "<C-Right>",
          accept_line = "<C-Down>",
          next = "<C-j>",
          prev = "<C-k>",
          dismiss = "<C-e>",
        },
      },
      panel = { enabled = false },
      filetypes = { markdown = true, help = false },
    },
    config = function(_, opts)
      require("copilot").setup(opts)
      -- cache le texte fantôme quand le menu blink est ouvert
      local grp = vim.api.nvim_create_augroup("cfg_copilot_blink", { clear = true })
      vim.api.nvim_create_autocmd("User", {
        group = grp,
        pattern = "BlinkCmpMenuOpen",
        callback = function() vim.b.copilot_suggestion_hidden = true end,
      })
      vim.api.nvim_create_autocmd("User", {
        group = grp,
        pattern = "BlinkCmpMenuClose",
        callback = function() vim.b.copilot_suggestion_hidden = false end,
      })
    end,
  },
  { "fang2hou/blink-copilot", lazy = true },
}
