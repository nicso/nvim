# Config Neovim

Neovim >= 0.11 (testée en 0.13). PC Windows et Mac, même branche : `v3-nvim013`.

```
init.lua
lua/config/   options, keymaps, autocmds, lazy, theme, podman, imagediff, imageview
lua/plugins/  ui, editor, coding, lsp, debug, extras, theme   (specs lazy.nvim)
ftplugin/     java.lua (jdtls)
```

Leader = `Espace`. Attendre après une touche : which-key affiche la suite. `<leader>?` : raccourcis du buffer.

## Raccourcis principaux

| Touche | Action |
|---|---|
| `<leader><space>` | fichiers (smart) |
| `<leader>/` | grep dans le projet |
| `<leader>e` | explorateur (`→` ouvre, `i` ou `/` affiche la recherche) |
| `<leader>uC` | choisir le thème (aperçu live, choix gardé) |
| `Ctrl+flèches` | changer de fenêtre (aussi depuis le terminal) |
| `Shift+flèches` | redimensionner la fenêtre |
| `Ctrl+j` | terminal (`2` + `Ctrl+j` : second terminal, `Esc Esc` : mode normal) |
| `<leader>p` | containers podman/docker : `Entrée` terminal, `Ctrl+u` changer de version |
| `<leader>gi` | diff des images modifiées (visionneuse du système) |
| `<leader>gg` / `gd` | lazygit / diffview (`<leader>gq` ferme) |
| `gd` `gr` `gI` | définition, références, implémentation |
| `<leader>ca` `cr` `cf` | action, renommer, formater |
| `<leader>d…` / `<leader>t…` | debug (dap) / tests (neotest) |
| `<leader>qs` | restaurer la session |
| `<leader>sr` | chercher / remplacer dans le projet |
| `s` / `S` | flash : sauter à l'écran / nœud treesitter |
| `an` / `in` (mode visuel) | sélection treesitter : élargir / réduire (natif nvim 0.12+) |
| `<leader>un` | historique des notifications |
| `Ctrl+l` | efface les multi-curseurs (nvim 0.13) |

Copilot (insertion) : `Ctrl+l` accepter, `Ctrl+→` un mot, `Ctrl+↓` une ligne, `Ctrl+j`/`Ctrl+k` variantes, `Ctrl+e` rejeter. Première fois : `:Copilot auth`.

## Prérequis par machine

- **Tous** : `git`, `ripgrep`, `fd`, un compilateur C (parsers treesitter), `node`, une Nerd Font, ImageMagick (`magick`) pour `<leader>gi`.
- **Java / Kotlin** : JDK 21+ dans le PATH, puis `:MasonInstall jdtls`.
- **Mac** : `brew install ripgrep fd imagemagick lazygit`, Xcode command line tools. Désactiver les raccourcis Mission Control sur `Ctrl+flèches` (Réglages Système, Clavier).
- **Podman (Mac)** : `podman machine start` avant `<leader>p`.
- **Godot** : ouvrir l'éditeur sur le projet (LSP sur le port 6005). Éditeur externe : Exec Path = `nvim`, Exec Flags =
  `--server \\.\pipe\godot.pipe --remote-send "<C-\><C-N>:n {file}<CR>{line}G{col}|"` (Windows).
- **Images** : sur Windows, ouvrir une image affiche un panneau `wezterm imgcat` (nvim lancé dans WezTerm). Sur Mac, `snacks.image`.

## Notes

- Windows : ConPTY confond `Ctrl+i` et `Tab`, d'où la navigation sur les flèches plutôt que sur des lettres.
- `Ctrl+Espace` est pris par PowerToys Peek (Windows) et par le changement de clavier (Mac).
- Orthographe : `fr,en` pour markdown et messages de commit (téléchargement du dictionnaire à la première fois).
- `lazy-lock.json` est versionné : `git pull` puis `:Lazy restore` pour retrouver les mêmes versions.
