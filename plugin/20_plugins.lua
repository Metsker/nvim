local add = vim.pack.add

local function gh(str)
	return "https://github.com/" .. str
end
add({
	gh("neovim/nvim-lspconfig"),
	gh("stevearc/conform.nvim"),
	gh("nvim-treesitter/nvim-treesitter"),
	gh("nvim-treesitter/nvim-treesitter-textobjects"),
	gh("rafamadriz/friendly-snippets"),
	{
		src = gh("saghen/blink.cmp.git"),
		version = "v1.10.2",
	},
	gh("nvim-lualine/lualine.nvim"),
	gh("windwp/nvim-autopairs"),
	gh("karb94/neoscroll.nvim"),

	gh("folke/snacks.nvim"),

	gh("nvim-mini/mini.icons"),
	gh("nvim-mini/mini.files"),
	gh("nvim-mini/mini.operators"),
	gh("nvim-mini/mini.surround"),
	gh("nvim-mini/mini.move"),
	gh("nvim-mini/mini.ai"),
	gh("nvim-mini/mini.clue"),
	gh("nvim-mini/mini.jump"),

	gh("lewis6991/gitsigns.nvim"),
	gh("zk-org/zk-nvim"),
	gh("MeanderingProgrammer/render-markdown.nvim"),
	gh("HakonHarnes/img-clip.nvim"),
})

local ts_parsers = {
	-- languages
	"rust",
	"python",
	"go",
	"lua",
	"gdscript",
	"javascript",
	"typescript",
	"tsx",
	"svelte",
	"c",
	"cpp",
	"nix",
	-- config / dotfile formats
	"bash",
	"json",
	"toml",
	"yaml",
	"css",
	"html",
	"markdown",
	"markdown_inline",
}
require("nvim-treesitter").install(ts_parsers)

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("ts_start", { clear = true }),
	callback = function(ev)
		if not vim.treesitter.highlighter.active[ev.buf] then
			pcall(vim.treesitter.start, ev.buf)
		end
	end,
})

require("nvim-autopairs").setup()
require("lualine").setup({
	options = {
		globalstatus = true,
		section_separators = "",
		component_separators = "",
	},
	sections = {
		lualine_b = { { "filename", path = 1 } },
		lualine_c = {},
		lualine_x = { "progress" },
		lualine_y = { "branch", "diff", "diagnostics" },
		lualine_z = { "lsp_status" },
	},
})

require("gitsigns").setup()

require("neoscroll").setup({
	duration_multiplier = 0.5,
})
require("snacks").setup({
	statuscolumn = { enabled = true },
	indent = { enabled = true },
	quickfile = { enabled = true },
	image = {
		enabled = true,
		doc = {
			inline = false,
			float = true,
		},
		convert = {
			magick = {
				-- Normalize DPI so JPEGs with bogus density metadata don't shrink to 1 cell.
				default = { "{src}[0]", "-scale", "1920x1080>", "-units", "PixelsPerInch", "-density", "96" },
			},
		},
	},
	picker = {
		enabled = true,
		win = {
			input = {
				keys = {
					-- single <Esc> closes the picker instead of dropping to normal mode first
					["<Esc>"] = { "close", mode = { "n", "i" } },
				},
			},
		},
	},
})

require("mini.icons").setup()

local show_dotfiles = false
local filter_dotfiles = function(fs_entry)
	return show_dotfiles or not vim.startswith(fs_entry.name, ".")
end

require("mini.files").setup({
	content = {
		filter = filter_dotfiles,
	},
	windows = {
		preview = true,
		width_focus = 30,
		width_preview = 50,
	},
	options = {
		use_as_default_explorer = true,
		permanent_delete = true,
	},
	mappings = {
		go_in_plus = "l",
		close = "<Esc>",
	},
})

vim.api.nvim_create_autocmd("User", {
	pattern = "MiniFilesBufferCreate",
	callback = function(args)
		local MiniFiles = require("mini.files")
		local buf = args.data.buf_id
		vim.keymap.set("n", "<CR>", function()
			MiniFiles.go_in({ close_on_file = true })
		end, { buf = buf })
		vim.keymap.set("n", "q", function()
			MiniFiles.close()
		end, { buf = buf })
		vim.keymap.set("n", "g.", function()
			show_dotfiles = not show_dotfiles
			MiniFiles.refresh({ content = { filter = filter_dotfiles } })
		end, { buf = buf, desc = "Toggle hidden files" })

		vim.keymap.set("n", "j", function() local last = vim.fn.line("$")
			vim.cmd(vim.fn.line(".") == last and "normal! gg" or "normal! j")
		end, { buf = buf })
		vim.keymap.set("n", "k", function()
			vim.cmd(vim.fn.line(".") == 1 and "normal! G" or "normal! k")
		end, { buf = buf })
	end,
})

