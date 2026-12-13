# Config Neovim

Structure : `init.lua`, `lua/config/*` (options, keymaps, autocmds, lazy, theme), `lua/plugins/*` (specs lazy.nvim), `ftplugin/java.lua` (jdtls).

Leader = `<Space>`. `<leader>?` / attendre : which-key affiche tout.

- Thème : `<leader>uC` (aperçu live, choix persistant dans `stdpath("data")/theme.txt`).
- Fichiers `<leader><space>`, grep `<leader>/`, explorateur `<leader>e`.
- LSP : `gd gr gI`, `<leader>ca` `<leader>cr` `<leader>cf`.

## Prérequis
- Java : JDK 21+ dans le PATH pour jdtls. Kotlin LS aussi besoin d'un JDK.
- Godot : ouvrir l'éditeur Godot sur le projet (serveur LSP 6005). Éditeur externe Godot :
  Exec Path = chemin de `nvim`, Exec Flags =
  `--server \.\pipe\godot.pipe --remote-send "<C-\><C-N>:n {file}<CR>{line}G{col}|"`
  (nvim lancé dans le dossier du projet, qui contient `project.godot`).
- Compilateur C (gcc) : déjà là, sert aux parsers treesitter.
- `lazygit` optionnel pour `<leader>gg`.
