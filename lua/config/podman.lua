-- Sélecteur de containers : <leader>p ouvre la liste, Entrée ouvre un terminal dedans.
-- Moteur : vim.g.container_engine, sinon podman, sinon docker.
local M = {}

local function engine()
  if vim.g.container_engine then return vim.g.container_engine end
  if vim.fn.executable("podman") == 1 then return "podman" end
  if vim.fn.executable("docker") == 1 then return "docker" end
end

-- historique des containers ouverts, le plus récent en premier (persistant)
M.history_file = vim.fn.stdpath("data") .. "/containers_mru.json"

local function read_history()
  local f = io.open(M.history_file, "r")
  if not f then return {} end
  local ok, list = pcall(vim.json.decode, f:read("*a"))
  f:close()
  return (ok and type(list) == "table") and list or {}
end

local function remember(name)
  local list = vim.tbl_filter(function(n) return n ~= name end, read_history())
  table.insert(list, 1, name)
  local f = io.open(M.history_file, "w")
  if f then f:write(vim.json.encode(vim.list_slice(list, 1, 50))); f:close() end
end

-- podman renvoie un tableau JSON (Names = liste), docker un objet JSON par ligne (Names = texte)
function M.parse(out)
  local ok, data = pcall(vim.json.decode, out)
  if not ok or type(data) ~= "table" or not vim.islist(data) then
    data = (ok and type(data) == "table") and { data } or {}
    if not ok then
      for line in vim.gsplit(out, "\n", { trimempty = true }) do
        local lok, obj = pcall(vim.json.decode, line)
        if lok then data[#data + 1] = obj end
      end
    end
  end
  local items = {}
  for _, c in ipairs(data) do
    local name = type(c.Names) == "table" and c.Names[1] or c.Names
    if name then
      local state = tostring(c.State or ""):lower()
      items[#items + 1] = {
        name = name,
        state = state,
        image = c.Image or "",
        text = string.format("%s %s %s", name, state, c.Image or ""),
      }
    end
  end
  -- derniers ouverts d'abord ; jamais ouverts : ceux qui tournent, puis alphabétique
  local rank = {}
  for i, name in ipairs(read_history()) do rank[name] = i end
  table.sort(items, function(a, b)
    local ra, rb = rank[a.name] or math.huge, rank[b.name] or math.huge
    if ra ~= rb then return ra < rb end
    if (a.state == "running") ~= (b.state == "running") then return a.state == "running" end
    return a.name < b.name
  end)
  return items
end

local function err(msg)
  vim.notify(msg, vim.log.levels.ERROR, { title = "containers" })
end

local function open_shell(bin, name)
  remember(name)
  Snacks.terminal({ bin, "exec", "-it", name, "sh", "-c", "command -v bash >/dev/null && exec bash || exec sh" })
end

local function enter(bin, item)
  if item.state == "running" then return open_shell(bin, item.name) end
  vim.notify("Démarrage de " .. item.name .. "…", vim.log.levels.INFO, { title = "containers" })
  vim.system({ bin, "start", item.name }, { text = true }, vim.schedule_wrap(function(r)
    if r.code ~= 0 then return err(r.stderr) end
    open_shell(bin, item.name)
  end))
end

-- Montée de version : rejoue la commande `create` d'origine (gardée par podman) avec un autre tag
function M.split_image(ref)
  local repo, tag = ref:match("^(.*):([^:/]+)$")
  return repo or ref, tag or "latest"
end

-- renvoie les arguments de la nouvelle commande, ou nil si elle ne peut pas être rejouée
function M.recreate_cmd(bin, create_cmd, image, new_image)
  local args, verb, replaced = { bin }, false, false
  for i = 2, #create_cmd do
    local a = create_cmd[i]
    if not verb and (a == "create" or a == "run") then
      verb, a = true, "create"
    elseif verb and not replaced and (a == image or vim.endswith(image, "/" .. a)) then
      replaced, a = true, new_image
    end
    -- options de `run` que `create` refuse (seulement avant l'image)
    if replaced or (a ~= "-d" and a ~= "--detach") then args[#args + 1] = a end
  end
  return (verb and replaced) and args or nil
end

local function run(cmd, on_ok, on_fail)
  vim.system(cmd, { text = true }, vim.schedule_wrap(function(r)
    if r.code == 0 then return on_ok(r.stdout or "") end
    err(table.concat(cmd, " ", 1, math.min(#cmd, 3)) .. "\n" .. (r.stderr or ""))
    if on_fail then on_fail() end
  end))
end

local function info(msg)
  vim.notify(msg, vim.log.levels.INFO, { title = "containers" })
end

local function upgrade(bin, item)
  run({ bin, "inspect", item.name }, function(out)
    local data = vim.json.decode(out)[1]
    local create_cmd = data.Config and data.Config.CreateCommand
    local image = data.ImageName or (data.Config and data.Config.Image)
    if not create_cmd or not image then
      return err("Commande de création inconnue (fonction réservée aux containers créés avec podman)")
    end
    local repo, tag = M.split_image(image)
    vim.ui.input({ prompt = "Nouvelle version de " .. item.name .. " : ", default = tag }, function(new)
      new = new and vim.trim(new)
      if not new or new == "" or new == tag then return end
      local new_image = repo .. ":" .. new
      local args = M.recreate_cmd(bin, create_cmd, image, new_image)
      if not args then return err("Impossible de rejouer : " .. table.concat(create_cmd, " ")) end
      local question = ("Recréer %s : %s -> %s ?\nCe qui n'est pas dans un volume monté sera perdu."):format(item.name, tag, new)
      if vim.fn.confirm(question, "&Oui\n&Non", 2) ~= 1 then return end

      -- ordre sûr : télécharger, mettre l'ancien de côté, créer, puis seulement supprimer
      local old = item.name .. "-old"
      info("Téléchargement de " .. new_image .. "…")
      run({ bin, "pull", new_image }, function()
        local function swap()
          run({ bin, "rename", item.name, old }, function()
            run(args, function()
              run({ bin, "rm", old }, function() info(item.name .. " recréé en " .. new) end)
            end, function()
              run({ bin, "rename", old, item.name }, function() info("Ancien container restauré") end)
            end)
          end)
        end
        if item.state == "running" then run({ bin, "stop", item.name }, swap) else swap() end
      end)
    end)
  end)
end

function M.pick()
  local bin = engine()
  if not bin then return err("Ni podman ni docker dans le PATH") end
  vim.system({ bin, "ps", "-a", "--format", "json" }, { text = true }, vim.schedule_wrap(function(r)
    -- sur Mac, l'erreur la plus courante : `podman machine start` pas lancé
    if r.code ~= 0 then return err(r.stderr) end
    local items = M.parse(r.stdout)
    if #items == 0 then return vim.notify("Aucun container", vim.log.levels.INFO, { title = "containers" }) end
    Snacks.picker({
      title = "Containers (" .. bin .. ")",
      items = items,
      layout = {
        preset = "select",
        layout = { footer = " Entrée : terminal  ·  Ctrl+u : changer de version  ·  Esc Esc : fermer ", footer_pos = "center" },
      },
      format = function(item)
        local running = item.state == "running"
        return {
          { running and "● " or "○ ", running and "DiagnosticOk" or "Comment" },
          { string.format("%-28s ", item.name) },
          { string.format("%-10s ", item.state), "Comment" },
          { item.image, "Comment" },
        }
      end,
      confirm = function(picker, item)
        picker:close()
        if item then vim.schedule(function() enter(bin, item) end) end
      end,
      actions = {
        upgrade = function(picker, item)
          picker:close()
          if item then vim.schedule(function() upgrade(bin, item) end) end
        end,
      },
      win = {
        input = { keys = { ["<C-u>"] = { "upgrade", mode = { "i", "n" } } } },
        list = { keys = { ["<C-u>"] = "upgrade" } },
      },
    })
  end))
end

return M
