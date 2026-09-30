local later = require("queue").later

later(function()
	vim.pack.add({
		"https://github.com/supermaven-inc/supermaven-nvim",
	})

	local supermaven = require("supermaven-nvim")
	supermaven.setup({
		keymaps = {
			accept_suggestion = "<C-f>",
			accept_word = "<A-w>",
			clear_suggestion = "<A-c>",
		},
		disable_inline_completion = false,
		ignore_filetypes = {
			"c",
			"markdown",
			"zig",
			"rust",
		},
	})
end)
