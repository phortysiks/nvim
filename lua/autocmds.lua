-- [[ Basic Autocommands ]]
--  See `:help lua-guide-autocommands`

-- Highlight when yanking (copying) text
--  Try it with `yap` in normal mode
--  See `:help vim.hl.hl_op()`
local hl_group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true })
vim.api.nvim_create_autocmd({ 'TextYankPost', 'TextPutPost' }, {
  desc = 'Highlight when yanking or putting text',
  group = hl_group,
  callback = function()
    vim.hl.hl_op()
  end,
})
