-- Diff d'images modifiées (git) : avant | après | pixels changés en rouge
-- <leader>gi ou :ImageDiff. Nécessite ImageMagick 7 (`magick`).
local M = {}

local exts = { png = true, jpg = true, jpeg = true, gif = true, bmp = true, webp = true, tif = true, tiff = true, svg = true }

local function sys(cmd)
  return vim.system(cmd):wait()
end

local function must(cmd, ok_codes)
  local r = sys(cmd)
  if not vim.tbl_contains(ok_codes or { 0 }, r.code) then
    error((r.stderr ~= "" and r.stderr) or table.concat(cmd, " "), 0)
  end
  return r.stdout
end

local function notify(msg, level)
  vim.notify(msg, level or vim.log.levels.INFO, { title = "image diff" })
end

function M.root()
  local dir = vim.fn.expand("%:p:h")
  if vim.fn.isdirectory(dir) == 0 then dir = vim.fn.getcwd() end
  local r = sys({ "git", "-C", dir, "rev-parse", "--show-toplevel" })
  return r.code == 0 and vim.trim(r.stdout) or nil
end

-- images modifiées, ajoutées ou supprimées par rapport à HEAD
function M.list(root)
  local out = must({ "git", "-C", root, "status", "--porcelain", "-z", "--untracked-files=all" })
  local parts = vim.split(out, "\0", { trimempty = true })
  local items, i = {}, 1
  while i <= #parts do
    local code, path = parts[i]:sub(1, 2), parts[i]:sub(4)
    local old = path
    if code:find("[RC]") then
      i = i + 1
      old = parts[i]
    end
    if exts[(path:match("%.([^./]+)$") or ""):lower()] then
      local status = (code:find("D") and "supprimée") or ((code == "??" or code:find("A")) and "nouvelle") or "modifiée"
      items[#items + 1] = { path = path, old = old, status = status, text = status .. " " .. path }
    end
    i = i + 1
  end
  return items
end

-- version commitée (--filters : gère Git LFS)
local function committed(root, path, dest)
  local data = must({ "git", "-C", root, "cat-file", "--filters", "HEAD:" .. path })
  local f = assert(io.open(dest, "wb"))
  f:write(data)
  f:close()
end

local function size(file)
  local w, h = must({ "magick", "identify", "-format", "%w %h", file }):match("(%d+) (%d+)")
  return tonumber(w), tonumber(h)
end

-- construit l'image de comparaison, renvoie son chemin et le nombre de pixels changés
function M.build(root, item)
  local tmp = vim.fn.tempname()
  vim.fn.mkdir(tmp, "p")
  local src = tmp .. "/avant." .. item.old:match("([^./]+)$")
  committed(root, item.old, src)

  local before, after = tmp .. "/a.png", tmp .. "/b.png"
  must({ "magick", src .. "[0]", before })
  must({ "magick", root .. "/" .. item.path .. "[0]", after })

  -- même taille de toile pour les deux (dimensions différentes possibles)
  local w1, h1 = size(before)
  local w2, h2 = size(after)
  local canvas = math.max(w1, w2) .. "x" .. math.max(h1, h2)
  for _, f in ipairs({ before, after }) do
    must({ "magick", f, "-background", "none", "-gravity", "northwest", "-extent", canvas, f })
  end

  local diff, out = tmp .. "/diff.png", tmp .. "/comparaison.png"
  local r = sys({ "magick", "compare", "-metric", "AE", "-highlight-color", "red", before, after, diff })
  if r.code > 1 then error(r.stderr, 0) end
  local changed = tonumber((r.stderr or ""):match("^[%d%.e%+]+")) or 0
  must({ "magick", before, after, diff, "-bordercolor", "#808080", "-border", "4", "+append", out })
  return out, changed, { before = { w1, h1 }, after = { w2, h2 } }
end

local function show(file)
  local viewer = require("config.imageview")
  if viewer.enabled then return viewer.show(file) end
  vim.cmd.tabedit(vim.fn.fnameescape(file))
  vim.keymap.set("n", "q", "<cmd>tabclose<cr>", { buffer = true, desc = "Fermer le diff" })
end

function M.open(root, item)
  local ok, err = pcall(function()
    if item.status == "nouvelle" then
      notify("Nouvelle image : rien à comparer")
      return show(root .. "/" .. item.path)
    end
    if item.status == "supprimée" then
      local tmp = vim.fn.tempname() .. "." .. item.old:match("([^./]+)$")
      committed(root, item.old, tmp)
      notify("Image supprimée : voici la version commitée")
      return show(tmp)
    end
    local out, changed, s = M.build(root, item)
    show(out)
    notify(("avant %dx%d | après %dx%d | diff : %d pixels changés  "):format(
      s.before[1], s.before[2], s.after[1], s.after[2], changed))
  end)
  if not ok then notify(tostring(err), vim.log.levels.ERROR) end
end

function M.pick()
  if vim.fn.executable("magick") == 0 then return notify("ImageMagick (magick) introuvable", vim.log.levels.ERROR) end
  local root = M.root()
  if not root then return notify("Pas dans un dépôt git", vim.log.levels.ERROR) end
  local items = M.list(root)
  if #items == 0 then return notify("Aucune image modifiée") end
  Snacks.picker({
    title = "Images modifiées",
    items = items,
    format = "text",
    layout = { preset = "select" },
    confirm = function(picker, item)
      picker:close()
      if item then vim.schedule(function() M.open(root, item) end) end
    end,
  })
end

vim.api.nvim_create_user_command("ImageDiff", M.pick, { desc = "Diff des images modifiées" })

return M
