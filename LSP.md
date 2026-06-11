# LSP Setup

This Neovim setup uses the built-in LSP client with `nvim-lspconfig`.

## Enabled Language Servers

### `ty`

`ty` is used for Python type checking and language intelligence.

It can provide diagnostics and code understanding for Python files. Depending on the current state of the server, some advanced LSP features such as rename may be limited.

### `ruff`

`ruff` is used for Python linting and formatting-related diagnostics.

It is fast and focuses on code quality issues, style problems, imports, and quick fixes. It is not meant to be the main server for semantic features such as project-wide symbol rename.

### `lua_ls`

`lua_ls` is used for Lua development.

It provides completion, diagnostics, hover information, and navigation for Lua files, including this Neovim configuration.

## LSP Keymaps

The leader key is `Space`.

| Key | Action |
| --- | --- |
| `gd` | Go to definition |
| `gr` | Find references with FzfLua |
| `<leader>s` | Document symbols |
| `<leader>S` | Live workspace symbols |
| `K` | Show hover documentation |
| `<leader>rn` | Rename symbol |
| `<leader>ca` | Show code actions |
| `<leader>d` | Show diagnostics under the cursor |

## Rename vs Text Replace

Use LSP rename when changing the name of a variable, function, class, or method.

Use Vim substitution when changing plain text:

```vim
:%s/old/new/gc
```

For Python, if reliable project-wide rename is needed, consider adding `pyright` or `basedpyright` as the semantic Python LSP.
