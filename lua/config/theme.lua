-- Sélecteur de thème persistant : <leader>uC
local M = {}
local file = vim.fn.stdpath("data") .. "/theme.txt"
local default = "tokyonight-night"

M.themes = {
  "tokyonight-night", "tokyonight-storm", "tokyonight-moon", "tokyonight-day",
  "catppuccin-mocha", "catppuccin-macchiato", "catppuccin-frappe", "catppuccin-latte",
  "gruvbox",
  "kanagawa-wave", "kanagawa-dragon", "kanagawa-lotus",
  "rose-pine", "rose-pine-moon", "rose-pine-dawn",
  "nightfox", "carbonfox", "duskfox", "nordfox", "terafox", "dayfox",
  "onedark", "everforest", "github_dark_default", "github_light_default",
}

local function read()
  local f = io.open(file, "r")
  if not f then return default end
  local s = f:read("*l")
  f:close()
  return (s and s ~= "") and s or default
end

local function save(name)
  local f = io.open(file, "w")
  if f then f:write(name); f:close() end
end

function M.load()
  if not pcall(vim.cmd.colorscheme, read()) then
    pcall(vim.cmd.colorscheme, default)
  end
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = vim.api.nvim_create_augroup("theme_persist", { clear = true }),
    callback = function() if vim.g.colors_name then save(vim.g.colors_name) end end,
  })
end

function M.pick()
  local original = vim.g.colors_name
  local confirmed = false
  local items = {}
  for _, n in ipairs(M.themes) do items[#items + 1] = { text = n, name = n } end
  Snacks.picker({
    title = "Thème",
    items = items,
    format = "text",
    layout = { preset = "select" },
    on_change = function(_, item)
      if item then pcall(vim.cmd.colorscheme, item.name) end
    end,
    confirm = function(picker, item)
      confirmed = true
      picker:close()
      if item then pcall(vim.cmd.colorscheme, item.name) end
    end,
    on_close = function()
      if not confirmed and original then pcall(vim.cmd.colorscheme, original) end
    end,
  })
end

return M
