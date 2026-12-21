--[[
 * Mirrors the vim setup in ~/.config/vim: one file per vim file, loaded in
 * the same order as vimrc, so a change to one is easy to copy to the other.
--]]
require("config.options")
require("config.plugins")
require("config.keybindings")
require("config.colours")
require("config.vimtex")
require("config.fzf")
require("config.pandoc")
