-- Set leader
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Relative line numbers
vim.o.relativenumber = true
vim.o.number = true

-- Case insenstive searching
vim.o.ignorecase = true
vim.o.smartcase = true

-- Use terminal OSC52 clipboard when desktop clipboard tools are unavailable.
vim.g.clipboard = {
	name = 'OSC 52',
	copy = {
		['+'] = require('vim.ui.clipboard.osc52').copy('+'),
		['*'] = require('vim.ui.clipboard.osc52').copy('*'),
	},
	paste = {
		['+'] = require('vim.ui.clipboard.osc52').paste('+'),
		['*'] = require('vim.ui.clipboard.osc52').paste('*'),
	},
}

-- Sync clipboards
vim.schedule(function() vim.o.clipboard = 'unnamedplus' end)

-- Raise dialog if unsaved buffer
vim.o.confirm = true

--Snappy escape
vim.o.timeoutlen = 300

--  Vim diagnostics
vim.diagnostic.config({
	severity_sort = true,
	update_in_insert = false,
	float = { source = 'if_many' },
	jump = { float = true },
})

-- Show diagnostics
vim.keymap.set('n', '<leader>d', vim.diagnostic.open_float, { desc = 'Show diagnostics' })

-- Easily move between windows
vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

vim.keymap.set('n', '<Esc>', '<cmd>noh<CR><Esc>', { silent = true })


-- Hihlight yanks
vim.api.nvim_create_autocmd('TextYankPost', {
	group = vim.api.nvim_create_augroup('highlight-yank', { clear = true }),
	callback = function() vim.highlight.on_yank() end
})


-- Plugins
vim.pack.add({

	'https://github.com/ibhagwan/fzf-lua',
	'https://github.com/nvim-treesitter/nvim-treesitter',
	'https://github.com/stevearc/oil.nvim',
	'https://github.com/neovim/nvim-lspconfig',
	'https://github.com/karb94/neoscroll.nvim',
	'https://github.com/nvim-lua/plenary.nvim',
	'https://github.com/nvim-tree/nvim-web-devicons',
	'https://github.com/folke/which-key.nvim',
	'https://github.com/kdheepak/lazygit.nvim',
	'https://github.com/MunifTanjim/nui.nvim',
	'https://github.com/MeanderingProgrammer/render-markdown.nvim',
	'https://github.com/rebelot/kanagawa.nvim',
	'https://github.com/kawre/leetcode.nvim',
	'https://github.com/esmuellert/codediff.nvim',
	'https://github.com/goolord/alpha-nvim',
	'https://github.com/windwp/nvim-autopairs',
	{ src = 'https://github.com/saghen/blink.cmp', version = vim.version.range('1.x') }, -- pinning so rust binary dependency automatically downloads
})

-- Autopairs
require('nvim-autopairs').setup({})

-- Completion
require('blink.cmp').setup({
	keymap = { preset = 'default' },
	appearance = {
		nerd_font_variant = 'mono',
	},
	completion = {
		documentation = { auto_show = false },
	},
	sources = {
		default = { 'lsp', 'path', 'snippets', 'buffer' },
	},
	fuzzy = {
		implementation = 'prefer_rust_with_warning',
	},
})

-- FzfLua
require("fzf-lua").setup({
	keymap = {
		builtin = {
			["<C-d>"] = 'preview-page-down',
			["<C-u>"] = 'preview-page-up',
		},
	},
})

vim.keymap.set('n', '<leader><leader>', '<cmd>FzfLua files<cr>', { desc = 'Find files' })
vim.keymap.set('n', '<leader>/', '<cmd>FzfLua live_grep<cr>', { desc = 'Find live grep' })
vim.keymap.set('n', '<leader>s', '<cmd>FzfLua lsp_document_symbols<cr>', { desc = 'Document symbols' })
vim.keymap.set('n', '<leader>S', '<cmd>FzfLua lsp_live_workspace_symbols<cr>', { desc = 'Live workspace symbols' })
vim.keymap.set('n', '<leader>tf', '<cmd>lcd %:p:h | terminal<cr>', { desc = 'Terminal in file directory' })
vim.keymap.set('n', '<leader>cr', function()
	local root = vim.fn.systemlist('git rev-parse --show-toplevel')[1]
	if vim.v.shell_error ~= 0 or root == '' then
		vim.notify('Not inside a git repository', vim.log.levels.ERROR)
		return
	end

	vim.cmd('cd ' .. vim.fn.fnameescape(root))
	vim.notify('cwd: ' .. root)
end, { desc = 'Change cwd to repo root' })
vim.keymap.set('n', '<leader>cf', '<cmd>cd %:p:h<cr><cmd>pwd<cr>', { desc = 'Change cwd to file directory' })
vim.keymap.set('n', '<leader>yr', function()
	local path = vim.fn.expand('%:.')
	vim.fn.setreg('+', path)
	vim.notify('copied: ' .. path)
end, { desc = 'Copy relative file path' })

