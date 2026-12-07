local map = vim.keymap.set
local def_opts = { noremap = true, silent = true }

-- barbar --
map("n", "<A-h>", "<cmd>BufferPrevious<cr>", def_opts)
map("n", "<A-l>", "<cmd>BufferNext<cr>", def_opts)

map("n", "<A-w>", "<cmd>BufferClose<cr>", def_opts)

map("n", "<leader>bb", "<cmd>BufferOrderByBufferNumber<cr>", def_opts)
map("n", "<leader>bn", "<cmd>BufferOrderByName<cr>", def_opts)
map("n", "<leader>bd", "<cmd>BufferOrderByDirectory<cr>", def_opts)
map("n", "<leader>bl", "<cmd>BufferOrderByLanguage<cr>", def_opts)
map("n", "<leader>bw", "<cmd>BufferOrderByWindowNumber<cr>", def_opts)

-- neo-tree --
map("n", "<C-n>", "<cmd>Neotree toggle left<cr>", { silent = true })

-- trouble --
map("n", "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", { desc = "Diagnostics" })
map("n", "<leader>xX", "<cmd>Trouble diagnostics filter.buf=0<cr>", { desc = "Buffer Diagnostic" })
map("n", "<leader>cs", "<cmd>Trouble symbols toggle focus=false<cr>", { desc = "Symbols (Trouble)" })
map(
	"n",
	"<leader>cl",
	"<cmd>Trouble lsp toggle focus=false win.position=right<cr>",
	{ desc = "LSP Definitions / references / ... (Trouble)" }
)
map("n", "<leader>xL", "<cmd>Trouble loclist toggle<cr>", { desc = "Location List (Trouble)" })
map("n", "<leader>xQ", "<cmd>Trouble qflist toggle<cr>", { desc = "Quickfix List (Trouble)" })

-- Telescope --
map("n", "<Leader>ff", "<cmd>Telescope find_files<cr>", { noremap = true, silent = true })
map("n", "<Leader>fg", "<cmd>Telescope live_grep<cr>", { noremap = true, silent = true })
map("n", "<Leader>fb", "<cmd>Telescope buffers<cr>", { noremap = true, silent = true })
map("n", "<Leader>fh", "<cmd>Telescope help_tags<cr>", { noremap = true, silent = true })

map("n", "<C-h>", "<C-w>h")
map("n", "<C-l>", "<C-w>l")

-- Lazygit
map("n", "<leader>lg", function()
	Snacks.lazygit()
end, { desc = "Lazygit" })

-- Template --
map("n", "<Leader>t", function()
	vim.fn.feedkeys(":Template ")
end, { remap = true })

local dropbar_api = require("dropbar.api")
-- dropbar --
map("n", "<leader>;", dropbar_api.pick, def_opts)
map("n", "[;", dropbar_api.goto_context_start, def_opts)
map("n", "];", dropbar_api.select_next_context, def_opts)

-- glance --
map("n", "gD", "<cmd>Glance definitions<cr>", def_opts)
map("n", "gR", "<cmd>Glance references<cr>", def_opts)
map("n", "gY", "<cmd>Glance type_definitions<cr>", def_opts)
map("n", "gM", "<cmd>Glance implementations<cr>", def_opts)

-- namu --
map("n", "<leader>ss", "<cmd>Namu symbols<cr>", def_opts)
map("n", "<leader>sw", "<cmd>Namu workspace<cr>", def_opts)

-- nvim-cmp --
-- Fall back to the native key when the cmp menu is not visible
local function cmp_or_fallback(action, key)
	return function()
		local ok, cmp = pcall(require, "cmp")
		if ok and cmp.visible() then
			cmp[action]()
		else
			vim.api.nvim_feedkeys(vim.keycode(key), "n", false)
		end
	end
end

map({ "i", "s" }, "<C-n>", cmp_or_fallback("select_next_item", "<C-n>"), def_opts)
map({ "i", "s" }, "<C-p>", cmp_or_fallback("select_prev_item", "<C-p>"), def_opts)
map("i", "<C-e>", cmp_or_fallback("abort", "<C-e>"), def_opts)

map({ "i", "s" }, "<Tab>", function()
	local ok, cmp = pcall(require, "cmp")
	local luasnip = require("luasnip")
	if ok and cmp.visible() then
		local line = vim.api.nvim_get_current_line()
		local col = vim.api.nvim_win_get_cursor(0)[2]
		local before_cursor = line:sub(1, col)

		local is_astro_component = vim.bo.filetype == "astro" and before_cursor:match("<[%u][%w_]*$")

		cmp.confirm({ select = true })

		if is_astro_component then
			vim.schedule(function()
				local row, current_col = unpack(vim.api.nvim_win_get_cursor(0))

				vim.api.nvim_buf_set_text(0, row - 1, current_col, row - 1, current_col, { " />" })

				-- Place the cursor after the space, right before "/>"
				vim.api.nvim_win_set_cursor(0, { row, current_col + 1 })
			end)
		end
	elseif luasnip.expand_or_jumpable() then
		luasnip.expand_or_jump()
	else
		vim.api.nvim_feedkeys(vim.keycode("<Tab>"), "n", false)
	end
end, def_opts)

map({ "i", "s" }, "<S-Tab>", function()
	local ok, cmp = pcall(require, "cmp")
	local luasnip = require("luasnip")
	if ok and cmp.visible() then
		cmp.select_prev_item()
	elseif luasnip.jumpable(-1) then
		luasnip.jump(-1)
	else
		vim.api.nvim_feedkeys(vim.keycode("<S-Tab>"), "n", false)
	end
end, def_opts)

map("i", "<C-Space>", function()
	require("cmp").complete()
end, def_opts)

-- gitgraph --
map("n", "<leader>gl", function()
	require("gitgraph").draw({}, { all = true, max_count = 5000 })
end, vim.tbl_extend("force", def_opts, { desc = "GitGraph - Draw" }))

-- flash --
map({ "n", "x", "o" }, "s", function()
	require("flash").jump()
end, vim.tbl_extend("force", def_opts, { desc = "Flash" }))
-- Visual "S" is left to nvim-surround
map({ "n", "o" }, "S", function()
	require("flash").treesitter()
end, vim.tbl_extend("force", def_opts, { desc = "Flash Treesitter" }))

-- nvim-dap --
local function dap_call(action)
	return function()
		require("dap")[action]()
	end
end

map("n", "<leader>db", dap_call("toggle_breakpoint"), vim.tbl_extend("force", def_opts, { desc = "DAP Toggle Breakpoint" }))
map("n", "<leader>dc", dap_call("continue"), vim.tbl_extend("force", def_opts, { desc = "DAP Continue / Start" }))
map("n", "<leader>dn", dap_call("step_over"), vim.tbl_extend("force", def_opts, { desc = "DAP Step Over" }))
map("n", "<leader>di", dap_call("step_into"), vim.tbl_extend("force", def_opts, { desc = "DAP Step Into" }))
map("n", "<leader>do", dap_call("step_out"), vim.tbl_extend("force", def_opts, { desc = "DAP Step Out" }))
map("n", "<leader>dt", dap_call("terminate"), vim.tbl_extend("force", def_opts, { desc = "DAP Terminate" }))
map("n", "<leader>du", function()
	require("dap")
	require("dapui").toggle()
end, vim.tbl_extend("force", def_opts, { desc = "DAP Toggle UI" }))

-- Misc --
-- Typing "q:" by mistake opens the command-line window; treat it as ":" instead
map("n", "q:", ":", { noremap = true, desc = "Command-line (avoid cmdwin)" })
