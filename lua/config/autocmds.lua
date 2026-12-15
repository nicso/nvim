local au = vim.api.nvim_create_autocmd
local function group(n) return vim.api.nvim_create_augroup("cfg_" .. n, { clear = true }) end

au("TextYankPost", {
  group = group("yank"),
  callback = function() vim.hl.on_yank({ timeout = 150 }) end,
})

au({ "FocusGained", "TermClose", "TermLeave" }, {
  group = group("checktime"),
  callback = function() if vim.o.buftype ~= "nofile" then vim.cmd("checktime") end end,
})

au("VimResized", { group = group("resize"), callback = function() vim.cmd("tabdo wincmd =") end })

au("BufReadPost", {
  group = group("lastpos"),
  callback = function(ev)
    local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(ev.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

au("FileType", {
  group = group("close_q"),
  pattern = { "help", "qf", "man", "checkhealth", "lspinfo", "notify", "startuptime" },
  callback = function(ev)
    vim.bo[ev.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = ev.buf, silent = true })
  end,
})

au("BufWritePre", {
  group = group("mkdir"),
  callback = function(ev)
    if ev.match:match("^%w%w+:[\\/][\\/]") then return end
    vim.fn.mkdir(vim.fn.fnamemodify(vim.uv.fs_realpath(ev.match) or ev.match, ":p:h"), "p")
  end,
})

-- Godot ------------------------------------------------------------
vim.filetype.add({
  extension = {
    gd = "gdscript",
    gdshader = "gdshader",
    gdshaderinc = "gdshader",
    tscn = "godot_resource",
    tres = "godot_resource",
  },
})

au("FileType", {
  group = group("gdscript"),
  pattern = "gdscript",
  callback = function()
    vim.bo.expandtab = false
    vim.bo.tabstop = 4
    vim.bo.shiftwidth = 4
    vim.bo.softtabstop = 4
  end,
})

-- Serveur RPC pour l'éditeur externe de Godot (voir README.md)
au("VimEnter", {
  group = group("godot"),
  callback = function()
    if vim.uv.fs_stat(vim.fn.getcwd() .. "/project.godot") and vim.v.servername == "" then
      local pipe = vim.fn.has("win32") == 1 and [[\\.\pipe\godot.pipe]] or (vim.fn.getcwd() .. "/godothost")
      pcall(vim.fn.serverstart, pipe)
    end
  end,
})

-- Kotlin/Java : indentation 4
au("FileType", {
  group = group("jvm"),
  pattern = { "java", "kotlin" },
  callback = function()
    vim.bo.shiftwidth = 4
    vim.bo.tabstop = 4
    vim.bo.softtabstop = 4
  end,
})

-- Séparateurs de fenêtres bien visibles, quel que soit le thème
au("ColorScheme", {
  group = group("winsep"),
  callback = function()
    local accent = vim.api.nvim_get_hl(0, { name = "Function", link = false }).fg
    vim.api.nvim_set_hl(0, "WinSeparator", { fg = accent, bold = true })
  end,
})

-- pas de continuation automatique des commentaires avec o / O / Entrée (les ftplugin le réactivent)
au("FileType", {
  group = group("formatoptions"),
  callback = function() vim.opt_local.formatoptions:remove({ "c", "r", "o" }) end,
})

-- texte : retour à la ligne et correction orthographique
au("FileType", {
  group = group("text"),
  pattern = { "markdown", "gitcommit", "text" },
  callback = function()
    vim.wo.wrap = true
    vim.wo.spell = true
    vim.bo.spelllang = "fr,en"
  end,
})
