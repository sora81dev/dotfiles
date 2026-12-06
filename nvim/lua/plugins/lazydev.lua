return {
	"folke/lazydev.nvim",
	ft = "lua",
	opts = {
		library = {
			-- `vim.uv` の型定義
			{ path = "${3rd}/luv/library", words = { "vim%.uv" } },
		},
	},
}
