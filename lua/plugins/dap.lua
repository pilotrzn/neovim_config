-- Отладка (DAP): ядро nvim-dap + UI
return {
	{
		"mfussenegger/nvim-dap",
		dependencies = {
			{
				"rcarriga/nvim-dap-ui",
				dependencies = { "nvim-neotest/nvim-nio" },
				config = function()
					local dap = require("dap")
					local dapui = require("dapui")
					dapui.setup()

					-- Открывать/закрывать UI вместе с сессией отладки
					dap.listeners.after.event_initialized["dapui_config"] = dapui.open
					dap.listeners.before.event_terminated["dapui_config"] = dapui.close
					dap.listeners.before.event_exited["dapui_config"] = dapui.close
				end,
			},
			{
				"theHamsta/nvim-dap-virtual-text",
				config = true,
			},
		},
		keys = {
			{ "<leader>d", group = "Debug" },
			{
				"<leader>db",
				function()
					require("dap").toggle_breakpoint()
				end,
				desc = "Точка останова (toggle)",
			},
			{
				"<leader>dB",
				function()
					require("dap").set_breakpoint(vim.fn.input("Условие останова: "))
				end,
				desc = "Условная точка останова",
			},
			{
				"<leader>dc",
				function()
					require("dap").continue()
				end,
				desc = "Старт / продолжить отладку",
			},
			{
				"<leader>dC",
				function()
					require("dap").run_to_cursor()
				end,
				desc = "Выполнить до курсора",
			},
			{
				"<leader>di",
				function()
					require("dap").step_into()
				end,
				desc = "Шаг внутрь (step into)",
			},
			{
				"<leader>dO",
				function()
					require("dap").step_over()
				end,
				desc = "Шаг через (step over)",
			},
			{
				"<leader>do",
				function()
					require("dap").step_out()
				end,
				desc = "Шаг наружу (step out)",
			},
			{
				"<leader>dp",
				function()
					require("dap").pause()
				end,
				desc = "Пауза",
			},
			{
				"<leader>dr",
				function()
					require("dap").restart()
				end,
				desc = "Перезапустить сессию",
			},
			{
				"<leader>dl",
				function()
					require("dap").run_last()
				end,
				desc = "Повторить последнюю конфигурацию",
			},
			{
				"<leader>dt",
				function()
					require("dap").terminate()
				end,
				desc = "Остановить отладку",
			},
			{
				"<leader>dR",
				function()
					require("dap").clear_breakpoints()
				end,
				desc = "Удалить все точки останова",
			},
			{
				"<leader>du",
				function()
					require("dapui").toggle()
				end,
				desc = "Показать / скрыть UI отладчика",
			},
			{
				"<leader>de",
				function()
					require("dapui").eval()
				end,
				mode = { "n", "v" },
				desc = "Вычислить выражение под курсором / выделение",
			},
		},
		config = function()
			-- Иконки в gutter в стиле остальных знаков (см. core/options.lua)
			vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DiagnosticError" })
			vim.fn.sign_define("DapBreakpointCondition", { text = "◆", texthl = "DiagnosticWarn" })
			vim.fn.sign_define("DapLogPoint", { text = "◉", texthl = "DiagnosticInfo" })
			vim.fn.sign_define("DapStopped", { text = "▶", texthl = "DiagnosticOk", linehl = "Visual" })
		end,
	},
}
