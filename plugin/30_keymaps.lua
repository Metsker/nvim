local set = vim.keymap.set
local miniclue = require("mini.clue")

miniclue.setup({
	triggers = {
		{ mode = { "n", "x" }, keys = "<Leader>" },
		{ mode = { "n", "x" }, keys = "[" },
		{ mode = { "n", "x" }, keys = "]" },
		{ mode = { "n", "x" }, keys = "g" },
		{ mode = { "n", "x" }, keys = "'" },
		{ mode = { "n", "x" }, keys = "`" },
		{ mode = { "n", "x" }, keys = '"' },
		{ mode = { "i", "c" }, keys = "<C-r>" },
		{ mode = "n", keys = "<C-w>" },
		{ mode = { "n", "x" }, keys = "s" },
		{ mode = { "n", "x" }, keys = "z" },
		{ mode = { "n", "x" }, keys = "m" },
	},
	clues = {
		miniclue.gen_clues.g(),
		miniclue.gen_clues.marks(),
		miniclue.gen_clues.registers(),
		miniclue.gen_clues.square_brackets(),
		miniclue.gen_clues.windows({ submode_resize = true }),
		miniclue.gen_clues.z(),
		{ mode = "n", keys = "<Leader>f", desc = "+Find" },
		{ mode = { "n", "x" }, keys = "<Leader>l", desc = "+LSP" },
		{ mode = { "n" }, keys = "<Leader>e", desc = "+Edit/Explore" },
		{ mode = { "n" }, keys = "<Leader>r", desc = "+Run" },
		{ mode = { "n" }, keys = "<Leader>t", desc = "+Tabs" },
	},
	window = {
		delay = 500,
		config = {
			border = "single",
			width = "40",
		},
	},
})

-- Files
set("n", "<C-s>", ":w<CR>")
local picker = require("snacks").picker
set("n", "<leader><leader>", function() picker.smart() end, { desc = "Smart picker" })
set("n", "<leader>ff", function() picker.files() end, { desc = "Find files" })
set("n", "<leader>fg", function() picker.grep() end, { desc = "Live grep" })
set("n", "<leader>fb", function() picker.buffers() end, { desc = "Buffers" })
set("n", "<leader>fd", function() picker.pickers() end, { desc = "All pickers" })
set("n", "<leader>?", function() picker.keymaps() end, { desc = "Keymaps" })

-- Unbinds
set("", "<C- >", function() end)
set("", " ", function() end)

-- Move by display lines (wrapped lines act as separate lines), but keep
-- count-prefixed motions (e.g. 5j) on real lines so relative jumps still work.
set({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, desc = "Down (display line)" })
set({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, desc = "Up (display line)" })

set("n", "<Leader>h", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })
set({ "n", "x", "o" }, "mi", function()
	require("flash").treesitter({
		actions = {
			["<Tab>"] = "next",
			["<S-Tab>"] = "prev",
		},
	})
end, { desc = "Treesitter incremental selection" })

set("x", "/", "<Esc>/\\%V")
set("x", "ms", [[:l/\%V]], { desc = "Replace inside selection" })

set("n", "<leader>la", "<Cmd>lua vim.lsp.buf.code_action()<CR>", { desc = "Actions" })
set("n", "<leader>ld", "<Cmd>lua vim.diagnostic.open_float()<CR>", { desc = "Diagnostic popup" })
set({ "n", "x" }, "<leader>lf", '<Cmd>lua require("conform").format()<CR>', { desc = "Format" })
set("n", "<leader>li", "<Cmd>lua vim.lsp.buf.implementation()<CR>", { desc = "Implementation" })
set("n", "<leader>lh", "<Cmd>lua vim.lsp.buf.hover()<CR>", { desc = "Hover" })
set("n", "<leader>ll", "<Cmd>lua vim.lsp.codelens.run()<CR>", { desc = "Lens" })
set("n", "<leader>lr", "<Cmd>lua vim.lsp.buf.rename()<CR>", { desc = "Rename" })
set("n", "<leader>lR", "<Cmd>lua vim.lsp.buf.references()<CR>", { desc = "References" })
set("n", "<leader>ls", "<Cmd>lua vim.lsp.buf.definition()<CR>", { desc = "Source definition" })
set("n", "<leader>lt", "<Cmd>lua vim.lsp.buf.type_definition()<CR>", { desc = "Type definition" })

set("n", "<leader>a", "<C-6>", { desc = "Go to last file" }) -- test

set("n", "[p", '<Cmd>exe "iput! " . v:register<CR>', { desc = "Paste Above" })
set("n", "]p", '<Cmd>exe "iput "  . v:register<CR>', { desc = "Paste Below" })

local edit_plugin_file = function(filename)
	return string.format("<Cmd>edit %s/plugin/%s<CR>", vim.fn.stdpath("config"), filename)
end
local explore_quickfix = function()
	vim.cmd(vim.fn.getqflist({ winid = true }).winid ~= 0 and "cclose" or "copen")
end
local explore_locations = function()
	vim.cmd(vim.fn.getloclist(0, { winid = true }).winid ~= 0 and "lclose" or "lopen")
end

set("n", "<Leader>ef", function()
	local path = vim.api.nvim_buf_get_name(0)
	require("mini.files").open(path ~= "" and path or nil, true)
end, { desc = "Explore files" })
set("n", "<Leader>ei", "<Cmd>edit $MYVIMRC<CR>", { desc = "init.lua" })
set("n", "<Leader>eo", edit_plugin_file("10_options.lua"), { desc = "Options config" })
set("n", "<Leader>ep", edit_plugin_file("20_plugins.lua"), { desc = "Plugins config" })
set("n", "<Leader>ek", edit_plugin_file("30_keymaps.lua"), { desc = "Keymaps config" })
set("n", "<Leader>eq", explore_quickfix, { desc = "Quickfix list" })
set("n", "<Leader>eQ", explore_locations, { desc = "Location list" })

vim.keymap.set("t", "<Esc>", "<C-\\><C-n>", { noremap = true, silent = true })
-- vim.keymap.del("n", "C-i", { silent = true }) Tab is sending C-i

vim.api.nvim_set_keymap("n", "<leader>tn", ":tabnew<CR>", { desc = "Create new tab", noremap = true, silent = true })
vim.api.nvim_set_keymap(
	"n",
	"<leader>tq",
	":tabclose<CR>",
	{ desc = "Close current tab", noremap = true, silent = true }
)

vim.api.nvim_set_keymap("n", "<leader>tl", ":tabnext<CR>", { desc = "Select next tab" })
vim.api.nvim_set_keymap("n", "<leader>th", ":tabprevious<CR>", { desc = "Select previous tab" })

-- Built-in and vimscript maps predate langmapper's keymap wrapper, so mirror them once everything has loaded.
vim.api.nvim_create_autocmd("VimEnter", {
	once = true,
	callback = function()
		require("langmapper").automapping({ global = true, buffer = false })
	end,
})
