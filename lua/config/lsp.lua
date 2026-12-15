local cmp_caps = require('blink.cmp').get_lsp_capabilities()

-- Функция для включения форматирования при сохранении
local function enable_format_on_save(client, bufnr)
  vim.api.nvim_create_autocmd("BufWritePre", {
    buffer = bufnr,
    callback = function()
      if client.name == "eslint" then
        vim.cmd("LspEslintFixAll")
      else
        vim.lsp.buf.format({ bufnr = bufnr, async = false })
      end
    end,
    desc = "LSP: Format on save",
  })
end

local function on_attach(client, bufnr)
  -- Отключаем встроенное форматирование у ts_ls, чтобы не мешал ESLint
  if client.name == "ts_ls" then
    client.server_capabilities.documentFormattingProvider = false
  end

  local map = function(mode, lhs, rhs, desc)
    vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
  end

  map("n", "gd", vim.lsp.buf.definition, "LSP: Go to definition")
  map("n", "gr", vim.lsp.buf.references, "LSP: References")
  map("n", "K",  vim.lsp.buf.hover, "LSP: Hover")
  map("n", "<leader>rn", vim.lsp.buf.rename, "LSP: Rename")
  map("n", "<leader>ca", vim.lsp.buf.code_action, "LSP: Code action")
end

local function configure_server(name, overrides)
  vim.lsp.config(name, vim.tbl_deep_extend("force", {
    capabilities = cmp_caps,
    on_attach = on_attach,
  }, overrides or {}))
end

-- Настройка Mason
require("mason").setup({})
require("mason-lspconfig").setup({
  ensure_installed = { "eslint", "html", "cssls", "ts_ls" },
  automatic_enable = false,
})

local eslint_on_attach = vim.lsp.config.eslint.on_attach

configure_server("eslint", {
  on_attach = function(client, bufnr)
    if eslint_on_attach then
      eslint_on_attach(client, bufnr)
    end
    on_attach(client, bufnr)
    enable_format_on_save(client, bufnr)
  end,
})

configure_server("cssls", {
  on_attach = function(client, bufnr)
    on_attach(client, bufnr)
    enable_format_on_save(client, bufnr)
  end,
  settings = {
    css = { validate = true },
    less = { validate = true },
    scss = { validate = true },
  },
})

configure_server("html", {
  settings = {
    html = {
      format = { enable = false },
      validate = { scripts = true, styles = true },
    },
  },
})

configure_server("ts_ls", {
  on_attach = function(client, bufnr)
    on_attach(client, bufnr)
    client.server_capabilities.documentFormattingProvider = false
  end,
})

vim.lsp.enable({ "eslint", "html", "cssls", "ts_ls" })
