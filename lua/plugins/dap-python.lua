-- Python: адаптер debugpy (ставится Mason-ом) + конфиги запуска и тестов
return {
	{
		"mfussenegger/nvim-dap-python",
		dependencies = {
			"mfussenegger/nvim-dap",
			"rcarriga/nvim-dap-ui",
		},
		ft = "python",
		keys = {
			{
				"<leader>dtm",
				function()
					require("dap-python").test_method()
				end,
				desc = "Отладить тест-метод (pytest/unittest)",
			},
			{
				"<leader>dtc",
				function()
					require("dap-python").test_class()
				end,
				desc = "Отладить тест-класс",
			},
			{
				"<leader>dts",
				function()
					require("dap-python").debug_selection()
				end,
				mode = "v",
				desc = "Отладить выделенный код",
			},
		},
		config = function()
			-- Mason ставит debugpy в отдельный venv, а в ~/.local/share/nvim/mason/bin
			-- создаёт симлинк `debugpy-adapter` (этот каталог уже в PATH, см. core/options.lua).
			-- Если симлинка нет — можно указать напрямую:
			-- vim.fn.stdpath("data") .. "/mason/packages/debugpy/venv/bin/python"
			require("dap-python").setup("debugpy-adapter")

			-- Определять интерпретатор проекта: venv в проекте или pyenv shim.
			-- По умолчанию nvim-dap-python смотрит VIRTUAL_ENV/CONDA_PREFIX и каталоги
			-- venv/.venv/env/.env рядом с проектом; для pyenv нужен фолбэк.
			local uv = vim.uv or vim.loop
			require("dap-python").resolve_python = function()
				local root = vim.fn.getcwd()
				for _, dir in ipairs({ ".venv", "venv", ".env", "env" }) do
					local path = root .. "/" .. dir .. "/bin/python"
					if uv.fs_stat(path) then
						return path
					end
				end
				return vim.fn.exepath("python3") -- pyenv shim (Python 3.13.13)
			end
		end,
	},
}
