local mode = assert(arg[1], 'expected test mode')
local modes = { none = true, parser = true, queries = true, full = true, invalid = true }
assert(modes[mode], 'unknown test mode: ' .. mode)

local parser_rtp = mode == 'parser' or mode == 'full' or mode == 'invalid'
local query_rtp = mode == 'queries' or mode == 'full' or mode == 'invalid'
vim.opt.runtimepath = { vim.env.VIMRUNTIME, vim.uv.cwd() }
vim.opt.packpath = {}
if parser_rtp then
  vim.opt.runtimepath:prepend(assert(vim.env.WESL_PARSER_RTP, 'missing WESL_PARSER_RTP'))
end
if query_rtp then
  vim.opt.runtimepath:prepend(assert(vim.env.WESL_QUERY_RTP, 'missing WESL_QUERY_RTP'))
end
local has_parser = #vim.api.nvim_get_runtime_file('parser/wesl.*', true) > 0
local has_queries = #vim.treesitter.query.get_files('wesl', 'highlights') > 0
assert(has_parser == parser_rtp and has_queries == query_rtp, 'unexpected parser/query layout for ' .. mode)

vim.cmd.filetype('on')
local path = vim.fn.tempname()
local wgsl = path .. '.wgsl'
local wgsl_filetype = vim.filetype.match({ filename = wgsl }) or ''
vim.cmd.runtime('plugin/wesl.lua')

if mode == 'invalid' then
  vim.treesitter.query.set('wesl', 'highlights', '(not_a_wesl_node) @comment')
  vim.v.errmsg = ''
  vim.api.nvim_exec_autocmds('FileType', { pattern = 'wesl' })
  assert(vim.v.errmsg:find('not_a_wesl_node', 1, true), 'expected invalid query error')
  print('PASS: invalid query is reported')
  return
end

local function open(filename, expected_filetype, highlighted)
  vim.v.errmsg = ''
  vim.cmd.edit(filename)
  assert(vim.v.errmsg == '', vim.v.errmsg)
  assert(vim.bo.filetype == expected_filetype, 'unexpected filetype for ' .. filename .. ': ' .. vim.bo.filetype)
  local active = vim.treesitter.highlighter.active[vim.api.nvim_get_current_buf()]
  assert((active ~= nil) == highlighted, 'unexpected Tree-sitter state for ' .. filename .. ' (' .. mode .. ')')
end

open('tests/shader.wesl', 'wesl', mode == 'full')
if mode == 'full' then
  local root = vim.treesitter.get_parser(0, 'wesl'):parse()[1]:root()
  assert(not root:has_error(), root:sexpr())
  local query = assert(vim.treesitter.query.get('wesl', 'highlights'))
  local captures = {}
  for id, node in query:iter_captures(root, 0) do
    captures[vim.treesitter.get_node_text(node, 0) .. ':' .. query.captures[id]] = true
  end
  for _, capture in ipairs({ 'import:keyword.import', 'if:attribute', 'fn:keyword.function' }) do
    assert(captures[capture], 'missing capture: ' .. capture)
  end
end
open(path .. '.wesl', 'wesl', mode == 'full')
open(wgsl, wgsl_filetype, false)
print('PASS: ' .. mode)