-- TreeSitter
vim.cmd('syntax on')
vim.api.nvim_create_autocmd('FileType', {
	callback = function() pcall(vim.treesitter.start) end,
})

--LSP
vim.lsp.enable({
	'ty',
	'ruff',
	'lua_ls'
})
vim.o.signcolumn = 'yes'
vim.keymap.set('n', 'gd', vim.lsp.buf.definition, { desc = 'Go to definition' })
vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename, { desc = 'Rename symbol' })
vim.keymap.set('n', 'gr', '<cmd>FzfLua lsp_references<cr>', { desc = 'Find references' })
vim.keymap.set('n', 'K', vim.lsp.buf.hover, { desc = 'Hover docs' })
vim.keymap.set('n', '<leader>ca', vim.lsp.buf.code_action, { desc = 'Code action' })
-- Auto-format ("lint") on save (adapted from neovim docs :help auto-format)
vim.api.nvim_create_autocmd('LspAttach', {
	group = vim.api.nvim_create_augroup('my.lsp', { clear = true }),
	callback = function(ev)
		local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
		if not client:supports_method('textDocument/willSaveWaitUntil')
		    and client:supports_method('textDocument/formatting') then
			vim.api.nvim_create_autocmd('BufWritePre', {
				group = vim.api.nvim_create_augroup('my.lsp.fmt', { clear = false }),
				buffer = ev.buf,
				callback = function()
					vim.lsp.buf.format({ bufnr = ev.buf, id = client.id, timeout_ms = 3000 })
				end,
			})
		end
	end,
})

-- Neoscroll
require('neoscroll').setup({
	hide_cursor = false,
	stop_eof = true,
	easing = 'quadratic',
	duration_multiplier = 0.30,
})

-- Oil
require("oil").setup({
	view_options = {
		show_hidden = true,
	},
})
vim.keymap.set("n", "-", "<CMD>Oil<CR>", { desc = "Open parent directory" })

-- LeetCode
-- LeetCode
require("leetcode").setup({
	lang = "python3",
	cn = { enabled = false },
	storage = {
		home = vim.fn.stdpath("data") .. "/leetcode",
		cache = vim.fn.stdpath("cache") .. "/leetcode",
	},
	picker = { provider = "fzf-lua" },
	injector = {
		python3 = {
			before = {
				"from typing import List, Optional",
				"from collections import defaultdict, deque, Counter",
				"import heapq",
			},
		},
	},
	description = { position = "left", width = "40%" },
	keys = { toggle = { "q" }, confirm = { "<CR>" } },
})

vim.keymap.set('n', '<leader>lm', '<cmd>Leet menu<cr>', { desc = 'LC: menu' })
vim.keymap.set('n', '<leader>ll', '<cmd>Leet list<cr>', { desc = 'LC: list problems' })
vim.keymap.set('n', '<leader>ld', '<cmd>Leet desc<cr>', { desc = 'LC: toggle description' })
vim.keymap.set('n', '<leader>lr', '<cmd>Leet run<cr>', { desc = 'LC: run tests' })
vim.keymap.set('n', '<leader>ls', '<cmd>Leet submit<cr>', { desc = 'LC: submit' })
vim.keymap.set('n', '<leader>lc', '<cmd>Leet console<cr>', { desc = 'LC: console (custom tests)' })
vim.keymap.set('n', '<leader>li', '<cmd>Leet info<cr>', { desc = 'LC: problem info' })
vim.keymap.set('n', '<leader>lt', '<cmd>Leet tabs<cr>', { desc = 'LC: switch between open problems' })
vim.keymap.set('n', '<leader>lL', '<cmd>Leet lang<cr>', { desc = 'LC: change language' })
vim.keymap.set('n', '<leader>lR', '<cmd>Leet random difficulty=medium<cr>', { desc = 'LC: random medium' })


-- Lazygit.nvim
vim.keymap.set('n', '<leader>g', '<cmd>LazyGit<cr>', { desc = 'Lazygit' })

-- Codediff (vscode life diffs :))
require("codediff").setup({})

-- Markdown
require('render-markdown').setup({})

