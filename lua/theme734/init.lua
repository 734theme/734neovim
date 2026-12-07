-- Colorscheme loader for 734 (dark) and 734-light (light).
--
-- Options (set before `:colorscheme 734`):
--   vim.g.theme734_cursor = false  -- leave 'guicursor' alone
--   vim.g.theme734_yank   = false  -- disable yank flash

local M = {}

local function clear_cache()
	for mod in pairs(package.loaded) do
		if mod == "theme734" or mod:match("^theme734%.") then
			package.loaded[mod] = nil
		end
	end
end

-- Load `variant` ("dark" or "light"). Re-reads palettes.lua and groups.lua on
-- every call so edits appear immediately without restarting Neovim.
function M.load(variant)
	variant = variant == "light" and "light" or "dark"

	vim.o.background = variant
	vim.cmd("hi clear")
	if vim.g.syntax_on then
		vim.cmd("syntax reset")
	end
	vim.g.colors_name = variant == "light" and "734-light" or "734"

	package.loaded["theme734.palettes"] = nil
	package.loaded["theme734.groups"] = nil

	local palette = require("theme734.palettes")[variant]
	local groups = require("theme734.groups")(palette)
	for name, spec in pairs(groups) do
		vim.api.nvim_set_hl(0, name, spec)
	end

	for i, color in ipairs(palette.ansi) do
		vim.g["terminal_color_" .. (i - 1)] = color
	end

	-- Route cursor color through Cursor/lCursor so the theme drives OSC 12
	-- without altering cursor shapes configured by the user.
	local gc = vim.o.guicursor
	if vim.g.theme734_cursor ~= false and gc ~= "" and not gc:find("Cursor/lCursor", 1, true) then
		vim.opt.guicursor:append("a:Cursor/lCursor")
	end

	vim.api.nvim_create_autocmd("TextYankPost", {
		group = vim.api.nvim_create_augroup("theme734", { clear = true }),
		desc = "734: yank flash",
		callback = function()
			if vim.g.theme734_yank ~= false and (vim.g.colors_name or ""):match("^734") then
				vim.hl.on_yank({ higroup = "Yank734", timeout = 150 })
			end
		end,
	})
end

-- Reload the active 734 variant from disk (useful during live theme iteration).
function M.reload()
	local name = vim.g.colors_name
	if not name or not name:match("^734") then
		return
	end
	clear_cache()
	pcall(vim.cmd.colorscheme, name)
	vim.cmd("redrawstatus!")
	vim.cmd("redraw!")
end

return M
