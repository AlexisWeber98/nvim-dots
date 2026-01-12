-- =========================
-- Helpers
-- =========================

local function get_jdtls_paths()
  local mason_registry = require("mason-registry")
  local jdtls = mason_registry.get_package("jdtls"):get_install_path()

  local launcher = vim.fn.glob(jdtls .. "/plugins/org.eclipse.equinox.launcher_*.jar")

  -- DEBUGGING
  vim.notify("🔧 JDTLS path: " .. jdtls, vim.log.levels.INFO)
  vim.notify("🚀 JDTLS launcher: " .. launcher, vim.log.levels.INFO)

  return {
    launcher = launcher,
    config = jdtls .. "/config_linux",
  }
end

local function get_lombok_jar()
  local lombok_base = vim.fn.expand("~/.m2/repository/org/projectlombok/lombok")
  local versions = vim.fn.glob(lombok_base .. "/*", false, true)
  
  -- Buscar específicamente la versión 1.18.38 que está en el POM
  local target_version = "1.18.38"
  local target_path = nil
  
  for _, version_dir in ipairs(versions) do
    local version = vim.fn.fnamemodify(version_dir, ":t")
    if version == target_version then
      local jars = vim.fn.glob(version_dir .. "/lombok-*.jar", false, true)
      
      for _, jar in ipairs(jars) do
        -- Evitar sources.jar, javadoc.jar - SOLO el jar principal
        if not jar:match("-sources%.jar$") and not jar:match("-javadoc%.jar$") and vim.fn.filereadable(jar) == 1 then
          target_path = jar
          break
        end
      end
      break
    end
  end
  
  -- Fallback al más reciente si no encuentra la versión exacta
  if not target_path then
    local latest_version = nil
    local latest_path = nil
    
    for _, version_dir in ipairs(versions) do
      local version = vim.fn.fnamemodify(version_dir, ":t")
      local jars = vim.fn.glob(version_dir .. "/lombok-*.jar", false, true)
      
      for _, jar in ipairs(jars) do
        -- Evitar sources.jar, javadoc.jar - SOLO el jar principal
        if not jar:match("-sources%.jar$") and not jar:match("-javadoc%.jar$") and vim.fn.filereadable(jar) == 1 then
          if not latest_version or version > latest_version then
            latest_version = version
            latest_path = jar
          end
        end
      end
    end
    target_path = latest_path
    target_version = latest_version or "desconocida"
  end
  
       if target_path then
         vim.notify("✅ Lombok " .. target_version .. " cargado: " .. target_path, vim.log.levels.INFO)
         
         -- VERIFICACIÓN CRÍTICA
         if vim.fn.filereadable(target_path) == 1 then
           local size = vim.fn.getfsize(target_path)
           vim.notify("📦 Lombok JAR size: " .. size .. " bytes", vim.log.levels.INFO)
         else
           vim.notify("❌ Lombok JAR no es legible: " .. target_path, vim.log.levels.ERROR)
         end
       else
         vim.notify("❌ Lombok NO encontrado - ejecuta: mvn dependency:resolve", vim.log.levels.ERROR)
       end
  
  return target_path
end

-- =========================
-- Plugin spec
-- =========================

return {
  {
    "mfussenegger/nvim-jdtls",
    ft = { "java" },
    dependencies = {
      "mfussenegger/nvim-dap",
      "mason-org/mason.nvim",
    },

    config = function()
      local jdtls = require("jdtls")

      local home = vim.fn.expand("~")
      local project_name = vim.fn.fnamemodify(vim.fn.getcwd(), ":p:h:t")
      local workspace_dir = home .. "/.local/share/eclipse/" .. project_name

      local paths = get_jdtls_paths()
      local lombok_jar = get_lombok_jar()

      local cmd = {
        "java",
        "-Declipse.application=org.eclipse.jdt.ls.core.id1",
        "-Dosgi.bundles.defaultStartLevel=4",
        "-Declipse.product=org.eclipse.jdt.ls.core.product",
        "-Dlog.protocol=true",
        "-Dlog.level=ALL",
        "-Xmx2g",
        "--add-modules=ALL-SYSTEM",
        "--add-opens",
        "java.base/java.util=ALL-UNNAMED",
        "--add-opens",
        "java.base/java.lang=ALL-UNNAMED",
      }

       -- =========================
       -- Lombok (OBLIGATORIO)
       -- =========================
       if lombok_jar then
         -- javaagent para procesar anotaciones
         table.insert(cmd, "-javaagent:" .. lombok_jar)
         -- Bootclasspath para que sea visible en compilación
         table.insert(cmd, "-Xbootclasspath/a:" .. lombok_jar)
         
         -- DEBUGGING
         vim.notify("🚀 JDTLS iniciando con Lombok: " .. lombok_jar, vim.log.levels.INFO)
       else
         vim.notify("❌ JDTLS iniciando SIN Lombok", vim.log.levels.ERROR)
       end

      vim.list_extend(cmd, {
        "-jar",
        paths.launcher,
        "-configuration",
        paths.config,
        "-data",
        workspace_dir,
      })

      local root_dir = require("jdtls.setup").find_root({
        ".git",
        "mvnw",
        "gradlew",
        "pom.xml",
        "build.gradle",
      })

      local config = {
        cmd = cmd,
        root_dir = root_dir,

         settings = {
           java = {
             -- Configuración básica para Lombok
             project = {
               referencedLibraries = lombok_jar and { lombok_jar } or {},
             },
             annotationProcessing = {
               enabled = true,
             },
           },
         },

         init_options = {
           bundles = {},
         },

         -- CRÍTICO: Deshabilitar on_attach que pueda activar formateo automático
         on_attach = function(client, bufnr)
           -- Deshabilitar document formatting de JDTLS
           client.server_capabilities.documentFormattingProvider = false
           client.server_capabilities.documentRangeFormattingProvider = false
           
           -- Comando para reiniciar JDTLS con nueva configuración
           vim.api.nvim_buf_create_user_command(bufnr, "JdtlsRestart", function()
             vim.cmd("LspRestart jdtls")
             vim.notify("JDTLS reiniciado - reabre el archivo Java", vim.log.levels.INFO)
           end, { desc = "Restart JDTLS with Lombok support" })
         end,
      }


       -- Keymaps
       local function map(mode, lhs, rhs, desc)
         vim.keymap.set(mode, lhs, rhs, { buffer = true, desc = desc })
       end

       -- Autocomando para archivos Java (SIN formateo automático)
       vim.api.nvim_create_autocmd("FileType", {
         pattern = "java",
         callback = function()
           map("n", "<leader>co", jdtls.organize_imports, "Organize Imports (manual)")
           map("n", "<leader>cr", jdtls.update_project_config, "Reload Project")
           map("n", "<leader>cj", "<cmd>JdtlsRestart<CR>", "Restart JDTLS")
         end,
       })

      jdtls.start_or_attach(config)
    end,
  },

  -- =========================
  -- Mason
  -- =========================
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, {
        "jdtls",
        "java-debug-adapter",
        "java-test",
      })
    end,
  },

  -- =========================
  -- Treesitter
  -- =========================
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, { "java" })
    end,
  },
}
