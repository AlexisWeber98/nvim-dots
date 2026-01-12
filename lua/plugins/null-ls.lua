return {
  "nvimtools/none-ls.nvim",
  dependencies = { "nvim-lua/plenary.nvim" },
  config = function()
    local null_ls = require("null-ls")
    
    null_ls.setup({
      sources = {
        -- Java NO usa null-ls para evitar conflictos con Lombok
        -- null_ls.builtins.formatting.google_java_format,
      },
    })
  end
}
