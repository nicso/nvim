-- Nécessite un JDK 21+ dans le PATH (ou JAVA_HOME)
local ok, jdtls = pcall(require, "jdtls")
if not ok then return end

local mason = vim.fn.stdpath("data") .. "/mason"
local pkg = mason .. "/packages/jdtls"
local launcher = vim.fn.glob(pkg .. "/plugins/org.eclipse.equinox.launcher_*.jar")
if launcher == "" then
  vim.notify("jdtls pas encore installé (:Mason)", vim.log.levels.WARN)
  return
end
if vim.fn.executable("java") == 0 then
  vim.notify("java introuvable dans le PATH (JDK 21+ requis)", vim.log.levels.ERROR)
  return
end

local sys = vim.fn.has("win32") == 1 and "config_win" or (vim.fn.has("mac") == 1 and "config_mac" or "config_linux")
local root = vim.fs.root(0, { ".git", "mvnw", "gradlew", "pom.xml", "build.gradle", "build.gradle.kts", "settings.gradle" })
  or vim.fn.getcwd()
local workspace = vim.fn.stdpath("cache") .. "/jdtls/" .. vim.fn.fnamemodify(root, ":p:h:t")

-- bundles debug/test (si installés)
local bundles = {}
local dbg = vim.fn.glob(mason .. "/packages/java-debug-adapter/extension/server/com.microsoft.java.debug.plugin-*.jar")
if dbg ~= "" then table.insert(bundles, dbg) end
vim.list_extend(bundles, vim.split(vim.fn.glob(mason .. "/packages/java-test/extension/server/*.jar"), "\n", { trimempty = true }))

jdtls.start_or_attach({
  cmd = {
    "java",
    "-Declipse.application=org.eclipse.jdt.ls.core.id1",
    "-Dosgi.bundles.defaultStartLevel=4",
    "-Declipse.product=org.eclipse.jdt.ls.core.product",
    "-Dlog.level=ALL",
    "-Xmx1g",
    "--add-modules=ALL-SYSTEM",
    "--add-opens", "java.base/java.util=ALL-UNNAMED",
    "--add-opens", "java.base/java.lang=ALL-UNNAMED",
    "-jar", launcher,
    "-configuration", pkg .. "/" .. sys,
    "-data", workspace,
  },
  root_dir = root,
  capabilities = require("blink.cmp").get_lsp_capabilities(),
  init_options = { bundles = bundles },
  settings = { java = { signatureHelp = { enabled = true }, contentProvider = { preferred = "fernflower" } } },
})

jdtls.setup_dap({ hotcodereplace = "auto" })
pcall(function() require("jdtls.dap").setup_dap_main_class_configs() end)

local function m(k, fn, d) vim.keymap.set("n", k, fn, { buffer = 0, desc = d }) end
m("<leader>jo", jdtls.organize_imports, "Organiser imports")
m("<leader>jv", jdtls.extract_variable, "Extraire variable")
m("<leader>jc", jdtls.extract_constant, "Extraire constante")
