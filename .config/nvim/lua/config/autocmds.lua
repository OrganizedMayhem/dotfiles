vim.api.nvim_create_autocmd("FileType", {
	desc = "Markdown: toggle a live pandoc-rendered preview",
	group = vim.api.nvim_create_augroup("markdown-pandoc-preview", { clear = true }),
	pattern = "markdown",
	callback = function(event)
		vim.keymap.set("n", "<leader>mp", function()
			require("config.pandoc_preview").toggle()
		end, { buf = event.buf, desc = "Toggle Pandoc Preview" })
	end,
})

vim.api.nvim_create_autocmd("TextYankPost", {
	desc = "Highlight when yanking (copying) text",
	group = vim.api.nvim_create_augroup("kickstart-highlight-yank", { clear = true }),
	callback = function()
		vim.hl.on_yank()
	end,
})

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("lsp-attach", { clear = true }),
	callback = function(event)
		local bufnr = event.buf
		local client = vim.lsp.get_client_by_id(event.data.client_id)
		if not client then
			return
		end

		local map = function(keys, func, desc)
			vim.keymap.set("n", keys, func, { buf = bufnr, desc = "LSP: " .. desc })
		end

		-- Built-in defaults (no need to map): K hover, grn rename, gra code action,
		-- grr references, gri implementation, grt type definition, grx codelens,
		-- gO document symbols, <C-s> signature help (insert). See :h lsp-defaults
		-- gd/gD/gr/gI/gy pickers are in plugins/snacks.lua.
		map("gs", vim.lsp.buf.signature_help, "Signature Documentation")
		map("<leader>la", vim.lsp.buf.code_action, "Code Action")
		map("<leader>lr", vim.lsp.buf.rename, "Rename all references")
		map("<leader>lf", function()
			require("conform").format({ lsp_format = "fallback" })
		end, "Format")
		map("<leader>v", function()
			vim.cmd.vsplit()
			vim.lsp.buf.definition()
		end, "Goto Definition in Vertical Split")

		-- Symbol-under-cursor highlighting is handled by snacks.words.

		if client:supports_method("textDocument/foldingRange", bufnr) then
			for _, win in ipairs(vim.fn.win_findbuf(bufnr)) do
				vim.wo[win][0].foldexpr = "v:lua.vim.lsp.foldexpr()"
			end
		end

		if client:supports_method("textDocument/codeLens", bufnr) then
			vim.lsp.codelens.enable(true, { bufnr = bufnr })
			map("<leader>lc", vim.lsp.codelens.run, "Run CodeLens")
		end

		if client:supports_method("textDocument/linkedEditingRange", bufnr) then
			vim.lsp.linked_editing_range.enable(true, { client_id = client.id })
		end
	end,
})
