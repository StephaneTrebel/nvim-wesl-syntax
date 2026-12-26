# WESL Highlighting Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Detect and highlight `.wesl` files in Neovim without a language server.

**Architecture:** `plugin/wesl.lua` registers detection and a `FileType` autocmd. The plugin loads no dependencies itself beyond Neovim's Tree-sitter API; the parser and queries are installed separately. `tests/highlighting.lua` exercises the plugin in fresh Neovim processes; `README.md` documents installation and troubleshooting.

**Tech Stack:** Neovim 0.12, Lua, Tree-sitter, nvim-treesitter `main` for parser installation.

---

### Task 1: Detection and highlighting

- [ ] Write `tests/highlighting.lua` using `vim.cmd.edit` to open `tests/shader.wesl` and a temporary new `.wesl` file; assert `vim.bo.filetype == 'wesl'`. Compare `.wgsl` detection before/after loading the plugin. Run `nvim --headless -u NONE -i NONE -l tests/highlighting.lua none` and expect failure at WESL detection.
- [ ] Extend the test with `parser`, `queries`, `full`, and `invalid` modes. Add the provided parser and query directories to the runtime path independently. Inspect `vim.treesitter.highlighter.active[bufnr]`, assert there are no parse errors with full resources, and verify captures `keyword.import`, `attribute`, and `keyword.function` on `import`, `if`, and `fn`. With both dependencies available, the test must fail until highlighting is started. With an invalid highlights query, the error must reach the caller.
- [ ] Add `plugin/wesl.lua`:

```lua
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
```

- [ ] Run all five modes in separate processes using `WESL_PARSER_RTP` and `WESL_QUERY_RTP` for the upstream artifacts. Expect all modes to pass and `.wgsl` to be unchanged in every mode.

### Task 2: Installation and handoff

- [ ] In `README.md`, explain plugin loading and show a `User TSUpdate` autocmd registering `require('nvim-treesitter.parsers').wesl.install_info` with URL `https://github.com/webgpu-tools/tree-sitter-wesl` and `queries = 'queries/nvim'`. Register before the installer runs, then use `:TSInstall wesl` and reopen the shader. Document `:set filetype?`, runtime lookup of `parser/wesl.*` and `queries/wesl/highlights.scm`, and the headless test commands.
- [ ] Verify the README configuration with a temporary `nvim-treesitter` installation. Document any unverified prerequisites separately from the independently tested highlighting.
- [ ] Update `tasks/todo.md`, run `git diff --cached --check`, and commit the tested integration with the required attribution. Leave `trunk` untouched.
