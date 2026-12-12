return {
	"MeanderingProgrammer/render-markdown.nvim",
	dependencies = {
		"nvim-treesitter/nvim-treesitter",
		"nvim-mini/mini.nvim",
	},
	opts = {},
	keys = {
		{
			"<leader>mt",
			"<cmd>RenderMarkdown buf_toggle<cr>",
			desc = "Toggle Markdown rendering",
		},
	},
}
