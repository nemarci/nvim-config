-- [[ Configure Treesitter ]]
-- See `:help nvim-treesitter`

-- Add languages to be installed here that you want installed for treesitter
require('nvim-treesitter').install { 'bash', 'c', 'cpp', 'go', 'json', 'lua', 'markdown', 'markdown_inline', 'python',
  'regex', 'rust', 'toml', 'tsx', 'typescript', 'typst', 'vimdoc', 'vim' }

-- Languages for which treesitter based indentation is disabled
local indent_disabled = { python = true }

-- You can use the capture groups defined in textobjects.scm
local textobject_keymaps = {
  select_textobject = {
    ['aa'] = '@parameter.outer',
    ['ia'] = '@parameter.inner',
    ['af'] = '@function.outer',
    ['if'] = '@function.inner',
    ['ac'] = '@class.outer',
    ['ic'] = '@class.inner',
  },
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
  swap_next = {
    ['<leader>a'] = '@parameter.inner',
  },
  swap_previous = {
    ['<leader>A'] = '@parameter.inner',
  },
}

-- These are local to the buffer, so that they take precedence over the mappings of Neovim's
-- filetype plugins, and don't hide the builtin motions where there is no matching textobject
local function set_textobject_keymaps(bufnr, lang)
  local query = vim.treesitter.query.get(lang, 'textobjects')
  if not query then
    return
  end

  for method, keymaps in pairs(textobject_keymaps) do
    local module, modes = 'move', { 'n', 'x', 'o' }
    if method == 'select_textobject' then
      module, modes = 'select', { 'x', 'o' }
    elseif vim.startswith(method, 'swap') then
      module, modes = 'swap', { 'n' }
    end

    for keys, capture in pairs(keymaps) do
      if vim.list_contains(query.captures, capture:sub(2)) then
        vim.keymap.set(modes, keys, function()
          require('nvim-treesitter-textobjects.' .. module)[method](capture, 'textobjects')
        end, { buffer = bufnr, desc = method:gsub('_', ' ') .. ' ' .. capture })
      end
    end
  end
end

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

    set_textobject_keymaps(args.buf, lang)
  end,
})

-- Incremental selection, using the mappings built into Neovim (see `:help v_an`)
vim.keymap.set('n', '<c-space>', 'van', { remap = true, desc = 'Select node' })
vim.keymap.set('x', '<c-space>', 'an', { remap = true, desc = 'Expand selection to parent node' })
vim.keymap.set('x', '<C-S-space>', 'in', { remap = true, desc = 'Shrink selection to child node' })

-- [[ Textobjects ]]
require('nvim-treesitter-textobjects').setup {
  select = {
    lookahead = true, -- Automatically jump forward to textobj, similar to targets.vim
  },
  move = {
    set_jumps = true, -- whether to set jumps in the jumplist
  },
}

require('treesitter-context').setup {
  enable = true,
  max_lines = 0,
  zindex = 20, -- The Z-index of the context window
}

-- vim: ts=2 sts=2 sw=2 et
