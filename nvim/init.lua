-- COL NUMBER --
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.cursorline = true

-- File Settings --
vim.opt.fileencoding = "utf-8"

-- Tab Spaces --
vim.opt.autoindent = true
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true

-- Scroll --
vim.opt.scrolloff = 10

-- Clipboard
vim.opt.clipboard:append({ "unnamed", "unnamedplus" })

-- Disable netrw --
vim.api.nvim_set_var("loaded_netrw", 1)
vim.api.nvim_set_var("loaded_netrwPlugin", 1)

-- Disable Swapfile --
vim.opt.swapfile = false

-- Leader Key --
vim.g.mapleader = " "

-- Diagnostic --
vim.diagnostic.config({
	virtual_text = {
		prefix = "●",
		source = true,
	},
	float = {
		source = true,
		border = "rounded",
	},
})

-- Trouble --
vim.api.nvim_create_autocmd("QuickFixCmdPost", {
	callback = function()
		vim.cmd([[Trouble qflist open]])
	end,
})

-- Delete Empty Unnamed Buffers --
-- Remove untouched [No Name] buffers (shown as "[buffer N]" in barbar) once a named buffer is entered
vim.api.nvim_create_autocmd("BufEnter", {
	callback = function(args)
		if vim.api.nvim_buf_get_name(args.buf) == "" then
			return
		end
		for _, buf in ipairs(vim.api.nvim_list_bufs()) do
			if
				buf ~= args.buf
				and vim.bo[buf].buflisted
				and vim.bo[buf].buftype == ""
				and vim.api.nvim_buf_get_name(buf) == ""
				and not vim.bo[buf].modified
				and vim.api.nvim_buf_line_count(buf) == 1
				and vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1] == ""
				and #vim.fn.win_findbuf(buf) == 0
			then
				vim.schedule(function()
					if vim.api.nvim_buf_is_valid(buf) then
						pcall(vim.api.nvim_buf_delete, buf, {})
					end
				end)
			end
		end
	end,
})

vim.filetype.add({
	extension = {
		tsx = "typescriptreact",
	},
})

vim.o.background = "light"

vim.g.edge_ename_italic = true
vim.g.edge_style = "aura"
vim.g.edge_float_style = "blend"
vim.g.diagnostic_line_highlight = 1
vim.g.edge_colors_override = {
	bg0 = { "#f2f2f2", "255" },
}

-- IMPORTANT INFORMATION
--   config.autopairs doesn't need to require.
--   this file requires inside of plugins/autopairs.lua
--   (if it was required here, autopairs doesn't work)
require("config.completion")
require("config.lazy")
require("config.keymap")
require("config.lsp")
require("config.lualine")
require("config.neo-tree")
require("config.nvim-cmp")
require("config.nvim-highlight-colors")
require("config.template")
require("config.treesitter")
require("config.ts-autotag")

-- Fix Hilight --
vim.api.nvim_set_hl(0, "@tag.tsx", { link = "Tag" })
vim.api.nvim_set_hl(0, "@tag.delimiter.tsx", { link = "Delimiter" })
vim.api.nvim_set_hl(0, "@constructor.tsx", { link = "Function" })
vim.api.nvim_set_hl(0, "@keyword.tsx", { link = "Keyword" })
