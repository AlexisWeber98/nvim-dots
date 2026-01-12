-- =========================
-- Auto imports (JS / TS)
-- =========================
vim.api.nvim_create_autocmd("BufWritePre", {
  pattern = { "*.ts", "*.tsx", "*.js", "*.jsx" },
  callback = function()
    vim.lsp.buf.format({ async = false })
    vim.cmd("silent! lua require('lazyvim.util').lsp.action('source.organizeImports')")
  end,
})

-- =========================
-- Auto format (EXCEPTO Java)
-- =========================
vim.api.nvim_create_autocmd("BufWritePre", {
  pattern = "*",
  callback = function()
    if vim.bo.filetype == "java" then
      return -- 🚫 Java NO se autoformatea
    end

    if vim.g.autoformat_enabled then
      require("conform").format({ lsp_fallback = true })
    end
  end,
})
