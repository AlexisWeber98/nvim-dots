-- Parche temporal para snacks.nvim
local function safe_require(name)
  local ok, mod = pcall(require, name)
  return ok and mod or nil
end

if safe_require('snacks') then
  -- Deshabilitar temporalmente la funcionalidad problemática
  vim.lsp.handlers["client/registerCapability"] = function() end
  
  -- Configuración mínima
  require('snacks').setup({
    lsp = { enable = false }  -- Deshabilitar integración LSP
  })
  
  vim.notify("✅ snacks.nvim cargado con configuración segura")
end

-- Parche para el error del menú emergente
vim.api.nvim_create_autocmd("UIEnter", {
  once = true,
  callback = function()
    vim.cmd([[
      augroup FixSnacksMenu
        autocmd!
        autocmd MenuPopup * lua vim.cmd('redraw')
      augroup END
    ]])
  end
})
