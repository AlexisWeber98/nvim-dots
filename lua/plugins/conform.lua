return {
  "stevearc/conform.nvim",
  opts = {
    formatters_by_ft = {
      -- Java NO usa conform para evitar problemas con Lombok
      -- java = { "google_java_format" },
    },
    format_on_save = function(bufnr)
      -- NO formatear archivos Java automáticamente
      if vim.bo[bufnr].filetype == "java" then
        return
      end
      return { timeout_ms = 500, lsp_fallback = true }
    end,
  },
}
