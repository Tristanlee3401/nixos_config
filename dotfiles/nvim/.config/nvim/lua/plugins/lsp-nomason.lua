return {
	"neovim/nvim-lspconfig",
	opts = {
		servers = {
			nil_ls = {
				mason = false,
				cmd = {
					"/etc/profiles/per-user/tristan/bin/nil",
				},
			},
			marksman = {
				mason = false,
				cmd = {
					"/etc/profiles/per-user/tristan/bin/marksman",
					"server",
				},
			},
			lua_ls = {
				mason = false,
				cmd = {
                                        "/etc/profiles/per-user/tristan/bin/lua-language-server"
				},
			},
		},
	},
}
