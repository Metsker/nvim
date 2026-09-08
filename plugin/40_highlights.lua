-- TOML's own queries leave keys, headers and punctuation on two groups, so a config file
-- reads as one flat color. Point the captures at the groups the dosini syntax already uses
-- for mango's .conf files - Type for a key, String for a value, Special for a section
-- header - so both file types look alike and follow the colorscheme on their own.
local function toml()
	local function link(group, target)
		vim.api.nvim_set_hl(0, group, { link = target })
	end
	link("@property.toml", "Type")
	link("@string.toml", "String")
	link("@type.toml", "Special")
	link("@punctuation.special.toml", "Special")
	link("@punctuation.delimiter.toml", "Delimiter")
end

toml()
vim.api.nvim_create_autocmd("ColorScheme", {
	group = vim.api.nvim_create_augroup("toml_highlights", { clear = true }),
	callback = toml,
})
