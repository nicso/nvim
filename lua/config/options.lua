local o = vim.opt

o.number = true
o.relativenumber = true
o.cursorline = true
o.signcolumn = "yes"
o.termguicolors = true
o.showmode = false
o.scrolloff = 8
o.sidescrolloff = 8
o.wrap = false
o.linebreak = true
o.breakindent = true
o.splitright = true
o.splitbelow = true
o.splitkeep = "screen"
o.laststatus = 3
o.cmdheight = 1
o.pumheight = 12
o.winborder = "rounded"
o.fillchars = {
  eob = " ", fold = " ", foldopen = "v", foldclose = ">",
  -- séparateurs de fenêtres épais
  horiz = "━", horizup = "┻", horizdown = "┳",
  vert = "┃", vertleft = "┫", vertright = "┣", verthoriz = "╋",
}
o.list = true
o.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

-- edition
o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2
o.softtabstop = 2
o.smartindent = true
o.shiftround = true
o.virtualedit = "block"
o.inccommand = "split"
o.clipboard = "unnamedplus"
o.mouse = "a"
o.confirm = true
o.completeopt = { "menu", "menuone", "noselect" }

-- recherche
o.ignorecase = true
o.smartcase = true
o.hlsearch = true
o.grepprg = "rg --vimgrep --smart-case"
o.grepformat = "%f:%l:%c:%m"

-- moins de messages « Press ENTER » et pas d'écran d'intro (le dashboard le remplace)
o.shortmess:append({ W = true, I = true, c = true, C = true })

-- diffs plus lisibles
o.diffopt:append({ "linematch:60", "algorithm:patience" })

-- ce que persistence.nvim sauvegarde
o.sessionoptions = { "buffers", "curdir", "tabpages", "winsize", "help", "globals", "skiprtp", "folds" }

-- fichiers
o.undofile = true
o.undolevels = 10000
o.swapfile = false
o.autowrite = true
o.updatetime = 200
o.timeoutlen = 300

-- folds via treesitter
o.foldmethod = "expr"
o.foldexpr = "v:lua.vim.treesitter.foldexpr()"
o.foldlevel = 99
o.foldlevelstart = 99

-- shell Windows
if vim.fn.has("win32") == 1 then
  o.shell = vim.fn.executable("pwsh") == 1 and "pwsh" or "powershell"
  o.shellcmdflag = "-NoLogo -NoProfile -ExecutionPolicy RemoteSigned -Command"
  o.shellquote = ""
  o.shellxquote = ""
end

vim.diagnostic.config({
  severity_sort = true,
  update_in_insert = false,
  virtual_text = { spacing = 2, prefix = "●" },
  float = { border = "rounded", source = true },
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = " ",
      [vim.diagnostic.severity.WARN] = " ",
      [vim.diagnostic.severity.INFO] = " ",
      [vim.diagnostic.severity.HINT] = "󰌵 ",
    },
  },
})

-- WezTerm : snacks.image n'arrive pas toujours à le détecter (ConPTY), on le lui indique
if vim.env.WEZTERM_PANE and not vim.env.SNACKS_WEZTERM then
  vim.env.SNACKS_WEZTERM = "1"
end
