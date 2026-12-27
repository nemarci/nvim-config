-- LSP settings.

-- Enable the following language servers
--  Feel free to add/remove any LSPs that you want here. They will automatically be installed.
--
--  Add any additional override configuration in the following tables. They will be passed to
--  the `settings` field of the server config. You must look up that documentation yourself.
local servers = {
  -- clangd = {},
  -- gopls = {},
  pyright = {},
  -- rust_analyzer = {},  -- rust_analyzer is managed by rustup; this ensures that it's getting updated with the compiler
  -- tsserver = {},
  tinymist = {},
  lua_ls = {
    Lua = {
      workspace = { checkThirdParty = false },
      telemetry = { enable = false },
    },
  },
}

local defaults = require('mn.lsp.defaults');

vim.lsp.config('*', { capabilities = defaults.capabilities })

vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('mn-lsp-attach', { clear = true }),
  callback = function(args)
    defaults.on_attach(vim.lsp.get_client_by_id(args.data.client_id), args.buf)
  end,
})

for server_name, settings in pairs(servers) do
  vim.lsp.config(server_name, { settings = settings })
end

-- Ensure the servers above are installed, and enable them
require('mason-lspconfig').setup {
  ensure_installed = vim.tbl_keys(servers),
  automatic_enable = vim.tbl_keys(servers),
}
