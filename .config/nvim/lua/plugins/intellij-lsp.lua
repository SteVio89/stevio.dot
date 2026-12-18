vim.pack.add({
	{ src = "https://github.com/JetBrains/intellij-lsp.nvim", name = "intellij-lsp" },
})

require("intellij-lsp").setup({
	-- keep catppuccin instead of the plugin's bundled colorscheme
	colorscheme = false,
})
