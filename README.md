# 734neovim

<p align="center"><img src="images/icon.png" width="128" alt="734"></p>

a theme that is **designed** to be **as readable as possible** while staying **beautiful**.

`:colorscheme 734`

![734 dark variant](images/734dark.png)

`:colorscheme 734light`

![734light variant](images/734light.png)

**installing with lazy.nvim**

```lua
-- ~/.config/nvim/lua/plugins/734.lua
return {
  "734theme/734neovim",
  name = "734",
  lazy = false,
  priority = 1000,
  config = function()
    vim.cmd.colorscheme("734") -- or "734light"
  end,
}
```

**installing with vim.pack (Neovim 0.12+)**
```lua
-- ~/.config/nvim/init.lua
vim.pack.add({ "https://github.com/734theme/734neovim" })
vim.cmd.colorscheme("734") -- or "734light"
```

**manual install**

copy `colors/` and `lua/` into `~/.config/nvim/`.
```bash
cp -R colors/ ~/.config/nvim/
```

**requirements & additional information**

- neovim 0.11+ (the yank flash uses `vim.hl.on_yank`)
- `termguicolors` on (the palette is 24-bit; there are no cterm colors)
- set `'guicursor'` before the colorscheme. needs
  `termguicolors` and a terminal with osc 12 support (kitty, wezterm, ghostty, foot, alacritty, iterm2).
- appends a:Cursor/lCursor to 'guicursor' so Neovim, not the terminal, colors the cursor in every mode. skipped if 'guicursor' is empty or already uses Cursor/lCursor;
flashes yanked text with the Yank734 group.


```lua
-- opt out before loading the colorscheme:
vim.g.theme734_cursor = false -- turn off orange cursor
vim.g.theme734_yank = false -- turn off orange yank highlight
```

**also available for**

[vscode](https://github.com/734theme/734vscode) · [obsidian](https://github.com/734theme/734obsidian)

**license** · [mit](./LICENSE)
