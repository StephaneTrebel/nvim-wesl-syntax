# nvim-wesl-syntax

Syntax highlighting for [WESL](https://wesl-lang.dev/) shaders in Neovim 0.12. The plugin detects `*.wesl` files and starts Tree-sitter using the upstream [WESL grammar and Neovim queries](https://github.com/webgpu-tools/tree-sitter-wesl). It does not change `*.wgsl` handling and does not require an LSP or [Conquer of Completion](https://github.com/neoclide/coc.nvim).

## Install

1. Load this repository at startup with your plugin manager. To try a local checkout without a plugin manager, add this to your `init.lua`:

   ```lua
   vim.opt.runtimepath:prepend('/path/to/nvim-wesl-syntax')
   ```

2. Install [`nvim-treesitter`](https://github.com/nvim-treesitter/nvim-treesitter/tree/main) on its `main` branch (not `master`) and follow its prerequisites for the parser installer: `tar`, `curl`, `tree-sitter` CLI 0.26.1 or later, and a C compiler. Add the following to your `init.lua` before any `nvim-treesitter` setup or installation calls:

   ```lua
   vim.api.nvim_create_autocmd('User', {
     pattern = 'TSUpdate',
     callback = function()
       require('nvim-treesitter.parsers').wesl = {
         install_info = {
           url = 'https://github.com/webgpu-tools/tree-sitter-wesl',
           queries = 'queries/nvim',
         },
       }
     end,
   })
   ```

3. Start Neovim with that configuration and run `:TSInstall wesl`. Once installation finishes, restart Neovim and open a `.wesl` file. Highlighting starts automatically.

`nvim-treesitter` is only used to install the parser and queries. If they are already on your `runtimepath`, the plugin uses Neovim's built-in Tree-sitter API directly.

## Troubleshooting

- `:set filetype?` should show `filetype=wesl`.
- If the buffer opens without highlighting, check for both the parser and highlight queries:
  ```vim
  :lua print(vim.inspect(vim.api.nvim_get_runtime_file('parser/wesl.*', true)))
  :lua print(vim.inspect(vim.treesitter.query.get_files('wesl', 'highlights')))
  ```
  Both commands should list at least one path. If either list is empty, check the parser registration and run `:TSInstall! wesl` to reinstall it.
- Use `:Inspect` on a token to see its Tree-sitter captures.

## Headless tests

From the repository root, the first test requires only Neovim. For the other modes, use separate runtime roots so the parser and queries can be tested independently. The following shell example uses the default `nvim-treesitter` installation directory; adjust `install_dir` if you configured a different one.

```sh
nvim --headless -u NONE -i NONE -l tests/highlighting.lua none
install_dir="${XDG_DATA_HOME:-$HOME/.local/share}/${NVIM_APPNAME:-nvim}/site"
fixture=$(mktemp -d)
mkdir "$fixture/parser-runtime" "$fixture/query-runtime"
ln -s "$install_dir/parser" "$fixture/parser-runtime/parser"
ln -s "$install_dir/queries" "$fixture/query-runtime/queries"
export WESL_PARSER_RTP="$fixture/parser-runtime"
export WESL_QUERY_RTP="$fixture/query-runtime"
for mode in parser queries full invalid; do
  nvim --headless -u NONE -i NONE -l tests/highlighting.lua "$mode" || exit 1
done
```

The `invalid` test deliberately emits an error from a broken query, then verifies that it was reported.
