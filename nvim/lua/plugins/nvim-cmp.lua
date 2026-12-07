return {
	"hrsh7th/nvim-cmp",
	event = { "InsertEnter", "CmdlineEnter" },
	dependencies = {
		"hrsh7th/cmp-nvim-lsp",
		"hrsh7th/cmp-buffer",
		"hrsh7th/cmp-path",
		"hrsh7th/cmp-nvim-lsp",
		"hrsh7th/cmp-cmdline",
		"L3MON4D3/LuaSnip",
		"saadparwaiz1/cmp_luasnip",
		"onsails/lspkind.nvim",
	},
	config = function()
		local cmp = require("cmp")
		local luasnip = require("luasnip")

		cmp.setup({
			snippet = {
				expand = function(args)
					luasnip.lsp_expand(args.body)
				end,
			},

			mapping = {
				["<CR>"] = cmp.mapping.confirm({ select = false }),
			},
			sources = {
				{ name = "lazydev", group_index = 0 },
				{ name = "nvim_lsp" },
				{ name = "luasnip" },
				{
					name = "buffer",
					option = {
						get_bufnrs = function()
							return { vim.api.nvim_get_current_buf() }
						end,
						keyword_length = 4,
					},
					entry_filter = function(entry, ctx)
						local row, col = unpack(vim.api.nvim_win_get_cursor(0))
						row = row - 1
						local tsnode = vim.treesitter.get_node({ bufnr = ctx.bufnr, pos = { row, col } })

						if not tsnode then
							return true
						end

						local parent = tsnode:parent()
						if not parent then
							return true
						end

						local func_types = { "function_definition", "function_declaration" }
						return vim.tbl_contains(func_types, parent:type())
					end,
				},
				{ name = "path" },
			},
		})

		cmp.setup.cmdline(":", {
			mapping = cmp.mapping.preset.cmdline(),
			sources = cmp.config.sources({
				{ name = "path" },
			}, {
				{ name = "cmdline" },
			}),
			matching = { disallow_symbol_nonprefix_matching = false },
			view = {
				entries = { name = "custom", separator = " | " },
			},
		})

		cmp.setup.cmdline("/", {
			mapping = cmp.mapping.preset.cmdline(),
			sources = {
				{ name = "buffer" },
			},
			view = {
				entries = { name = "custom", separator = " | " },
			},
		})
	end,
}
