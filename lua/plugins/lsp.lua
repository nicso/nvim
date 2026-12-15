return {
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      { "mason-org/mason.nvim", cmd = "Mason", opts = { ui = { border = "rounded" } } },
      "mason-org/mason-lspconfig.nvim",
      "WhoIsSethDaniel/mason-tool-installer.nvim",
      "saghen/blink.cmp",
      "b0o/SchemaStore.nvim",
    },
    config = function()
      -- capacités (completion) pour tous les serveurs
      vim.lsp.config("*", {
        capabilities = require("blink.cmp").get_lsp_capabilities(),
      })

      vim.lsp.config("lua_ls", {
        settings = {
          Lua = {
            workspace = { checkThirdParty = false },
            completion = { callSnippet = "Replace" },
            diagnostics = { globals = { "vim", "Snacks" } },
            hint = { enable = true },
          },
        },
      })

      vim.lsp.config("vtsls", {
        settings = {
          typescript = { inlayHints = { parameterNames = { enabled = "literals" } } },
          vtsls = { autoUseWorkspaceTsdk = true },
        },
      })

      -- schémas JSON/YAML (package.json, tsconfig, workflows GitHub, compose…)
      vim.lsp.config("jsonls", {
        settings = { json = { schemas = require("schemastore").json.schemas(), validate = { enable = true } } },
      })
      vim.lsp.config("yamlls", {
        settings = {
          yaml = {
            schemaStore = { enable = false, url = "" }, -- remplacé par SchemaStore.nvim
            schemas = require("schemastore").yaml.schemas(),
          },
        },
      })

      -- Godot : serveur intégré à l'éditeur Godot (TCP 6005), éditeur ouvert requis
      vim.lsp.enable("gdscript")

      require("mason-lspconfig").setup({
        ensure_installed = {
          "lua_ls", "vtsls", "html", "cssls", "eslint", "tailwindcss", "jsonls",
          "emmet_language_server", "kotlin_language_server", "yamlls",
        },
        -- jdtls est géré par nvim-jdtls (ftplugin/java.lua)
        -- ts_ls/tsc : résidus Mason, on utilise vtsls pour Typescript
        automatic_enable = { exclude = { "jdtls", "ts_ls", "tsc" } }
      })

      require("mason-tool-installer").setup({
        ensure_installed = {
          "stylua", "prettier", "jdtls", "google-java-format", "ktlint", "gdtoolkit",
          "java-debug-adapter", "java-test", "js-debug-adapter",
        },
      })

      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("cfg_lsp_attach", { clear = true }),
        callback = function(ev)
          local function m(keys, fn, desc, mode)
            vim.keymap.set(mode or "n", keys, fn, { buffer = ev.buf, desc = desc })
          end
          m("gd", function() Snacks.picker.lsp_definitions() end, "Définition")
          m("gD", vim.lsp.buf.declaration, "Déclaration")
          m("gr", function() Snacks.picker.lsp_references() end, "Références")
          m("gI", function() Snacks.picker.lsp_implementations() end, "Implémentation")
          m("gy", function() Snacks.picker.lsp_type_definitions() end, "Type")
          m("<leader>ss", function() Snacks.picker.lsp_symbols() end, "Symboles")
          m("<leader>sS", function() Snacks.picker.lsp_workspace_symbols() end, "Symboles workspace")
          m("<leader>ca", vim.lsp.buf.code_action, "Code action", { "n", "x" })
          m("<leader>cr", vim.lsp.buf.rename, "Renommer")
          m("<leader>cd", vim.diagnostic.open_float, "Diagnostic de la ligne")
          m("K", function() vim.lsp.buf.hover() end, "Hover")
          m("<C-g>", vim.lsp.buf.signature_help, "Signature", "i")

          local client = vim.lsp.get_client_by_id(ev.data.client_id)
          if client and client:supports_method("textDocument/inlayHint") then
            m("<leader>uh", function()
              vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = ev.buf }), { bufnr = ev.buf })
            end, "Toggle inlay hints")
          end
        end,
      })
    end,
  },

  -- types et complétion de l'API vim.* pour lua_ls
  {
    "folke/lazydev.nvim",
    ft = "lua",
    opts = {
      library = {
        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
        { path = "snacks.nvim", words = { "Snacks" } },
        { path = "lazy.nvim", words = { "LazyVim", "lazy" } },
      },
    },
  },

  -- Java (jdtls) : démarré depuis ftplugin/java.lua
  { "mfussenegger/nvim-jdtls", lazy = true },
}
