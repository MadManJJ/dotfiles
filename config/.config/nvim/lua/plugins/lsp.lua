return {
	{
		"stevearc/conform.nvim",
		event = { "BufWritePre" },
		opts = {
			formatters_by_ft = {
				-- Use Prettier for TypeScript/JavaScript (prefer prettier, fallback to prettierd)
				javascript = { "prettier", "prettierd", stop_after_first = true },
				typescript = { "prettier", "prettierd", stop_after_first = true },
				javascriptreact = { "prettier", "prettierd", stop_after_first = true },
				typescriptreact = { "prettier", "prettierd", stop_after_first = true },
				html = { "prettier", "prettierd", stop_after_first = true },
				css = { "prettier", "prettierd", stop_after_first = true },
				json = { "prettier", "prettierd", stop_after_first = true },
				-- Let the LSP (gopls) handle Go formatting for maximum speed
				-- go = {}, -- explicitly empty to ensure gopls handles it
				-- Stylua for Lua files
				lua = { "stylua" },
				c = { "clang-format" },
				cpp = { "clang-format" },
				rust = { "rustfmt" },
				terraform = { "terraform_fmt" },
			},
			format_on_save = {
				timeout_ms = 500,
				lsp_format = "fallback", -- Use LSP (like gopls) if no Conform formatter is defined
			},
		},
	},

	{
		"neovim/nvim-lspconfig",
		dependencies = { "hrsh7th/cmp-nvim-lsp" },
		config = function()
			local capabilities = require("cmp_nvim_lsp").default_capabilities()

			-- Keep your speed optimization
			capabilities.workspace = vim.tbl_deep_extend("force", capabilities.workspace or {}, {
				didChangeWatchedFiles = { dynamicRegistration = false },
			})

			vim.lsp.config("*", { capabilities = capabilities })

			vim.lsp.config("gopls", {
				settings = {
					gopls = {
						gofumpt = true,
						analyses = { unusedparams = true, shadow = true },
					},
				},
			})

			vim.lsp.config("rust_analyzer", {
				capabilities = capabilities,
				settings = {
					["rust-analyzer"] = {
						check = {
							command = "clippy",
						},
						cargo = { allFeatures = true },
					},
				},
			})

			vim.lsp.config("lua_ls", {
				settings = {
					Lua = {
						runtime = { version = "LuaJIT" }, -- Neovim uses LuaJIT
						diagnostics = {
							globals = { "vim" }, -- Recognize vim as a valid global
						},
						workspace = {
							library = vim.api.nvim_get_runtime_file("", true),
							checkThirdParty = false,
						},
						telemetry = { enable = false },
					},
				},
			})

			local servers = {
				"gopls",
				"rust_analyzer",
				"lua_ls",
				"ts_ls",
				"angularls",
				"html",
				"cssls",
				"pyright",
				"terraformls",
			}
			if vim.fn.executable("clangd") == 1 then
				table.insert(servers, "clangd")
			end
			vim.lsp.enable(servers)

			-- Create buffer-local LSP mappings when a language server attaches
			vim.api.nvim_create_autocmd("LspAttach", {
				callback = function(args)
					local bufnr = args.buf
					local opts = { noremap = true, silent = true, buffer = bufnr }

					-- Prefer LSP definition when LSP is attached
					vim.keymap.set(
						"n",
						"gd",
						vim.lsp.buf.definition,
						vim.tbl_extend("force", opts, { desc = "Go to definition (LSP)" })
					)

					-- Always available: force Vim's normal/tag-based "gd"
					vim.keymap.set("n", "<Leader>gd", function()
						vim.cmd("normal! gd")
					end, vim.tbl_extend("force", opts, { desc = "Go to definition (tags)" }))
				end,
			})
		end,
	},
}
