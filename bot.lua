local checkers = require("checkers")

math.randomseed(os.time())

local bot = {}

bot.first = {
    name = "first",
    play = function(board)
        return checkers.available(board)[1]
    end,
}

bot.last = {
    name = "last",
    play = function(board)
        local moves = checkers.available(board)
        return moves[#moves]
    end,
}

bot.random = {
    name = "random",
    play = function(board)
        local moves = checkers.available(board)
        return moves[math.random(#moves)]
    end,
}

-- backtrack: tries a move, explores the replies, undoes it and tries the next one.
-- it searches deeper and deeper (iterative deepening) until it has looked at
-- `limit` positions, then plays the best move of the last completed depth.

local WIN = 100000      -- score of a won position
local QUIET = 4         -- extra plies allowed to finish forced captures

-- the pieces swap sides when the board is turned around
local swap = { [1] = 3, [2] = 4, [3] = 1, [4] = 2 }

-- the position after `move`, seen from the other player:
-- rows reversed and pieces swapped, so the player to move is always 1 and 2
-- the given board is left untouched
local function after(board, move)
    local size = #board
    local result = {}
    for y = 1, size do
        local source, row = board[size - y + 1], {}
        for x = 1, size do
            local cell = source[x]
            row[x] = swap[cell] or cell
        end
        result[y] = row
    end

    local oy = size - move.origin.y + 1
    local piece = result[oy][move.origin.x]
    result[oy][move.origin.x] = 0
    for _, c in ipairs(move.captured) do
        result[size - c.y + 1][c.x] = 0
    end
    if piece == 3 and move.target.y == size then piece = 4 end
    result[size - move.target.y + 1][move.target.x] = piece
    return result
end

-- score for the player to move: material, plus a little for advanced pawns
local function evaluate(board)
    local size = #board
    local score = 0
    for y = 1, size do
        local row = board[y]
        for x = 1, size do
            local cell = row[x]
            if     cell == 1 then score = score + 100 + y
            elseif cell == 2 then score = score + 300
            elseif cell == 3 then score = score - 100 - (size - y + 1)
            elseif cell == 4 then score = score - 300 end
        end
    end
    return score
end

local function negamax(board, depth, alpha, beta, budget)
    budget.nodes = budget.nodes + 1
    if budget.nodes > budget.limit then
        budget.aborted = true
        return 0
    end

    local moves = checkers.available(board)
    if #moves == 0 then return -WIN - depth end     -- no move: the player to move lost
    if depth <= 0 and (#moves[1].captured == 0 or depth <= -QUIET) then
        return evaluate(board)
    end

    local best = -math.huge
    for _, move in ipairs(moves) do
        local score = -negamax(after(board, move), depth - 1, -beta, -alpha, budget)
        if budget.aborted then return 0 end
        if score > best then best = score end
        if best > alpha then alpha = best end
        if alpha >= beta then break end             -- the opponent would never allow this
    end
    return best
end

-- searches every move to `depth`, puts the best one first in `moves`
-- returns nil if the budget ran out before the depth was finished
local function search(board, moves, depth, budget)
    local alpha, best = -math.huge, nil
    local scores = {}
    for _, move in ipairs(moves) do
        local score = -negamax(after(board, move), depth - 1, -math.huge, -alpha, budget)
        if budget.aborted then return nil end
        scores[move] = score
        if score > alpha then
            alpha = score
            best = move
        end
    end
    table.sort(moves, function(a, b)
        if a == best then return b ~= best end
        if b == best then return false end
        return scores[a] > scores[b]
    end)
    return best
end

local function shuffle(list)
    for i = #list, 2, -1 do
        local j = math.random(i)
        list[i], list[j] = list[j], list[i]
    end
end

bot.backtrack = {
    name = "backtrack",
    limit = 1500,       -- positions to look at per move
    depth = 12,         -- never search deeper than this
    play = function(board)
        local self = bot.backtrack
        local moves = checkers.available(board)
        if #moves <= 1 then return moves[1] end

        shuffle(moves)  -- equal moves are not always picked in the same order
        local best = moves[1]
        local budget = { nodes = 0, limit = self.limit, aborted = false }
        for depth = 1, self.depth do
            local found = search(board, moves, depth, budget)
            if not found then break end
            best = found
        end
        return best
    end,
}

return bot