local status_ok, alpha = pcall(require, "alpha")
if status_ok then
	local dashboard = require("alpha.themes.dashboard")

	math.randomseed(os.time())

	local function pick_color()
		local colors = { "String", "Identifier", "Keyword", "Number" }
		return colors[math.random(#colors)]
	end

	local function footer()
		
		local datetime = os.date(" %d-%m-%Y   %H:%M:%S")
		local version = vim.version()
		local nvim_version_info = "   v" .. version.major .. "." .. version.minor .. "." .. version.patch

		return datetime .. nvim_version_info
	end

	local logo = {
		"",
		"",
		"      ░░                                                  ░░      ",
		"      ████                                              ████      ",
		"      ██▓▓██                                          ██  ██      ",
		"      ██▓▓▓▓██                                      ██    ██      ",
		"  ██████▓▓▓▓▓▓██████████████████████████████████████      ██████  ",
		"  ██░░░░░░▓▓▓▓▓▓░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░      ░░░░░░██  ",
		"  ██▓▓▒▒▒▒▒▒▓▓▓▓▓▓▒▒▒▒▒▒▒▒▒▒▒▒▒▒░░▒▒▒▒▒▒▒▒▒▒▒▒▒▒      ▒▒▒▒▒▒  ██  ",
		"  ██▓▓▒▒▒▒▒▒▒▒▓▓▓▓▓▓▒▒▒▒▒▒▒▒▒▒▒▒░░▒▒▒▒▒▒▒▒▒▒▒▒      ░░▒▒▒▒    ██  ",
		"  ██░░▓▓▓▓▒▒▒▒▒▒▓▓▓▓▒▒▒▒▒▒▒▒▒▒▒▒░░▒▒▒▒▒▒▒▒▒▒▒▒    ▒▒▒▒▒▒    ░░██  ",
		"  ██░░▓▓▓▓▓▓▓▓▒▒▒▒▓▓▒▒▒▒▒▒▒▒▒▒▒▒░░▒▒▒▒▒▒▒▒▒▒▒▒  ▒▒▒▒        ░░██  ",
		"  ██░░▒▒▓▓▓▓▓▓▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒░░▒▒▒▒▒▒▒▒  ▒▒▒▒▒▒        ▒▒░░██  ",
		"  ██▒▒▒▒▒▒▓▓▓▓▓▓▒▒▒▒▒▒▓▓▓▓▒▒▒▒▒▒░░▒▒▒▒▒▒    ▒▒▒▒        ▒▒▒▒  ██  ",
		"  ██▓▓▓▓▓▓▒▒▒▒▓▓▓▓▒▒▒▒▒▒▓▓▓▓▒▒▒▒░░▒▒▒▒    ▒▒▒▒▒▒    ▒▒▒▒      ██  ",
		"  ██░░▓▓▓▓▒▒▒▒▒▒▓▓▒▒▒▒▒▒▒▒▓▓▒▒▒▒░░▒▒    ░░▒▒  ▒▒  ░░▒▒      ░░██  ",
		"  ██▒▒▒▒▓▓▓▓▒▒▒▒▒▒▒▒▓▓▒▒▒▒▒▒▓▓    ▒▒  ▒▒▒▒    ▒▒▒▒▒▒      ▒▒  ██  ",
		"  ██▓▓▓▓▒▒▓▓▓▓▓▓▒▒▒▒▓▓▓▓▓▓▒▒      ▒▒▒▒▒▒      ▒▒▒▒      ▒▒    ██  ",
		"  ██░░▓▓▓▓▒▒▒▒▓▓▒▒▓▓▒▒▒▒▓▓        ▒▒▒▒    ▒▒▒▒  ▒▒  ▒▒▒▒    ░░██  ",
		"  ██░░▓▓▓▓▓▓▓▓▒▒▒▒▓▓▒▒▒▒      ░░░░▒▒▒▒  ░░▒▒    ▒▒▒▒        ░░██  ",
		"  ██░░▒▒▓▓▓▓▓▓▓▓▒▒▒▒▓▓▓▓    ▒▒▒▒░░  ▒▒▒▒▒▒    ▒▒▒▒        ▒▒░░██  ",
		"  ██░░░░░░▓▓▓▓▓▓░░░░░░▓▓  ░░░░      ░░      ░░░░░░      ░░░░░░██  ",
		"  ██░░▒▒▒▒▒▒▓▓▓▓░░▒▒▒▒▒▒▒▒▒▒      ░░▒▒    ░░    ▒▒    ░░▒▒▒▒░░██  ",
		"  ██░░▓▓▓▓▒▒▒▒▓▓▒▒▓▓▓▓▓▓▒▒    ▒▒░░  ▒▒▒▒▒▒      ▒▒  ▒▒▒▒    ░░██  ",
		"  ██░░▒▒▓▓▓▓▓▓▒▒▒▒▒▒▓▓▓▓    ▒▒      ▒▒▒▒      ▒▒▒▒▒▒      ▒▒░░██  ",
		"  ██░░▒▒▓▓▓▓▓▓▓▓▒▒▓▓▒▒▓▓  ▒▒      ▒▒▒▒      ▒▒  ▒▒        ▒▒░░██  ",
		"  ██░░▒▒▒▒▒▒▓▓▓▓▒▒▓▓▓▓▒▒▒▒    ▒▒░░  ▒▒    ▒▒    ▒▒    ▒▒▒▒▒▒░░██  ",
		"  ██░░▒▒▓▓▒▒▒▒▒▒▒▒▓▓▓▓▓▓▒▒  ▒▒      ▒▒▒▒▒▒      ▒▒▒▒▒▒▒▒  ▒▒░░██  ",
		"  ██░░▒▒▓▓▓▓▓▓▓▓▒▒▒▒▒▒▓▓  ▒▒      ▒▒▒▒      ▒▒▒▒▒▒        ▒▒░░██  ",
		"  ██░░▒▒▒▒▓▓▓▓▓▓▒▒▒▒▒▒▒▒░░    ▒▒░░▒▒▒▒    ░░▒▒  ▒▒      ▒▒▒▒░░██  ",
		"  ██░░▒▒▒▒▒▒▒▒▓▓▒▒▓▓▓▓▓▓▒▒  ▒▒      ▒▒▒▒▒▒      ▒▒  ▒▒▒▒▒▒▒▒░░██  ",
		"  ██░░▒▒▒▒▓▓▓▓▒▒▒▒▒▒▓▓▓▓  ▒▒      ▒▒▒▒        ▒▒▒▒▒▒    ▒▒▒▒░░██  ",
		"  ██░░▒▒▒▒▒▒▓▓▓▓▒▒▒▒▒▒▒▒░░  ▒▒▒▒░░▒▒▒▒    ░░▒▒▒▒      ░░▒▒▒▒░░██  ",
		"  ██░░▒▒▒▒▒▒▒▒▓▓▓▓▒▒▓▓▓▓  ▒▒▒▒      ▒▒▒▒▒▒    ▒▒    ▒▒▒▒▒▒▒▒░░██  ",
		"  ██░░▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▓▓▒▒▒▒  ▒▒░░▒▒        ▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒░░██  ",
		"  ██░░▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒  ▒▒▒▒    ▒▒    ░░▒▒▒▒      ▒▒▒▒▒▒▒▒░░██  ",
		"  ██░░░░▒▒▒▒▒▒▒▒▓▓▓▓▒▒▒▒▒▒      ░░▒▒▒▒      ▒▒    ▒▒▒▒▒▒▒▒░░░░██  ",
		"  ██████░░░░▒▒▒▒▒▒▓▓▒▒▒▒    ▒▒▒▒░░        ▒▒▒▒  ▒▒▒▒▒▒░░░░██████  ",
		"        ████░░░░▒▒▒▒▒▒    ░░          ▒▒░░▒▒▒▒▒▒▒▒░░░░████        ",
		"            ████░░░░▒▒      ▒▒    ▒▒▒▒▓▓▓▓▓▓▒▒░░░░████            ",
		"                ██      ▒▒▒▒▒▒▒▒░░▒▒▒▒▒▒▒▒▓▓▓▓▓▓██                ",
		"              ██    ████░░░░▒▒▒▒░░▒▒▒▒░░░░████▓▓▓▓██              ",
		"            ██    ██    ████░░░░░░░░░░████    ██▓▓▓▓██            ",
		"          ████████          ████░░████          ████████          ",
		"                                ██                                "
	}

	dashboard.section.header.val = logo
	dashboard.section.header.opts.hl = pick_color()

	
	dashboard.section.buttons.val = {
		dashboard.button("<leader>ff", "  File Explorer", "<cmd>FzfLua files<cr>"),
		dashboard.button("<leader>fo", "  Find File", "<cmd>FzfLua files<cr>"),
		dashboard.button("<leader>fw", "  Find Word", "<cmd>FzfLua live_grep<cr>"),
		dashboard.button("q", "  Quit", ":qa<cr>")
	}

	dashboard.section.footer.val = footer()
	dashboard.section.footer.opts.hl = "Constant"

	alpha.setup(dashboard.opts)

	vim.cmd([[ autocmd FileType alpha setlocal nofoldenable ]])
end

-- Kanagawa
require('kanagawa').setup({
	colors = {
		theme = {
			all = {
				ui = {
					bg_gutter = "none"
				}
			}
		}
	}
})
vim.cmd('colorscheme kanagawa-wave') -- need to call after setup

-- Which key
require("which-key").setup({})
