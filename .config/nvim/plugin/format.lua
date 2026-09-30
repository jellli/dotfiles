local later = require("queue").later

later(function()
	vim.pack.add({
		"https://github.com/stevearc/conform.nvim",
	})
	require("conform").setup({
		format_on_save = {
			timeout_ms = 500,
			lsp_fallback = true,
		},
		default_format_opts = {
			lsp_format = "fallback",
		},
		formatters_by_ft = {
			c = { name = "clangd", timeout_ms = 500, lsp_format = "prefer" },
			lua = { "stylua" },
			typescript = { "prettier" },
			typescriptreact = { "prettier" },
			javascript = { "prettier" },
			javascriptreact = { "prettier" },
			html = { "prettier" },
			css = { "prettier" },
			scss = { "prettier" },
			less = { "prettier" },
		},
	})

	Jili.keymap("n", "<leader>fm", require("conform").format, "Format buffer")
end)
