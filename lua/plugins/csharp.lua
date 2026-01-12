return {
  -- Configuración de OmniSharp para C#
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        omnisharp = {
          settings = {
            FormattingOptions = {
              -- Habilitar formateo automático
              EnableEditorConfigSupport = true,
              OrganizeImports = true,
            },
            MsBuild = {
              -- Configuración para proyectos .NET
              LoadProjectsOnDemand = false,
            },
            RoslynExtensionsOptions = {
              -- Habilitar analizadores Roslyn
              EnableAnalyzersSupport = true,
              EnableImportCompletion = true,
            },
          },
        },
      },
    },
  },

  -- Configuración del formatter para C#
  {
    "stevearc/conform.nvim",
    optional = true,
    opts = {
      formatters_by_ft = {
        cs = { "csharpier" }, -- Usar CSharpier como formatter principal
      },
      formatters = {
        csharpier = {
          command = "dotnet-csharpier",
          args = { "--write-stdout" },
        },
      },
    },
  },

  -- Agregar CSharpier como mason package
  {
    "mason-org/mason.nvim",
    opts = {
      ensure_installed = {
        "omnisharp", -- LSP para C#
        "csharpier", -- Formatter para C#
      },
    },
  },
}