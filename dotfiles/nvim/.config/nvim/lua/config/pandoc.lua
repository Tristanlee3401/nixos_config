--[[
 * Compile markdown and text to PDF with pandoc on every write, once turned
 * on with <localleader>ll, and show it in one zathura window per buffer.
--]]
local job_running = -1

local function zathura_running()
	local job = vim.b.zathura
	if not job then
		return false
	end
	return vim.fn.jobwait({ job }, 0)[1] == job_running
end

local function build()
	local source = vim.fn.expand("%:p")
	local pdf = vim.fn.expand("%:p:r") .. ".pdf"
	local result = vim.system({
		"pandoc", "-f", "markdown-smart", source,
		"-o", pdf, "--pdf-engine=xelatex"
	}):wait()

	if result.code ~= 0 then
		vim.api.nvim_echo({ { result.stderr } }, true, {})
		return
	end
	if zathura_running() then
		return
	end
	vim.b.zathura = vim.fn.jobstart({ "zathura", pdf })
end

local function turn_on()
	vim.b.pandoc_auto = true
	vim.cmd.write()
end

local function turn_off()
	vim.b.pandoc_auto = false
end

local group = vim.api.nvim_create_augroup("pandoc", { clear = true })

vim.api.nvim_create_autocmd("FileType", {
	group = group,
	pattern = { "markdown", "text" },
	callback = function()
		vim.keymap.set("n", "<localleader>ll", turn_on, { buffer = true })
		vim.keymap.set("n", "<localleader>lk", turn_off, { buffer = true })
	end
})

vim.api.nvim_create_autocmd("BufWritePost", {
	group = group,
	pattern = { "*.md", "*.txt" },
	callback = function()
		if vim.b.pandoc_auto then
			build()
		end
	end
})
