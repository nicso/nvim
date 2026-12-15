return {
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    ---@type snacks.Config
    opts = {
      bigfile = { enabled = true },
      quickfile = { enabled = true },
      input = { enabled = true },
      notifier = { enabled = true, timeout = 3000 },
      statuscolumn = { enabled = true },
      words = { enabled = true },
      scope = { enabled = true },
      indent = { enabled = true, animate = { enabled = false } },
      explorer = { enabled = true },
      -- images (protocole kitty) ; sous Windows voir lua/config/imageview.lua
      image = { enabled = vim.fn.has("win32") == 0 },
      picker = {
        enabled = true,
        sources = { files = { hidden = true }, explorer = {
            hidden = true,
            win = { list = { keys = { ["<Right>"] = "confirm" } } },
            -- champ de recherche masqué ; il réapparaît avec i ou /
            layout = { auto_hide = { "input" } },
          },
        },
      },
      dashboard = {
        enabled = true,
        preset = {
          keys = {
            { icon = " ", key = "f", desc = "Fichiers", action = ":lua Snacks.dashboard.pick('files')" },
            { icon = " ", key = "n", desc = "Nouveau", action = ":ene | startinsert" },
            { icon = " ", key = "g", desc = "Grep", action = ":lua Snacks.dashboard.pick('live_grep')" },
            { icon = " ", key = "r", desc = "Récents", action = ":lua Snacks.dashboard.pick('oldfiles')" },
            { icon = " ", key = "c", desc = "Thème", action = ":lua require('config.theme').pick()" },
            { icon = "󰒲 ", key = "l", desc = "Lazy", action = ":Lazy" },
            { icon = " ", key = "q", desc = "Quitter", action = ":qa" },
          },
        },
        sections = {
          { section = "header" },
          { section = "keys", gap = 1, padding = 1 },
          { section = "recent_files", icon = " ", title = "Récents", indent = 2, padding = 1, cwd = true },
          { section = "startup" },
        },
      },
    },
    keys = {
      { "<leader><space>", function() Snacks.picker.smart() end, desc = "Fichiers (smart)" },
      { "<leader>,", function() Snacks.picker.buffers() end, desc = "Buffers" },
      { "<leader>/", function() Snacks.picker.grep() end, desc = "Grep" },
      { "<leader>:", function() Snacks.picker.command_history() end, desc = "Historique commandes" },
      { "<leader>e", function() Snacks.explorer() end, desc = "Explorateur" },
      { "<leader>ff", function() Snacks.picker.files() end, desc = "Fichiers" },
      { "<leader>fg", function() Snacks.picker.git_files() end, desc = "Fichiers git" },
      { "<leader>fr", function() Snacks.picker.recent() end, desc = "Récents" },
      { "<leader>fc", function() Snacks.picker.files({ cwd = vim.fn.stdpath("config") }) end, desc = "Config nvim" },
      { "<leader>sw", function() Snacks.picker.grep_word() end, desc = "Mot sous le curseur", mode = { "n", "x" } },
      { "<leader>sb", function() Snacks.picker.lines() end, desc = "Lignes du buffer" },
      { "<leader>sh", function() Snacks.picker.help() end, desc = "Aide" },
      { "<leader>sk", function() Snacks.picker.keymaps() end, desc = "Raccourcis" },
      { "<leader>sd", function() Snacks.picker.diagnostics() end, desc = "Diagnostics" },
      { "<leader>sR", function() Snacks.picker.resume() end, desc = "Reprendre" },
      { "<leader>su", function() Snacks.picker.undo() end, desc = "Historique undo" },
      { "<leader>gb", function() Snacks.picker.git_branches() end, desc = "Branches" },
      { "<leader>gl", function() Snacks.picker.git_log() end, desc = "Log git" },
      { "<leader>gg", function() Snacks.lazygit() end, desc = "Lazygit" },
      { "<leader>gp", function() Snacks.picker.gh_pr() end, desc = "Pull requests (ouvertes)" },
      { "<leader>gP", function() Snacks.picker.gh_pr({ state = "all" }) end, desc = "Pull requests (toutes)" },
      { "<leader>gI", function() Snacks.picker.gh_issue() end, desc = "Issues GitHub (ouvertes)" },
      { "<leader>go", function() Snacks.gitbrowse() end, desc = "Ouvrir sur GitHub", mode = { "n", "x" } },
      {
        "<leader>gY",
        function() Snacks.gitbrowse({ open = function(url) vim.fn.setreg("+", url) end, notify = false }) end,
        desc = "Copier le lien GitHub",
        mode = { "n", "x" },
      },
      { "<leader>.", function() Snacks.scratch() end, desc = "Bloc-notes (scratch)" },
      { "<leader>fs", function() Snacks.scratch.select() end, desc = "Choisir un scratch" },
      { "<leader>cR", function() Snacks.rename.rename_file() end, desc = "Renommer le fichier (met à jour les imports)" },
      { "<leader>un", function() Snacks.notifier.show_history() end, desc = "Historique notifs" },
      { "<C-j>", function() Snacks.terminal() end, desc = "Terminal", mode = { "n", "t" } },
      { "<leader>tF", function() Snacks.terminal(nil, { win = { style = "float" } }) end, desc = "Terminal flottant" },
      { "]]", function() Snacks.words.jump(vim.v.count1) end, desc = "Référence suivante" },
      { "[[", function() Snacks.words.jump(-vim.v.count1) end, desc = "Référence précédente" },
    },
  },

  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
      options = {
        theme = "auto",
        globalstatus = true,
        component_separators = "",
        section_separators = { left = "", right = "" },
        disabled_filetypes = { statusline = { "snacks_dashboard" } },
      },
      sections = {
        lualine_a = { "mode" },
        lualine_b = { "branch" },
        lualine_c = {
          { "diagnostics" },
          { "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
          { "filename", path = 1, symbols = { modified = " ●", readonly = " " } },
        },
        lualine_x = {
          { "diff" },
          {
            function()
              local names = {}
              for _, c in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do names[#names + 1] = c.name end
              return #names > 0 and (" " .. table.concat(names, ",")) or ""
            end,
          },
        },
        lualine_y = { "progress" },
        lualine_z = { "location" },
      },
    },
  },

  {
    "akinsho/bufferline.nvim",
    event = "VeryLazy",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
      options = {
        diagnostics = "nvim_lsp",
        always_show_bufferline = false,
        close_command = function(n) Snacks.bufdelete(n) end,
        offsets = { { filetype = "snacks_layout_box" } },
      },
    },
    keys = {
      { "<leader>bp", "<cmd>BufferLineTogglePin<cr>", desc = "Épingler" },
      { "[b", "<cmd>BufferLineCyclePrev<cr>", desc = "Buffer précédent" },
      { "]b", "<cmd>BufferLineCycleNext<cr>", desc = "Buffer suivant" },
    },
  },

  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      preset = "helix",
      spec = {
        { "<leader>a", group = "assistant IA" },
        { "<leader>b", group = "buffers" },
        { "<leader>d", group = "debug" },
        { "<leader>n", group = "npm" },
        { "<leader>q", group = "session" },
        { "<leader>t", group = "tests" },
        { "<leader>c", group = "code" },
        { "<leader>f", group = "fichiers" },
        { "<leader>g", group = "git" },
        { "<leader>s", group = "recherche" },
        { "<leader>u", group = "ui" },
        { "<leader>x", group = "diagnostics" },
      },
    },
    keys = {
      { "<leader>?", function() require("which-key").show({ global = false }) end, desc = "Raccourcis du buffer" },
    },
  },

  { "nvim-tree/nvim-web-devicons", lazy = true },
}