vim.api.nvim_create_autocmd("User", {
	pattern = "MiniFilesActionDelete",
	callback = function(args)
		local deleted = vim.fs.normalize(args.data.from)
		require("snacks").bufdelete.delete({
			force = true,
			wipe = true,
			filter = function(buf)
				local name = vim.fs.normalize(vim.api.nvim_buf_get_name(buf))
				return name == deleted or vim.startswith(name, deleted .. "/")
			end,
		})
	end,
})

local minifiles_img = {}
vim.api.nvim_create_autocmd("User", {
	pattern = "MiniFilesWindowUpdate",
	callback = function(args)
		local buf, win = args.data.buf_id, args.data.win_id
		local path = vim.api.nvim_buf_get_name(buf):match("^minifiles://%d+/(.+)$")
		local stat = path and vim.uv.fs_stat(path)
		if not (stat and stat.type == "file" and stat.size > 0 and Snacks.image.supports_file(path)) then
			return
		end
		local max_h = math.max(1, vim.o.lines - 4)
		local existing = minifiles_img[buf]
		if existing then
			if existing ~= true then
				local loc = existing._state and existing._state.loc
				if loc then
					vim.api.nvim_win_set_height(win, math.min(loc.height, max_h))
				end
				existing:show()
			end
			return
		end
		minifiles_img[buf] = true
		Snacks.image.terminal.detect(function()
			if not (vim.api.nvim_buf_is_valid(buf) and Snacks.image.supports(path)) then
				minifiles_img[buf] = nil
				return
			end
			vim.bo[buf].modifiable = true
			vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "" })
			vim.bo[buf].modifiable = false
			minifiles_img[buf] = Snacks.image.placement.new(buf, path, {
				conceal = true,
				auto_resize = true,
				on_update_pre = function(pl)
					pl.opts.height = math.max(1, vim.o.lines - 4)
				end,
				on_update = function(pl)
					local loc = pl._state and pl._state.loc
					if not loc then
						return
					end
					local h = math.min(loc.height, math.max(1, vim.o.lines - 4))
					for _, w in ipairs(pl:wins()) do
						if vim.api.nvim_win_is_valid(w) and vim.api.nvim_win_get_height(w) ~= h then
							vim.api.nvim_win_set_height(w, h)
						end
					end
				end,
			})
		end)
	end,
})
vim.api.nvim_create_autocmd("User", {
	pattern = "MiniFilesExplorerClose",
	callback = function()
		minifiles_img = {}
	end,
})

require("mini.operators").setup()
require("mini.surround").setup()
require("mini.move").setup()
require("mini.jump").setup()
require("mini.ai").setup({
	custom_textobjects = {
		B = function()
			local from = { line = 1, col = 1 }
			local to = {
				line = vim.fn.line("$"),
				col = math.max(vim.fn.getline("$"):len(), 1),
			}
			return { from = from, to = to }
		end,
	},
})

require("blink.cmp").setup({
	keymap = { preset = "enter", ["<Tab>"] = { "accept", "fallback" } },
	cmdline = {
		keymap = {
			preset = "inherit",
			["<Tab>"] = { "accept" },
			["<CR>"] = { "accept_and_enter", "fallback" },
		},
		completion = {
			menu = { auto_show = true },
		},
	},
	completion = {
		documentation = {
			auto_show = true,
		},
	},
	sources = {
		providers = {
			cmdline = {
				min_keyword_length = function(ctx)
					if ctx.mode == "cmdline" and string.find(ctx.line, " ") == nil then
						return 3
					end
					return 0
				end,
			},
		},
	},
})

require("conform").setup({
	default_format_opts = {
		lsp_format = "fallback",
	},
	-- format_on_save = {},
	formatters_by_ft = {
		lua = { "stylua" },
		nix = { "nixpkgs_fmt" },
	},
})

require("render-markdown").setup({})

require("zk").setup({
	picker = "snacks_filename",
	lsp = {
		config = {
			name = "zk",
			cmd = { "zk", "lsp" },
			filetypes = { "markdown" },
		},
		auto_attach = {
			enabled = true,
		},
	},
})

require("img-clip").setup({
	default = {
		prompt_for_file_name = false,
	},
	dirs = {
		[vim.env.ZK_NOTEBOOK_DIR] = {
			dir_path = "attachments",
			relative_to_current_file = true,
			template = "![[$FILE_PATH]]",
			url_encode_path = false,
			insert_mode_after_paste = false,
			copy_images = true,
			download_images = true,
		},
	},
})
