return {
  "neovim/nvim-lspconfig",
  opts = {
    servers = {
      -- JDTLS se configura en plugins/java.lua, NO aquí
      -- jdtls = {},
      ts_ls = { -- TypeScript Language Server
        settings = {
          typescript = {
            preferences = {
              includeCompletionsForModuleExports = true,
              includeCompletionsWithInsertText = true,
            },
            suggest = {
              autoImports = true,
              includeCompletionsForModuleExports = true,
            },
          },
        },
      },
    },
    autoformat = true, -- Habilita el autoformateo al guardar
    -- Auto imports configuration
    auto_imports = {
      enabled = true,
    },
  },
}
