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
		{ mode = { "n", "x" }, keys = "<Leader>n", desc = "+Notes" },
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
set("n", "<leader><leader>", function()
	picker.smart()
end, { desc = "Smart picker" })
set("n", "<leader>ff", function()
	picker.files()
end, { desc = "Find files" })
set("n", "<leader>fg", function()
	picker.grep()
end, { desc = "Live grep" })
set("n", "<leader>fb", function()
	picker.buffers()
end, { desc = "Buffers" })
set("n", "<leader>fd", function()
	picker.pickers()
end, { desc = "All pickers" })
set("n", "<leader>?", function()
	picker.keymaps()
end, { desc = "Keymaps" })

-- Unbinds
set("", "<C- >", function() end)
set("", " ", function() end)

-- Move by display lines (wrapped lines act as separate lines), but keep
-- count-prefixed motions (e.g. 5j) on real lines so relative jumps still work.
set({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, desc = "Down (display line)" })
set({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, desc = "Up (display line)" })

set("n", "<Leader>h", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })
set("n", "<Leader>z", function()
	require("snacks").zen()
end, { desc = "Reading mode (zen)" })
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
	if path ~= "" and not vim.uv.fs_stat(path) then
		local dir = vim.fs.dirname(path)
		path = vim.uv.fs_stat(dir) and dir or ""
	end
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

-- Notes (zk + sync)
set("n", "<Leader>nn", function()
	vim.ui.input({ prompt = "Note title: " }, function(title)
		if title and title ~= "" then
			require("zk.commands").get("ZkNew")({ title = title })
		end
	end)
end, { desc = "New note" })
set("n", "<Leader>nd", function()
	require("zk.commands").get("ZkNew")({ dir = vim.env.ZK_JOURNAL_DIR or "Journal", group = "daily" })
end, { desc = "Daily note" })
set("n", "<Leader>nf", "<Cmd>ZkNotes { sort = { 'modified' } }<CR>", { desc = "Find notes" })
set("n", "<Leader>ng", function()
	picker.grep({ cwd = vim.env.ZK_NOTEBOOK_DIR or vim.fn.expand("~/notes") })
end, { desc = "Grep notes" })
local function toggle_task_line(line)
	local indent, state, rest = line:match("^(%s*)%- %[(.)%]( .*)$")
	if not indent then
		indent, state = line:match("^(%s*)%- %[(.)%]$")
		rest = ""
	end
	if indent then
		local next_state = state == " " and "x" or " "
		return indent .. "- [" .. next_state .. "]" .. rest
	end
	local bullet_indent, bullet_rest = line:match("^(%s*)%- (.*)$")
	if bullet_indent then
		return bullet_indent .. "- [ ] " .. bullet_rest
	end
	local lead, body = line:match("^(%s*)(.*)$")
	return lead .. "- [ ] " .. body
end

local function toggle_task(motion_type)
	if motion_type == nil then
		vim.o.operatorfunc = toggle_task
		return vim.fn.mode():match("[vV\22]") and "g@" or "g@_"
	end

	local start_row = vim.fn.line("'[")
	local end_row = vim.fn.line("']")
	local lines = vim.api.nvim_buf_get_lines(0, start_row - 1, end_row, false)
	for i, line in ipairs(lines) do
		lines[i] = toggle_task_line(line)
	end
	vim.api.nvim_buf_set_lines(0, start_row - 1, end_row, false, lines)
end

set({ "n", "x" }, "<Leader>nt", toggle_task, { expr = true, desc = "Toggle task" })
set("n", "<Leader>nT", "<Cmd>ZkTags<CR>", { desc = "Find by tags" })
set("n", "<Leader>nb", "<Cmd>ZkBacklinks<CR>", { desc = "Backlinks" })
set("n", "<Leader>nl", "<Cmd>ZkLinks<CR>", { desc = "Links" })
set("n", "<Leader>ni", "<Cmd>ZkInsertLink<CR>", { desc = "Insert link" })
set("x", "<Leader>ni", ":'<,'>ZkInsertLinkAtSelection<CR>", { desc = "Insert link at selection" })
set("n", "<Leader>np", "<Cmd>PasteImage<CR>", { desc = "Paste image" })
local last_notes_sync = 0
local function sync_notes(silent)
	if not silent then
		vim.notify("Syncing notes...", vim.log.levels.INFO)
	end
	last_notes_sync = os.time()
	vim.system({ "notes-sync" }, { text = true }, function(res)
		vim.schedule(function()
			if res.code == 0 then
				vim.cmd("checktime")
				if not silent then
					vim.notify("Notes synced", vim.log.levels.INFO)
				end
			elseif not silent then
				vim.notify("Notes sync failed:\n" .. (res.stderr or ""), vim.log.levels.ERROR)
			end
		end)
	end)
end

set("n", "<Leader>ns", function()
	sync_notes(false)
end, { desc = "Sync notes" })

-- Pull remote edits quietly when opening a note (throttled to once per minute).
vim.api.nvim_create_autocmd("BufEnter", {
	group = vim.api.nvim_create_augroup("notes_auto_pull", { clear = true }),
	pattern = (vim.env.ZK_NOTEBOOK_DIR or vim.fn.expand("~/notes")) .. "/**/*.md",
	callback = function()
		if os.time() - last_notes_sync > 60 and vim.fn.executable("notes-sync") == 1 then
			sync_notes(true)
		end
	end,
})
