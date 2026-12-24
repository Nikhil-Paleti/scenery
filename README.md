# scenery

Pixel-art landscapes for Neovim: mountains, aurora, desert, city, lighthouse, rain, village and space.
Each one is drawn from a seed and fits any size. Needs `termguicolors`.

| mountains | aurora |
|---|---|
| ![mountains](images/mountains.png) | ![aurora](images/aurora.png) |
| **desert** | **city** |
| ![desert](images/desert.png) | ![city](images/city.png) |
| **lighthouse** | **rain** |
| ![lighthouse](images/lighthouse.png) | ![rain](images/rain.png) |
| **village** | **space** |
| ![village](images/village.png) | ![space](images/space.png) |

## Install

```lua
{ "Nikhil-Paleti/scenery", lazy = true }
```

## API

- `require("scenery").names`: the scene names.
- `require("scenery").lines(name, cols, rows, seed)`: rows of `{ text, hl_group }` chunks, ready for `virt_text` or a dashboard header.
- `require("scenery").render(name, width, height, seed)`: a `[y][x]` grid of `{ r, g, b }`, from 0.
