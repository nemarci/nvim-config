-- [[ Configure Treesitter ]]
-- See `:help nvim-treesitter`

-- Add languages to be installed here that you want installed for treesitter
require('nvim-treesitter').install { 'bash', 'c', 'cpp', 'go', 'lua', 'markdown', 'markdown_inline', 'python', 'regex',
  'rust', 'tsx', 'typescript', 'vimdoc', 'vim' }

-- Languages for which treesitter based indentation is disabled
local indent_disabled = { python = true }

vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('mn-treesitter', { clear = true }),
  callback = function(args)
    -- Set by bigfile.nvim
    if vim.b[args.buf].bigfile_disable_treesitter then
      return
    end

    -- Fails if there is no parser for this filetype
    if not pcall(vim.treesitter.start, args.buf) then
      return
    end

    local lang = vim.treesitter.language.get_lang(args.match)
    if not indent_disabled[lang] and vim.treesitter.query.get(lang, 'indents') then
      vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

-- Incremental selection, using the mappings built into Neovim (see `:help v_an`)
vim.keymap.set('n', '<c-space>', 'van', { remap = true, desc = 'Select node' })
vim.keymap.set('x', '<c-space>', 'an', { remap = true, desc = 'Expand selection to parent node' })
vim.keymap.set('x', '<M-space>', 'in', { remap = true, desc = 'Shrink selection to child node' })

-- [[ Textobjects ]]
require('nvim-treesitter-textobjects').setup {
  select = {
    lookahead = true, -- Automatically jump forward to textobj, similar to targets.vim
  },
  move = {
    set_jumps = true, -- whether to set jumps in the jumplist
  },
}

-- You can use the capture groups defined in textobjects.scm
for keys, query in pairs {
  ['aa'] = '@parameter.outer',
  ['ia'] = '@parameter.inner',
  ['af'] = '@function.outer',
  ['if'] = '@function.inner',
  ['ac'] = '@class.outer',
  ['ic'] = '@class.inner',
} do
  vim.keymap.set({ 'x', 'o' }, keys, function()
    require('nvim-treesitter-textobjects.select').select_textobject(query, 'textobjects')
  end, { desc = 'Select ' .. query })
end

local moves = {
  goto_next_start = {
    [']m'] = '@function.outer',
    [']]'] = '@class.outer',
  },
  goto_next_end = {
    [']M'] = '@function.outer',
    [']['] = '@class.outer',
  },
  goto_previous_start = {
    ['[m'] = '@function.outer',
    ['[['] = '@class.outer',
  },
  goto_previous_end = {
    ['[M'] = '@function.outer',
    ['[]'] = '@class.outer',
  },
}
for method, keymaps in pairs(moves) do
  for keys, query in pairs(keymaps) do
    vim.keymap.set({ 'n', 'x', 'o' }, keys, function()
      require('nvim-treesitter-textobjects.move')[method](query, 'textobjects')
    end, { desc = method:gsub('_', ' ') .. ' ' .. query })
  end
end

vim.keymap.set('n', '<leader>a', function()
  require('nvim-treesitter-textobjects.swap').swap_next '@parameter.inner'
end, { desc = 'Swap with next parameter' })
vim.keymap.set('n', '<leader>A', function()
  require('nvim-treesitter-textobjects.swap').swap_previous '@parameter.inner'
end, { desc = 'Swap with previous parameter' })

require('treesitter-context').setup {
  enable = true,
  max_lines = 0,
  zindex = 20, -- The Z-index of the context window
}

-- vim: ts=2 sts=2 sw=2 et
