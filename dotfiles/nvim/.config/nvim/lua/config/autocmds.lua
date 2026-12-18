-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Format Lua files with stylua on save
vim.api.nvim_create_autocmd("BufWritePost", {
	pattern = "*.lua",
	group = vim.api.nvim_create_augroup("stylua_format", { clear = true }),
	callback = function()
		local file = vim.api.nvim_buf_get_name(0)
		vim.fn.system({
			"/etc/profiles/per-user/tristan/bin/stylua",
			file,
		})
		vim.cmd("checktime")
	end,
})

-- Patch markdownlint-cli2's cwd to follow the buffer's own directory,
-- since nvim-lint defaults to Neovim's global cwd (wrong when opening
-- files via a picker/recents list from a different directory).
-- Done via autocmd instead of a plugin opts/config override because
-- overriding markdownlint-cli2 through opts.linters is a known upstream
-- nvim-lint bug (crashes with "Invalid 'args'").
vim.api.nvim_create_autocmd("FileType", {
	pattern = "markdown",
	group = vim.api.nvim_create_augroup(
		"markdownlint_cwd_patch",
		{ clear = true }
	),
	callback = function()
		local ok, lint = pcall(require, "lint")
		if ok and lint.linters["markdownlint-cli2"] then
			lint.linters["markdownlint-cli2"].cwd =
				vim.fn.expand("%:p:h")
		end
	end,
})
