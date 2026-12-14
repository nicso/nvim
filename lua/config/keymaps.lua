local map = vim.keymap.set

-- fenêtres
-- Ctrl+flèches : changer de fenêtre ; Shift+flèches : redimensionner
map("n", "<C-Left>", "<C-w>h", { desc = "Fenêtre gauche" })
map("n", "<C-Right>", "<C-w>l", { desc = "Fenêtre droite" })
map("n", "<C-Up>", "<C-w>k", { desc = "Fenêtre haut" })
map("n", "<C-Down>", "<C-w>j", { desc = "Fenêtre bas" })
-- même navigation depuis le mode terminal (le shell ne reçoit plus Ctrl+flèches)
for key, dir in pairs({ Left = "h", Right = "l", Up = "k", Down = "j" }) do
  map("t", "<C-" .. key .. ">", "<cmd>wincmd " .. dir .. "<cr>", { desc = "Fenêtre (terminal)" })
end
map("n", "<S-Up>", "<cmd>resize +2<cr>", { desc = "Agrandir en hauteur" })
map("n", "<S-Down>", "<cmd>resize -2<cr>", { desc = "Réduire en hauteur" })
map("n", "<S-Left>", "<cmd>vertical resize -2<cr>", { desc = "Réduire en largeur" })
map("n", "<S-Right>", "<cmd>vertical resize +2<cr>", { desc = "Agrandir en largeur" })

-- lignes
map("n", "<A-j>", "<cmd>m .+1<cr>==", { desc = "Descendre ligne" })
map("n", "<A-k>", "<cmd>m .-2<cr>==", { desc = "Monter ligne" })
map("v", "<A-j>", ":m '>+1<cr>gv=gv", { desc = "Descendre sélection" })
map("v", "<A-k>", ":m '<-2<cr>gv=gv", { desc = "Monter sélection" })
map("v", "<", "<gv")
map("v", ">", ">gv")

-- confort
map({ "n", "i", "v" }, "<C-s>", "<cmd>w<cr><esc>", { desc = "Sauvegarder" })
map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Effacer surbrillance" })
map("n", "n", "nzzzv")
map("n", "N", "Nzzzv")
map("n", "<C-d>", "<C-d>zz")
map("n", "<C-u>", "<C-u>zz")
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true })
map("x", "p", [["_dP]], { desc = "Coller sans écraser le registre" })
map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Quitter mode terminal" })

-- buffers
map("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "Buffer précédent" })
map("n", "<S-l>", "<cmd>bnext<cr>", { desc = "Buffer suivant" })
map("n", "<leader>bd", function()
	Snacks.bufdelete()
end, { desc = "Fermer buffer" })
map("n", "<leader>bo", function()
	Snacks.bufdelete.other()
end, { desc = "Fermer les autres" })
map("n", "<leader>qq", "<cmd>qa<cr>", { desc = "Quitter" })

-- splits
map("n", "<leader>-", "<cmd>split<cr>", { desc = "Split horizontal" })
map("n", "<leader>|", "<cmd>vsplit<cr>", { desc = "Split vertical" })

-- divers
map("n", "<leader>l", "<cmd>Lazy<cr>", { desc = "Lazy" })
map("n", "<leader>cm", "<cmd>Mason<cr>", { desc = "Mason" })
map("n", "<leader>uC", function()
	require("config.theme").pick()
end, { desc = "Choisir le thème" })
map("n", "<leader>uw", "<cmd>set wrap!<cr>", { desc = "Toggle wrap" })
map("n", "<leader>ur", "<cmd>nohlsearch|diffupdate|normal! <C-L><cr>", { desc = "Redessiner" })

-- containers podman/docker
map("n", "<leader>p", function() require("config.podman").pick() end, { desc = "Containers" })

-- diff d images modifiées (<leader>gi, :ImageDiff)
require("config.imageview")
require("config.imagediff")
map("n", "<leader>gi", function() require("config.imagediff").pick() end, { desc = "Diff d image" })
