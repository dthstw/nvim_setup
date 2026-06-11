# Neovim Setup

My personal Neovim configuration.

## Features

- Built-in Neovim package manager via `vim.pack`
- LSP setup for Python and Lua
- FzfLua for file search and live grep
- Treesitter highlighting
- Oil file explorer
- Kanagawa theme
- LeetCode integration

## Keymaps

Leader key: `Space`

| Key | Action |
| --- | --- |
| `<leader><leader>` | Find files |
| `<leader>/` | Live grep |
| `gd` | Go to definition |
| `gr` | Find references |
| `K` | Hover docs |
| `<leader>rn` | Rename symbol |
| `<leader>ca` | Code action |
| `<leader>d` | Show diagnostics |
| `-` | Open parent directory with Oil |
| `<leader>g` | Open LazyGit |

## LSP

See [`LSP.md`](./LSP.md).
