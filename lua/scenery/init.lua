-- scenery: procedural pixel-art landscapes for Neovim. Each scene module in lua/scenery/scenes/
-- returns build(width, height, seed) -> pixel(x, y) -> {r, g, b}. render() turns one into a
-- grid of colors; lines() turns it into rows of "▀" cells with highlight groups, ready for a
-- start screen, a float or virtual text.
local M = {}

M.names = { "mountains", "aurora", "desert", "city", "lighthouse", "rain", "village", "space" }

local floor = math.floor

-- Render scene `name` at width x height pixels into a grid of {r, g, b}, indexed [y][x] from 0.
-- Pure Lua: needs nothing from Neovim. The same name, size and seed always give the same picture.
function M.render(name, PW, PH, seed)
  local pixel = require("scenery.scenes." .. name)(PW, PH, seed)
  local clamp = require("scenery.util").clamp
  local px = {}
  for y = 0, PH - 1 do
    local row = {}
    for x = 0, PW - 1 do
      local c = pixel(x, y)
      row[x] = {
        clamp(floor(c[1] + 0.5), 0, 255),
        clamp(floor(c[2] + 0.5), 0, 255),
        clamp(floor(c[3] + 0.5), 0, 255),
      }
    end
    px[y] = row
  end
  return px
end

-- Each character cell shows two pixels with "▀" (upper half block): the top one as the text
-- color and the bottom one as the background color. One highlight group per color pair,
-- created on first use.
local pixel_hl = {} -- "rrggbb_rrggbb" -> highlight group name
local autocmd_set = false

local function hl_for(top, bottom)
  local key = string.format("%02x%02x%02x_%02x%02x%02x", top[1], top[2], top[3], bottom[1], bottom[2], bottom[3])
  local name = pixel_hl[key]
  if not name then
    name = "SceneryPixel_" .. key
    vim.api.nvim_set_hl(0, name, {
      fg = string.format("#%02x%02x%02x", top[1], top[2], top[3]),
      bg = string.format("#%02x%02x%02x", bottom[1], bottom[2], bottom[3]),
    })
    pixel_hl[key] = name
  end
  return name
end

-- A colorscheme change clears highlight groups; recreate them on the next draw.
local function watch_colorscheme()
  if autocmd_set then
    return
  end
  autocmd_set = true
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = vim.api.nvim_create_augroup("scenery", { clear = true }),
    callback = function()
      pixel_hl = {}
    end,
  })
end

-- Render scene `name` at `cols` x `rows` character cells (cols x 2*rows pixels). Returns a list
-- of rows, each a list of { text, hl_group } chunks (runs of cells with the same colors are
-- merged), in the shape nvim_buf_set_extmark's virt_text takes.
function M.lines(name, cols, rows, seed)
  watch_colorscheme()
  local px = M.render(name, cols, rows * 2, seed)
  local lines = {}
  for r = 0, rows - 1 do
    local chunks, run, run_hl = {}, "", nil
    for x = 0, cols - 1 do
      local hl = hl_for(px[2 * r][x], px[2 * r + 1][x])
      if hl ~= run_hl and run ~= "" then
        chunks[#chunks + 1] = { run, run_hl }
        run = ""
      end
      run, run_hl = run .. "▀", hl
    end
    chunks[#chunks + 1] = { run, run_hl }
    lines[#lines + 1] = chunks
  end
  return lines
end

return M
