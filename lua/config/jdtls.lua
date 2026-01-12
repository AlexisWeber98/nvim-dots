local M = {}

function M.get_jdtls_paths()
  local mason_registry = require("mason-registry")
  if not mason_registry then
    vim.notify("mason-registry no está disponible", vim.log.levels.ERROR)
    return { launcher = "", config = "" }
  end

  local jdtls = mason_registry.get_package("jdtls")
  if not jdtls then
    vim.notify("jdtls no está instalado con Mason", vim.log.levels.ERROR)
    return { launcher = "", config = "" }
  end

  local jdtls_path = jdtls:get_install_path()
  local launcher = vim.fn.glob(jdtls_path .. "/plugins/org.eclipse.equinox.launcher_*.jar")
  local config = jdtls_path .. "/config_linux"

  return {
    launcher = launcher,
    config = config,
  }
end

function M.get_lombok_jar()
  -- Buscar Lombok en el repositorio Maven local
  local lombok_base = vim.fn.expand("~/.m2/repository/org/projectlombok/lombok")
  local lombok_versions = vim.fn.glob(lombok_base .. "/*", false, true)
  
  -- Buscar la versión más reciente de Lombok
  local latest_version = nil
  local latest_path = nil
  
  for _, version_dir in ipairs(lombok_versions) do
    local version = vim.fn.fnamemodify(version_dir, ":t")
    local lombok_jar = vim.fn.glob(version_dir .. "/lombok-*.jar", false, true)[1]
    
    -- Evitar sources jar
    if lombok_jar and not lombok_jar:match("-sources%.jar$") and vim.fn.filereadable(lombok_jar) == 1 then
      if not latest_version or version > latest_version then
        latest_version = version
        latest_path = lombok_jar
      end
    end
  end
  
  if latest_path then
    vim.notify("Lombok encontrado: " .. latest_path, vim.log.levels.INFO)
  else
    vim.notify("Lombok no encontrado en ~/.m2", vim.log.levels.WARN)
  end
  
  return latest_path
end

function M.setup_jdtls()
  local project_name = vim.fn.fnamemodify(vim.fn.getcwd(), ":p:h:t")
  local workspace_dir = vim.fn.expand("~") .. "/.local/share/eclipse/" .. project_name
  
  -- Obtener rutas
  local paths = M.get_jdtls_paths()
  local lombok_jar = M.get_lombok_jar()
  
  -- Construir comandos con Lombok si está disponible
  local java_agents = {}
  if lombok_jar then
    table.insert(java_agents, "-javaagent:" .. lombok_jar)
  end
  
  -- Configuración principal
  local config_jdtls = {
    cmd = vim.list_extend({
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
    }, java_agents),
    vim.list_extend({
      "-jar", paths.launcher,
      "-configuration", paths.config,
      "-data", workspace_dir,
    }, {}),
    
    root_dir = require("jdtls.setup").find_root({
      ".git",
      "mvnw",
      "gradlew",
      "pom.xml",
      "build.gradle",
      "build.gradle.kts",
      ".mvn",
    }),
    
    settings = {
      java = {
        eclipse = {
          downloadSources = true,
        },
        maven = {
          downloadSources = true,
        },
        gradle = {
          enabled = true,
          wrapperEnabled = true,
        },
        configuration = {
          updateBuildConfiguration = "interactive",
          runtimes = {
            {
              name = "JavaSE-17",
              path = "/usr/lib/jvm/java-17-openjdk-amd64",
              default = true,
            },
          },
        },
        format = {
          enabled = true,
          settings = {
            url = "https://github.com/google/styleguide/blob/gh-pages/eclipse-java-google-style.xml",
            profile = "GoogleStyle",
          },
        },
        annotationProcessing = {
          enabled = true,
        },
        completion = {
          favoriteStaticMembers = {
            "org.hamcrest.MatcherAssert.assertThat",
            "org.hamcrest.Matchers.*",
            "org.hamcrest.CoreMatchers.*",
            "org.junit.jupiter.api.Assertions.*",
            "java.util.Objects.requireNonNull",
            "java.util.Objects.requireNonNullElse",
            "org.mockito.Mockito.*",
            -- Spring Boot
            "org.springframework.boot.test.context.SpringBootTest",
            "org.springframework.test.context.junit.jupiter.SpringJUnitConfig",
            "org.springframework.beans.factory.annotation.Autowired",
            "org.springframework.web.bind.annotation.*",
            "org.springframework.stereotype.*",
            "org.springframework.data.jpa.repository.*",
            "org.springframework.transaction.annotation.*",
            -- Lombok
            "lombok.AccessLevel",
            "lombok.experimental.Accessors",
            "lombok.experimental.UtilityClass",
          },
          importOrder = {
            "java",
            "javax",
            "org.springframework",
            "org.springframework.boot",
            "lombok",
            "com.cocreadores",
            "com",
            "org",
          },
        },
        implementationsCodeLens = {
          enabled = true,
        },
        referencesCodeLens = {
          enabled = true,
        },
        references = {
          includeDecompiledSources = true,
        },
        projects = {
          referencedLibraries = {
            -- Incluir Lombok explícitamente
            lombok_jar and lombok_jar or nil,
            "**/target/classes",
            "**/build/classes",
          },
        },
        saveActions = {
          organizeImports = true,
        },
      },
    },
    
    extendedClientCapabilities = require("jdtls").extendedClientCapabilities,
    
    init_options = {
      bundles = {},
    },
  }
  
  -- Iniciar JDTLS
  require('jdtls').start_or_attach(config_jdtls)
  
  -- Configurar keymaps específicos
  local function map(mode, lhs, rhs, desc)
    vim.keymap.set(mode, lhs, rhs, { buffer = true, desc = desc })
  end
  
  local jdtls = require("jdtls")
  
  -- Refactoring
  map("n", "<leader>co", jdtls.organize_imports, "Organize Imports")
  map("n", "<leader>cv", jdtls.extract_variable, "Extract Variable")
  map("v", "<leader>cv", [[<ESC><CMD>lua require('jdtls').extract_variable(true)<CR>]], "Extract Variable")
  map("n", "<leader>cc", jdtls.extract_constant, "Extract Constant")
  map("v", "<leader>cc", [[<ESC><CMD>lua require('jdtls').extract_constant(true)<CR>]], "Extract Constant")
  map("v", "<leader>cm", [[<ESC><CMD>lua require('jdtls').extract_method(true)<CR>]], "Extract Method")
  
  -- Testing
  map("n", "<leader>ct", jdtls.test_class, "Test Class")
  map("n", "<leader>tn", jdtls.test_nearest_method, "Test Nearest Method")
  
  -- Spring Boot específico
  map("n", "<leader>cr", function()
    jdtls.update_project_config()
    vim.notify("Proyecto actualizado", vim.log.levels.INFO)
  end, "Update Project Config")
  
  -- Formateo al guardar
  vim.api.nvim_create_autocmd("BufWritePre", {
    pattern = "*.java",
    callback = function()
      vim.lsp.buf.format({ async = false })
    end,
  })
end

return M
