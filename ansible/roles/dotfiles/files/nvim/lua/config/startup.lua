local M = {}

local function expand_path(path)
	return vim.fn.fnamemodify(vim.fn.expand(path), ":p")
end

local function is_empty_scratch(buf)
	if not vim.api.nvim_buf_is_valid(buf) then
		return false
	end

	return vim.api.nvim_buf_get_name(buf) == ""
		and vim.bo[buf].buftype == ""
		and not vim.bo[buf].modified
		and vim.api.nvim_buf_line_count(buf) == 1
		and vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1] == ""
end

local function started_with_stdin()
	for _, arg in ipairs(vim.v.argv) do
		if arg == "-" then
			return true
		end
	end
	return false
end

function M.started_with_directory()
	return vim.fn.argc(-1) == 1 and vim.fn.isdirectory(vim.fn.argv(0)) == 1
end

local function listed_files()
	local source = vim.g.dotfiles_nvim_startup_files
	if type(source) ~= "table" then
		return {}
	end

	local files = {}
	local seen = {}
	for _, path in ipairs(source) do
		if type(path) == "string" and path ~= "" then
			local expanded = expand_path(path)
			if not seen[expanded] then
				seen[expanded] = true
				table.insert(files, expanded)
			end
		end
	end
	return files
end

local function file_window()
	for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
		local buf = vim.api.nvim_win_get_buf(win)
		if vim.bo[buf].filetype ~= "neo-tree" then
			return win
		end
	end
	return vim.api.nvim_get_current_win()
end

function M.open()
	if #vim.api.nvim_list_uis() == 0 or vim.o.diff or started_with_stdin() then
		return
	end
	if not M.started_with_directory() then
		return
	end

	local files = listed_files()
	if #files == 0 then
		return
	end

	local missing = {}
	local opened = {}
	for _, path in ipairs(files) do
		if vim.fn.filereadable(path) == 1 then
			local buf = vim.fn.bufadd(path)
			vim.fn.bufload(buf)
			vim.bo[buf].buflisted = true
			table.insert(opened, buf)
		else
			table.insert(missing, path)
		end
	end

	if #missing > 0 then
		vim.notify("Startup files not found:\n" .. table.concat(missing, "\n"), vim.log.levels.WARN)
	end

	if #opened == 0 then
		return
	end

	local win = file_window()
	local current = vim.api.nvim_win_get_buf(win)
	if is_empty_scratch(current) or vim.bo[current].filetype == "neo-tree" then
		vim.api.nvim_win_set_buf(win, opened[1])
		if vim.api.nvim_buf_is_valid(current) and is_empty_scratch(current) then
			pcall(vim.api.nvim_buf_delete, current, { force = true })
		end
	end
end

return M

