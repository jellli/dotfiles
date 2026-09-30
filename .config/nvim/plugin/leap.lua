local later = require("queue").later

vim.g.qs_highlight_on_keys = { "f", "F", "t", "T" }
later(function()
	vim.pack.add({
		"https://codeberg.org/andyg/leap.nvim",
		"https://github.com/unblevable/quick-scope",
	})
	local keymap = Jili.keymap
	keymap({ "n", "x", "o" }, "s", "<Plug>(leap)", "Leap: jump to 2 chars")
	keymap({ "x", "o" }, "R", function()
		require("leap.treesitter").select({
			opts = require("leap.user").with_traversal_keys("R", "r"),
		})
	end, "Leap: treesitter nodes")
	keymap({ "n", "o" }, "gs", "<Plug>(leap-visit)", "Leap: visit match")
	keymap({ "n", "o" }, "gS", "<Plug>(leap-visit-linewise)", "Leap: visit linewise")
	-- Mnemonic: "remote (text object)".
	keymap({ "x", "o" }, "ar", "<Plug>(leap-visit-text-object)", "Leap remote object")
	keymap({ "x", "o" }, "ir", "<Plug>(leap-visit-inner-text-object)", "Leap remote object (inner)")
	keymap({ "o" }, "rr", "<Plug>(leap-visit-line)", "Leap remote line")
end)
