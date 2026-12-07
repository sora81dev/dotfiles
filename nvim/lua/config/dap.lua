-- This file is required from plugins/nvim-dap.lua (loaded lazily on first use)
local dap = require("dap")
local dapui = require("dapui")

dapui.setup()

dap.listeners.after.event_initialized["dapui_config"] = function()
	dapui.open()
end
dap.listeners.before.event_terminated["dapui_config"] = function()
	dapui.close()
end
dap.listeners.before.event_exited["dapui_config"] = function()
	dapui.close()
end

-- ----------
-- Helpers
-- ----------
local function pick_elf()
	return vim.fn.input("ELF: ", vim.fn.getcwd() .. "/", "file")
end

local last_chip = "STM32F446RETx"
local function pick_chip()
	-- See `probe-rs chip list` for valid names
	last_chip = vim.fn.input("Chip: ", last_chip)
	return last_chip
end

-- ----------
-- Adapters
-- ----------
-- gdb (>= 14) speaks DAP natively. Connects to a running OpenOCD gdb server.
dap.adapters.gdb = {
	type = "executable",
	command = "gdb",
	args = { "--interpreter=dap", "--eval-command", "set print pretty on" },
}

-- probe-rs ships its own DAP server and flashes the target by itself.
dap.adapters["probe-rs-debug"] = {
	type = "server",
	port = "${port}",
	executable = {
		command = "probe-rs",
		args = { "dap-server", "--port", "${port}" },
	},
}

-- ----------
-- Configurations
-- ----------
local embedded_configs = {
	{
		name = "probe-rs: flash & debug",
		type = "probe-rs-debug",
		request = "launch",
		cwd = "${workspaceFolder}",
		chip = pick_chip,
		flashingConfig = {
			flashingEnabled = true,
			haltAfterReset = false,
		},
		-- nvim-dap only evaluates top-level functions, so build the nested table here
		coreConfigs = function()
			return {
				{
					coreIndex = 0,
					programBinary = pick_elf(),
				},
			}
		end,
	},
	{
		-- Start OpenOCD first, e.g.
		--   openocd -f interface/stlink.cfg -f target/stm32f4x.cfg
		-- This only attaches; flash the firmware beforehand.
		name = "gdb: attach to OpenOCD (localhost:3333)",
		type = "gdb",
		request = "attach",
		target = "localhost:3333",
		program = pick_elf,
		cwd = "${workspaceFolder}",
	},
}

dap.configurations.c = embedded_configs
dap.configurations.cpp = embedded_configs
dap.configurations.rust = embedded_configs
