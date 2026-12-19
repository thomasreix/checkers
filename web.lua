-- glue between the web page and the bots, run in the browser by Fengari
-- the page sends the board as 100 characters, row by row:
--   b = blank, 0 = empty, 1 and 2 = dark man and queen, 3 and 4 = light man and queen
-- and gets back "ox,oy,tx,ty", the origin and the target of the chosen move

local js = require("js")
local bot = require("bot")

local size = 10
local symbols = { b = -1, ["0"] = 0, ["1"] = 1, ["2"] = 2, ["3"] = 3, ["4"] = 4 }
local swap = { [1] = 3, [2] = 4, [3] = 1, [4] = 2 }

local function decode(text)
    local board = {}
    for y = 1, size do
        local row = {}
        for x = 1, size do
            local i = (y - 1) * size + x
            row[x] = symbols[text:sub(i, i)]
        end
        board[y] = row
    end
    return board
end

-- bots always see their own pieces moving down the rows,
-- so light's position is turned around first
local function turn(board)
    local turned = {}
    for y = 1, size do
        local source, row = board[size - y + 1], {}
        for x = 1, size do
            row[x] = swap[source[x]] or source[x]
        end
        turned[y] = row
    end
    return turned
end

local function choose(name, text, side)
    local player = bot[name]
    assert(player, "unknown bot " .. name)

    local board = decode(text)
    if side == 2 then board = turn(board) end

    local move = player.play(board)
    if not move then return "none" end

    local oy, ty = move.origin.y, move.target.y
    if side == 2 then oy, ty = size - oy + 1, size - ty + 1 end
    return string.format("%d,%d,%d,%d", move.origin.x, oy, move.target.x, ty)
end

js.global.luaBot = function(...)
    local count = select("#", ...)
    local name, text, side = select(count - 2, ...)
    local ok, result = pcall(choose, tostring(name), tostring(text), tonumber(side))
    if not ok then result = "error: " .. tostring(result) end
    js.global.luaResult = result
    return result
end
