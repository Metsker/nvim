-- TOML puts keys, headers, "=" and brackets on two highlight groups, so a config file
-- reads as one flat color. Pull them apart, taking the colors from the active base16
-- palette so a regenerated theme keeps them in step.
local ok, base16 = pcall(require, "base16-colorscheme")
if not ok then
	return
end

local function toml()
	local c = base16.colors
	if not c then
		return
	end
	local set = vim.api.nvim_set_hl
	set(0, "@type.toml", { fg = c.base08, bold = true })
	set(0, "@punctuation.special.toml", { fg = c.base08 })
	set(0, "@property.toml", { fg = c.base0D })
	set(0, "@string.toml", { fg = c.base0A })
	set(0, "@operator.toml", { fg = c.base03 })
	set(0, "@punctuation.bracket.toml", { fg = c.base03 })
	set(0, "@punctuation.delimiter.toml", { fg = c.base03 })
end

-- base16 fires no ColorScheme event, and matugen re-runs its setup on SIGUSR1, so hook the
-- setup itself; the autocmd is only there for a plain :colorscheme.
if not base16._toml_wrapped then
	base16._toml_wrapped = true
	local orig = base16.setup
	base16.setup = function(...)
		orig(...)
		toml()
	end
end

toml()
vim.api.nvim_create_autocmd("ColorScheme", {
	group = vim.api.nvim_create_augroup("toml_highlights", { clear = true }),
	callback = toml,
})
