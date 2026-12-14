-- Sélecteur de containers : <leader>p ouvre la liste, Entrée ouvre un terminal dedans.
-- Moteur : vim.g.container_engine, sinon podman, sinon docker.
local M = {}

local function engine()
  if vim.g.container_engine then return vim.g.container_engine end
  if vim.fn.executable("podman") == 1 then return "podman" end
  if vim.fn.executable("docker") == 1 then return "docker" end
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
  table.sort(items, function(a, b)
    if (a.state == "running") ~= (b.state == "running") then return a.state == "running" end
    return a.name < b.name
  end)
  return items
end

local function err(msg)
  vim.notify(msg, vim.log.levels.ERROR, { title = "containers" })
end

local function open_shell(bin, name)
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
      layout = { preset = "select" },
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
    })
  end))
end

return M
