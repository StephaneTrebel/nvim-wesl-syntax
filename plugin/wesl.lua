vim.filetype.add({ extension = { wesl = 'wesl' } })

vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('WeslHighlighting', { clear = true }),
  pattern = 'wesl',
  callback = function(event)
    if vim.treesitter.language.add('wesl') and vim.treesitter.query.get('wesl', 'highlights') then
      vim.treesitter.start(event.buf, 'wesl')
    end
  end,
})
