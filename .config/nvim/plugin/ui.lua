local later = require("queue").later
local now = require("queue").now

now(function()
	vim.pack.add({
		"https://github.com/nvim-tree/nvim-web-devicons",
	})
end)

later(function()
	vim.pack.add({
		"https://github.com/lukas-reineke/indent-blankline.nvim",
		"https://github.com/nvim-mini/mini.clue",
		"https://github.com/mrjones2014/smart-splits.nvim",
	})

	require("ibl").setup({
		indent = {
			char = "│",
			tab_char = "│",
		},
		scope = {
			enabled = true,
			show_start = false,
			show_end = false,
		},
	})

	local miniclue = require("mini.clue")
	miniclue.setup({
		triggers = {
			{ mode = { "n", "x" }, keys = "<Leader>" },
			{ mode = "n", keys = "[" },
			{ mode = "n", keys = "]" },
			{ mode = "i", keys = "<C-x>" },
			{ mode = { "n", "x" }, keys = "g" },
			{ mode = { "n", "x" }, keys = "'" },
			{ mode = { "n", "x" }, keys = "`" },
			{ mode = { "n", "x" }, keys = '"' },
			{ mode = { "i", "c" }, keys = "<C-r>" },
			{ mode = "n", keys = "<C-w>" },
			{ mode = { "n", "x" }, keys = "z" },
		},
		clues = {
			miniclue.gen_clues.square_brackets(),
			miniclue.gen_clues.builtin_completion(),
			miniclue.gen_clues.g(),
			miniclue.gen_clues.marks(),
			miniclue.gen_clues.registers(),
			miniclue.gen_clues.windows(),
			miniclue.gen_clues.z(),
		},
	})
	local smart_splits = require("smart-splits")
	smart_splits.setup({})

	local keymap = Jili.keymap
	keymap("n", "<M-h>", smart_splits.resize_left, "Resize left")
	keymap("n", "<M-j>", smart_splits.resize_down, "Resize down")
	keymap("n", "<M-k>", smart_splits.resize_up, "Resize up")
	keymap("n", "<M-l>", smart_splits.resize_right, "Resize right")

	keymap("n", "<C-h>", smart_splits.move_cursor_left, "Go window left")
	keymap("n", "<C-j>", smart_splits.move_cursor_down, "Go window down")
	keymap("n", "<C-k>", smart_splits.move_cursor_up, "Go window up")
	keymap("n", "<C-l>", smart_splits.move_cursor_right, "Go window right")
end)
