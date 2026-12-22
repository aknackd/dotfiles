-- Plugin: lualine.nvim
-- Description: Fast, configurable statusline and winbar for Neovim.
-- URL: https://github.com/nvim-lualine/lualine.nvim
-- Documentation: https://github.com/nvim-lualine/lualine.nvim#readme
-- Required Neovim: >= 0.7.0.
-- Language: Lua
-- Dependencies: Optional nvim-tree/nvim-web-devicons for icons.
-- User commands: None.

return {
	"nvim-lualine/lualine.nvim",
	config = function()
		local token_display_setting = (vim.env.NVIM_LUALINE_DISPLAY_BUFFER_TOKENS or ""):lower()
		local display_buffer_tokens = token_display_setting == "yes"
			or token_display_setting == "1"
			or token_display_setting == "true"
		local lualine_y = {}

		if display_buffer_tokens then
			local token_cache = {}

			local token_cache_ttl_seconds = tonumber(vim.env.NVIM_LUALINE_BUFFER_TOKENS_CACHE_TTL_SECONDS)
			if token_cache_ttl_seconds == nil or token_cache_ttl_seconds < 1 or token_cache_ttl_seconds % 1 ~= 0 then
				token_cache_ttl_seconds = 60
			end
			local token_cache_ttl_ms = token_cache_ttl_seconds * 1000

			local max_token_buffer_bytes = tonumber(vim.env.NVIM_LUALINE_BUFFER_TOKENS_MAX_BYTES)
			if max_token_buffer_bytes == nil or max_token_buffer_bytes < 0 or max_token_buffer_bytes % 1 ~= 0 then
				max_token_buffer_bytes = 1024 * 1024
			end

			local function estimate_tokens(text)
				-- A rough offline estimate: English text averages about four characters
				-- per token. This is not an implementation of OpenAI's BPE tokenizer.
				local character_count = vim.fn.strchars(text)
				if character_count == 0 then
					return 0
				end

				return math.ceil(character_count / 4)
			end

			local function buffer_token_count()
				local bufnr = vim.api.nvim_get_current_buf()
				if vim.bo[bufnr].buftype ~= "" or vim.bo[bufnr].filetype == "oil" or vim.bo[bufnr].binary then
					token_cache[bufnr] = nil
					return ""
				end

				local line_count = vim.api.nvim_buf_line_count(bufnr)
				local buffer_bytes = vim.api.nvim_buf_get_offset(bufnr, line_count) - 1
				local has_eol = vim.bo[bufnr].endofline

				if has_eol then
					buffer_bytes = buffer_bytes + 1
				end

				if line_count == 1 and buffer_bytes == (has_eol and 1 or 0) then
					token_cache[bufnr] = nil
					return ""
				end

				if buffer_bytes > max_token_buffer_bytes then
					token_cache[bufnr] = nil
					return ""
				end

				local now = (vim.uv or vim.loop).hrtime() / 1e6
				local cached = token_cache[bufnr]

				if cached == nil or now - cached.updated_at >= token_cache_ttl_ms then
					local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
					local text = table.concat(lines, "\n")

					if has_eol then
						text = text .. "\n"
					end

					token_cache[bufnr] = {
						count = estimate_tokens(text),
						updated_at = now,
					}
				end

				return string.format("~%d tkns", token_cache[bufnr].count)
			end

			local token_cache_group = vim.api.nvim_create_augroup("LualineTokenEstimate", { clear = true })

			vim.api.nvim_create_autocmd("BufWipeout", {
				group = token_cache_group,
				callback = function(event)
					token_cache[event.buf] = nil
				end,
			})

			vim.api.nvim_create_autocmd("User", {
				group = token_cache_group,
				pattern = "LualineRefreshBufferTokens",
				callback = function()
					token_cache[vim.api.nvim_get_current_buf()] = nil
					require("lualine").refresh()
				end,
			})

			vim.api.nvim_create_user_command("LualineRefreshBufferTokens", function()
				vim.api.nvim_exec_autocmds("User", { pattern = "LualineRefreshBufferTokens" })
			end, {
				desc = "Recalculate the current buffer's Lualine token estimate",
			})

			table.insert(lualine_y, buffer_token_count)
		end

		table.insert(lualine_y, '(vim.bo.expandtab and "␠ " or "⇥ ") .. " " .. vim.bo.shiftwidth')

		require("lualine").setup({
			options = {
				icons_enabled = true,
				theme = "auto",
				component_separators = "",
				section_separators = { left = "", right = "" },
				disabled_filetypes = {
					statusline = {},
					winbar = {},
				},
				ignore_focus = {},
				always_divide_middle = true,
				globalstatus = false,
			},
			sections = {
				lualine_a = {
					"mode",
				},
				lualine_b = {
					"branch",
					"diff",
					'" " .. tostring(#vim.tbl_keys(vim.lsp.get_clients()))',
					"diagnostics",
				},
				lualine_c = {
					{ "filename", path = 1, shorting_target = 0 },
				},
				lualine_x = {
					"encoding",
					{ "filetype", icons_enabled = true, icon_only = false, colored = true },
				},
				lualine_y = lualine_y,
				lualine_z = { "location", "progress" },
			},
			inactive_sections = {
				lualine_a = {},
				lualine_b = {},
				lualine_c = { "filename" },
				lualine_x = { "location" },
				lualine_y = {},
				lualine_z = {},
			},
			tabline = {
				-- lualine_a = { 'buffers' },
				-- lualine_b = {},
				-- lualine_c = {},
				-- lualine_x = {},
				-- lualine_y = {},
				-- lualine_z = { 'tabs' },
			},
			winbar = {},
			inactive_winbar = {},
			extensions = {},
		})
	end,
	dependencies = {
		{ "nvim-tree/nvim-web-devicons", lazy = true },
	},
}
