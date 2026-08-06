-- Merged with nvim-lspconfig's lsp/lua_ls.lua, which already sets cmd/filetypes/root_markers.
return {
	settings = {
		Lua = {
			runtime = {
				version = "LuaJIT",
			},
			workspace = {
				library = { vim.env.VIMRUNTIME },
			},
			telemetry = {
				enable = false,
			},
		},
	},
}
