-- Merged with nvim-lspconfig's lsp/luau_lsp.lua, which already sets cmd and filetypes.
-- Its root_markers are just { ".git" }, which would resolve the workspace to the whole
-- dotfiles repo and break the relative definitionFiles path below, so .luaurc wins first.
return {
	root_markers = { ".luaurc", ".git" },
	settings = {
		["luau-lsp"] = {
			platform = {
				type = "standard",
			},
			sourcemap = {
				enabled = false,
			},
			types = {
				definitionFiles = { "noctalia.d.luau" },
			},
			ignoreGlobs = { "**/*.d.luau" },
		},
	},
}
