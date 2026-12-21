--[[
 * Filetype detection, syntax, commenting (gc) and swap files kept in
 * ~/.local/state are nvim defaults, so vim's lines for them are not needed.
--]]
local tab_width = 8

vim.opt.background = "dark"
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.shiftwidth = tab_width
vim.opt.softtabstop = tab_width
vim.opt.tabstop = tab_width
vim.opt.smartindent = true
vim.opt.clipboard = "unnamedplus"
