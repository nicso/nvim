-- Windows : ConPTY bloque le protocole image de snacks, on affiche avec `wezterm imgcat`
-- dans un panneau à droite (Entrée le ferme).
local M = {}

M.enabled = vim.fn.has("win32") == 1

function M.show(file)
  if not vim.env.WEZTERM_PANE then
    return vim.notify("Affichage d'image : lancer nvim dans WezTerm", vim.log.levels.WARN)
  end
  local path = vim.fn.fnamemodify(file, ":p")
  vim.system({
    "wezterm", "cli", "split-pane", "--right", "--percent", "50", "--",
    "wezterm", "imgcat", "--hold", "--width", "95%", "--height", "90%", path,
  }, { text = true }, vim.schedule_wrap(function(r)
    if r.code ~= 0 then vim.notify(r.stderr, vim.log.levels.ERROR, { title = "image" }) end
  end))
end

if M.enabled then
  vim.api.nvim_create_autocmd("BufReadCmd", {
    group = vim.api.nvim_create_augroup("cfg_imageview", { clear = true }),
    pattern = { "*.png", "*.jpg", "*.jpeg", "*.gif", "*.bmp", "*.webp", "*.tif", "*.tiff" },
    callback = function(ev)
      vim.api.nvim_buf_set_lines(ev.buf, 0, -1, false, {
        "Image affichée dans le panneau WezTerm à droite (Entrée pour le fermer).",
      })
      vim.bo[ev.buf].buftype = "nofile"
      vim.bo[ev.buf].bufhidden = "wipe"
      vim.bo[ev.buf].modifiable = false
      M.show(ev.match)
    end,
  })
end

return M
