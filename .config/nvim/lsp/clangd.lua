---@type vim.lsp.Config
return {
	cmd = {
		"clangd",
		"--clang-tidy",
		"--header-insertion=iwyu",
		"--completion-style=detailed",
		"--function-arg-placeholders=false",
	},
	filetypes = { "c", "cpp" },
	root_markers = { ".clangd" },
}
