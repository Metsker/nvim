local base = require("zk.pickers.snacks_picker")
local snacks_picker = require("snacks.picker")

local M = {}

M.note_picker_list_api_selection = { "path", "absPath", "filenameStem" }
M.show_tag_picker = base.show_tag_picker

M.show_note_picker = function(notes, opts, cb)
	opts = opts or {}
	local items = vim.tbl_map(function(note)
		local name = note.filenameStem or vim.fn.fnamemodify(note.path, ":t:r")
		local dir = vim.fn.fnamemodify(note.path, ":h"):gsub("^brain/?", "")
		return {
			text = dir ~= "" and (name .. "  " .. dir) or name,
			name = name,
			dir = dir,
			file = note.absPath,
			value = note,
		}
	end, notes)

	local picker_opts = vim.tbl_deep_extend("force", {
		items = items,
		format = function(item)
			local ret = { { item.name } }
			if item.dir ~= "" then
				ret[#ret + 1] = { "  " .. item.dir, "SnacksPickerDir" }
			end
			return ret
		end,
		sort = { fields = { "score:desc", "idx" } },
		confirm = function(picker, item)
			picker:close()
			if not opts.multi_select then
				cb(item.value)
			else
				cb(vim.tbl_map(function(i)
					return i.value
				end, picker:selected({ fallback = true })))
			end
		end,
	}, opts.snacks_picker or {})

	snacks_picker.pick(opts.title, picker_opts)
end

return M
