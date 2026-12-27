-- See `:help rustaceanvim`
-- rust-analyzer itself is managed by rustup
local function rust_lsp(...)
  local args = { ... }
  return function()
    vim.cmd.RustLsp(args)
  end
end

vim.g.rustaceanvim = {
  tools = {
    float_win_config = {
      border = 'rounded',
    },
  },
  server = {
    capabilities = require('mn.lsp.defaults').capabilities,
    default_settings = {
      ['rust-analyzer'] = {
        check = {
          command = 'clippy',
        },
      },
    },
    -- The default LSP keymaps are set by the `LspAttach` autocmd in `mn.lsp`
    on_attach = function(_, bufnr)
      local nmap = function(keys, func, desc)
        vim.keymap.set('n', keys, func, { buffer = bufnr, desc = desc })
      end

      vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })

      nmap('<leader>ha', rust_lsp('hover', 'actions'), '[H]over [A]ctions')
      nmap('<leader>cg', rust_lsp('codeAction'), '[C]ode Action [G]roup')
      nmap('<leader>i', function() vim.lsp.inlay_hint.enable(true, { bufnr = bufnr }) end, 'Enable [i]nlay hints')
      nmap('<leader>I', function() vim.lsp.inlay_hint.enable(false, { bufnr = bufnr }) end, 'Disable [I]nlay hints')
      nmap('<leader>em', rust_lsp('expandMacro'), '[E]xpand [M]acro')
      nmap('<leader>rr', rust_lsp('runnables'), '[R]ust [R]unnables')
      nmap('<leader>rd', rust_lsp('debuggables'), '[R]ust [D]ebuggables')
    end,
  },
  -- codelldb is installed by mason (see `kickstart.plugins.debug`) and detected automatically
}
