-- Merged with nvim-lspconfig's lsp/nixd.lua, which already sets cmd/filetypes/root_markers.
local dotfiles = vim.fn.expand("~/dotfiles")
local settings = {
	nixpkgs = {
		expr = "import <nixpkgs> { }",
	},
	formatting = {
		command = { "nixfmt", "-" },
	},
}

if vim.uv.fs_stat(dotfiles .. "/flake.nix") then
	local flake = ('(builtins.getFlake "%s")'):format(dotfiles)
	local host = vim.uv.os_gethostname() or "pc"
	local nixos = ('(%s.nixosConfigurations.%s or (builtins.head (builtins.attrValues %s.nixosConfigurations)))'):format(
		flake,
		host,
		flake
	)
	settings.nixpkgs.expr = ("import %s.inputs.nixpkgs { }"):format(flake)
	settings.options = {
		nixos = {
			expr = nixos .. ".options",
		},
		home_manager = {
			expr = nixos .. ".options.home-manager.users.type.getSubOptions []",
		},
	}
end

return {
	settings = {
		nixd = settings,
	},
}
