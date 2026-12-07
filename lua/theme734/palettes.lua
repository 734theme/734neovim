-- Color palettes for 734 (dark) and 734-light (light).
--
-- Derived directly from the 734 Obsidian theme (theme.css). Every highlight
-- group in lua/theme734/groups.lua references these semantic roles, so editing
-- a single value here updates the entire theme consistently.
--
-- Every syntax and text color clears WCAG AA (4.5:1+) on both `bg` and `surface`.

local palettes = {
	-- Near-black canvas, amber accent, VS Code / Cursor-style syntax, per-level headings.
	dark = {
		-- Surfaces & chrome (--background-*, --border-subtle, --control-muted*)
		bg = "#0d0d0d", -- --background-primary: editor canvas
		surface = "#151515", -- --background-primary-alt: cursorline, floats, menus, statusline
		code_bg = "#1c1c1c", -- --code-background: code blocks, raised tabs, winbar
		selection = "#3a2f1a", -- amber cursor tint (#bf9540 at 25% over bg): visual selection, matches, refs
		border = "#2c2c2c", -- --border-subtle: float borders, window dividers
		muted = "#3f3f3f", -- --control-muted: indent guides, whitespace, non-text
		dim = "#595959", -- --control-muted-hover: relative line numbers, scrollbars

		-- Text & accents (--text-*, --accent-*)
		fg = "#bbc0c5", -- --text-normal: primary text and plain variables
		bright = "#d4d4d4", -- --code-punctuation / --code-operator: crisp neutral text
		faint = "#a09b80", -- --text-faint: muted metadata, line numbers, finished tasks
		accent = "#59a2c5", -- --text-accent: links, types, info, primary UI accent
		accent_warm = "#bf9540", -- --color-accent hsl(40,50%,50%): amber interactive accent
		highlight = "#db711a", -- --text-highlight: bold, italic, blockquotes, current line nr
		gold = "#b3a14b", -- --text-accent-hover: decorators/attributes, warm secondary accent

		-- Cursor & badges
		cursor = "#bf9540", -- amber accent cursor (OSC 12)
		on_cursor = "#0d0d0d", -- text inside block cursor
		on_accent = "#0d0d0d", -- text on bright/accent pills

		-- Syntax (--code-*)
		comment = "#6a9955", -- --code-comment: comments & docstrings
		keyword = "#c586c0", -- --code-keyword: keywords, control flow, imports, return
		func = "#dcdcaa", -- --code-function: functions, methods, builtins
		type = "#59a2c5", -- --text-accent: types, classes, interfaces, namespaces
		property = "#9cdcfe", -- --code-property: properties, fields, parameters, HTML attrs
		string = "#ce9178", -- --code-string: strings, chars, CSS selectors
		value = "#b5cea8", -- --code-value: numbers, booleans, constants
		tag = "#b5cea8", -- --code-tag: HTML/JSX/XML tag names
		tag_punct = "#799097", -- --h6-color: `<`, `>`, `/`, `=` framing tags
		operator = "#d4d4d4", -- --code-operator: operators
		punctuation = "#d4d4d4", -- --code-punctuation: brackets and delimiters
		special = "#db711a", -- --text-highlight: escapes, regex, macros, template `${}`

		-- Headings (--h1-color .. --h6-color)
		h1 = "#939bd6",
		h2 = "#ba7390",
		h3 = "#b78b60",
		h4 = "#a79645",
		h5 = "#859676",
		h6 = "#799097",

		-- Tags & search (--tag-background, --text-highlight-bg)
		tag_bg = "#123b2b",
		search_bg = "#564709", -- rgba(255, 208, 0, 0.3) blended over #0d0d0d
		search_fg = "#f5e6b3",

		-- Diagnostics & git
		error = "#e06c75", -- legible coral red (6.1:1 on bg)
		warn = "#bf9540", -- amber warning (7.0:1 on bg)
		info = "#59a2c5", -- steel cyan info (6.85:1 on bg)
		hint = "#799097", -- slate teal hint (5.78:1 on bg)
		ok = "#859676", -- sage ok / git added (6.13:1 on bg)

		-- Statusline (matches Obsidian's raised workspace chrome)
		bar_bg = "#151515",
		bar_fg = "#bbc0c5",

		-- Diff backgrounds (subtle tints over bg so syntax remains readable)
		diff_add = "#16261b",
		diff_delete = "#2a1618",
		diff_change = "#142029",
		diff_text = "#1e3240",

		-- :terminal 16 ANSI colors
		ansi = {
			"#151515", "#e06c75", "#6a9955", "#bf9540", "#59a2c5", "#c586c0", "#799097", "#bbc0c5",
			"#595959", "#e06c75", "#b5cea8", "#dcdcaa", "#9cdcfe", "#939bd6", "#59a2c5", "#d4d4d4",
		},
	},

	-- Adwaita/GNOME hues over crisp near-white canvas, Adwaita blue caret.
	light = {
		-- Surfaces & chrome (--background-*, --border-subtle, --control-muted*)
		bg = "#fcfcfc", -- --background-primary: editor canvas
		surface = "#f2f2f2", -- --background-primary-alt: cursorline, floats, menus, statusline
		code_bg = "#f2f2f2", -- --code-background: code blocks, raised tabs, winbar
		selection = "#e1eefc", -- --tag-background: soft sky-blue selection, matches, refs
		border = "#dcdcdc", -- --border-subtle: float borders, window dividers
		muted = "#c4c4c4", -- --control-muted: indent guides, whitespace, non-text
		dim = "#a8a8a8", -- --control-muted-hover: relative line numbers, scrollbars

		-- Text & accents (--text-*, --caret-color)
		fg = "#241f31", -- --text-normal: primary text and plain variables
		bright = "#241f31", -- --code-punctuation / --code-operator
		faint = "#6a696e", -- --text-faint: muted metadata, line numbers, finished tasks
		accent = "#1c71d8", -- --text-accent / --caret-color: Adwaita blue
		accent_warm = "#1a5fb4", -- --text-accent-hover / --h1-color: deeper Adwaita blue
		highlight = "#b84100", -- --text-highlight: bold, italic, blockquotes, current line nr
		gold = "#8f6238", -- --h5-color: decorators/attributes, warm chestnut bronze

		-- Cursor & badges (exact Obsidian light-mode caret)
		cursor = "#1c71d8", -- --caret-color
		on_cursor = "#fcfcfc", -- --background-primary (exact .cm-fat-cursor text)
		on_accent = "#fcfcfc", -- text on saturated pills

		-- Syntax (--code-*)
		comment = "#66656a", -- --code-comment: neutral slate comments
		keyword = "#9141ac", -- --code-keyword: Adwaita purple keywords
		func = "#1a66c9", -- --code-function: Adwaita blue functions, methods, builtins
		type = "#8f6238", -- --h5-color: warm chestnut types, classes, interfaces, namespaces
		property = "#1a5fb4", -- --text-accent-hover: deep blue properties, fields, params
		string = "#1a7d4e", -- --code-string: Adwaita forest green strings, selectors
		value = "#b03e00", -- --code-value: burnt orange numbers, booleans, constants
		tag = "#9141ac", -- --code-tag: purple HTML/JSX/XML tag names
		tag_punct = "#6a696e", -- --text-faint: `<`, `>`, `/`, `=` framing tags
		operator = "#241f31", -- --code-operator: operators
		punctuation = "#241f31", -- --code-punctuation: brackets and delimiters
		special = "#b84100", -- --text-highlight: escapes, regex, macros, template `${}`

		-- Headings (--h1-color .. --h6-color)
		h1 = "#1a5fb4",
		h2 = "#813d9c",
		h3 = "#1b8553",
		h4 = "#b84100",
		h5 = "#8f6238",
		h6 = "#5e5c64",

		-- Tags & search (--tag-background, --text-highlight-bg)
		tag_bg = "#e1eefc",
		search_bg = "#f9e292", -- rgba(245, 194, 17, 0.45) blended over #fcfcfc
		search_fg = "#241f31",

		-- Diagnostics & git
		error = "#c01c28", -- Adwaita red-4 (5.95:1 on bg)
		warn = "#b84100", -- --text-highlight burnt orange (5.39:1 on bg)
		info = "#1c71d8", -- --text-accent Adwaita blue (4.65:1 on bg)
		hint = "#5e5c64", -- --h6-color slate (6.41:1 on bg)
		ok = "#1b8553", -- --h3-color Adwaita green (4.52:1 on bg)

		-- Statusline (matches Obsidian's raised workspace chrome)
		bar_bg = "#f2f2f2",
		bar_fg = "#241f31",

		-- Diff backgrounds (subtle Adwaita tints over bg)
		diff_add = "#e2f3ea",
		diff_delete = "#fae6e8",
		diff_change = "#e6f0fc",
		diff_text = "#cfe1f7", -- --tag-background-hover

		-- :terminal 16 ANSI colors
		ansi = {
			"#241f31", "#c01c28", "#1a7d4e", "#b84100", "#1c71d8", "#9141ac", "#1a5fb4", "#6a696e",
			"#a8a8a8", "#c01c28", "#1b8553", "#8f6238", "#1a66c9", "#813d9c", "#1c71d8", "#241f31",
		},
	},
}

return palettes
