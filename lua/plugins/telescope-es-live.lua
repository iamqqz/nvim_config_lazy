-- /lua/plugins/telescope-es-live.lua
-- Reverted to a simple, working :ES command only, removing all other complexities.
-- Only load on Windows (including WSL)

return {
	"nvim-telescope/telescope.nvim",
	dependencies = { "nvim-lua/plenary.nvim" },
	cond = function()
		-- Only load on Windows (including WSL)
		return vim.fn.has("win32") == 1 or vim.fn.isdirectory("/mnt/c") == 1
	end,
	config = function()
		local telescope = require("telescope")
		local pickers = require("telescope.pickers")
		local finders = require("telescope.finders")
		local conf = require("telescope.config").values
		local actions = require("telescope.actions")
		local action_state = require("telescope.actions.state")

		-- Get current working directory
		local function get_cwd()
			return vim.fn.getcwd()
		end

		-- Simple one-shot picker, designed to be reliable.
		local function simple_es_picker(search_term, opts)
			opts = opts or {}
			local cwd = get_cwd()

			-- Build command string based on whether search_term is provided
			local command
			local prompt_title

			if search_term and search_term ~= "" then
				-- With search term: search for specific term in current directory
				command = string.format('cmd /c "chcp 65001 > nul && es -i -path "%s" %s"', cwd, search_term)
				prompt_title = opts.prompt_title or string.format("Everything Search in %s: %s", cwd, search_term)
			else
				-- Without search term: show all files in current directory
				command = string.format('cmd /c "chcp 65001 > nul && es -i -path "%s""', cwd)
				prompt_title = opts.prompt_title or string.format("Everything Search in %s", cwd)
			end

			-- Execute command and get results
			local handle = io.popen(command)
			if not handle then
				vim.notify("Failed to execute es command", vim.log.levels.ERROR)
				return
			end

			local results = {}
			for line in handle:lines() do
				table.insert(results, line)
			end
			handle:close()

			-- Use table finder instead of job finder for better reliability
			pickers
				.new(opts, {
					prompt_title = prompt_title,
					finder = finders.new_table({
						results = results,
						entry_maker = function(line)
							return {
								value = line,
								display = line,
								ordinal = line,
							}
						end,
					}),
					sorter = conf.generic_sorter(opts),
					attach_mappings = function(prompt_bufnr, map)
						actions.select_default:replace(function()
							actions.close(prompt_bufnr)
							local selection = action_state.get_selected_entry()
							if selection then
								vim.cmd("edit " .. selection.value)
							end
						end)
						return true
					end,
				})
				:find()
		end

		-- [[ Global Search Command: :ES [<search_term>] ]]
		vim.api.nvim_create_user_command("ES", function(cmd_opts)
			simple_es_picker(cmd_opts.args, {})
		end, { nargs = "?", complete = "file" })

		print("Simple Telescope ES integration loaded (:ES command only).")
	end,
}
