local function blend(hex_a, hex_b, weight_b)
	local function rgb(hex)
		local n = tonumber(hex:sub(2), 16)
		return math.floor(n / 65536) % 256, math.floor(n / 256) % 256, n % 256
	end
	local r1, g1, b1 = rgb(hex_a)
	local r2, g2, b2 = rgb(hex_b)
	local w = 1 - weight_b
	return string.format(
		"#%02x%02x%02x",
		math.floor(r1 * w + r2 * weight_b + 0.5),
		math.floor(g1 * w + g2 * weight_b + 0.5),
		math.floor(b1 * w + b2 * weight_b + 0.5)
	)
end

-- Point TOML captures at dosini groups so both config formats follow the theme alike.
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

-- Give Markdown and plain text visual hierarchy derived from the active base16 palette.
local function prose()
	local ok, base16 = pcall(require, "base16-colorscheme")
	local c = ok and base16.colors
	if not c then
		return
	end

	local muted = blend(c.base03, c.base04, 0.35)
	local hi = function(group, opts)
		vim.api.nvim_set_hl(0, group, opts)
	end

	-- Markdown headings and inline markup
	hi("@markup.heading.1.markdown", { fg = c.base0D, bold = true })
	hi("@markup.heading.2.markdown", { fg = c.base09, bold = true })
	hi("@markup.heading.3.markdown", { fg = c.base08, bold = true })
	hi("@markup.heading.4.markdown", { fg = c.base0A, bold = true })
	hi("@markup.heading.5.markdown", { fg = c.base0F, bold = true })
	hi("@markup.heading.6.markdown", { fg = c.base04, bold = true })
	hi("@markup.strong", { fg = c.base05, bold = true })
	hi("@markup.italic", { fg = c.base0A, italic = true })
	hi("@markup.strikethrough", { fg = c.base03, strikethrough = true })
	hi("@markup.link", { fg = c.base0D })
	hi("@markup.link.label", { fg = c.base0D, underline = true })
	hi("@markup.link.url", { fg = c.base03, underline = true })
	hi("@markup.quote", { fg = muted, italic = true })

	-- render-markdown accents
	hi("RenderMarkdownBullet", { fg = c.base0D })
	hi("RenderMarkdownQuote", { fg = c.base09 })
	hi("RenderMarkdownDash", { fg = c.base02 })
	hi("RenderMarkdownChecked", { fg = c.base03 })
	hi("RenderMarkdownUnchecked", { fg = c.base08 })

	-- Plain-text syntax
	hi("ProseQuote", { fg = c.base0A })
	hi("ProseAside", { fg = muted })
	hi("ProseLabel", { fg = c.base05, bold = true })
	hi("ProseMarker", { fg = c.base0D })
	hi("ProseUrl", { fg = c.base0D, underline = true })
	hi("ProseCode", { fg = c.base09, bg = c.base01 })
	hi("ProseRule", { fg = c.base03 })

	pcall(function()
		require("render-markdown.core.colors").reload()
	end)
end

local function apply()
	toml()
	prose()
end

apply()
local group = vim.api.nvim_create_augroup("custom_highlights", { clear = true })
vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = apply })
vim.api.nvim_create_autocmd("User", { group = group, pattern = "Base16Applied", callback = apply })
