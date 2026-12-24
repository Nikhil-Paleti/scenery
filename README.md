# scenery

Pixel-art landscapes for Neovim: mountains, aurora, desert, city, lighthouse, rain, village and space.
Each one is drawn from a seed and fits any size. Needs `termguicolors`.

## Install

```lua
{ "Nikhil-Paleti/scenery", lazy = true }
```

## API

- `require("scenery").names`: the scene names.
- `require("scenery").lines(name, cols, rows, seed)`: rows of `{ text, hl_group }` chunks, ready for `virt_text` or a dashboard header.
- `require("scenery").render(name, width, height, seed)`: a `[y][x]` grid of `{ r, g, b }`, from 0.
