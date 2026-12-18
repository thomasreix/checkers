local board = {}

board.size = 10
board.formation = 4

local blank = -1
local empty = 0

local player = {
    pawn = 1,
    queen = 2,
}
local apponant = {
    pawn = 3,
    queen = 4,
}

local characters = {
    [blank] = " ",
    [empty] = "-",
    [player.pawn] = "●",
    [player.queen] = "◉",
    [apponant.pawn] = "○",
    [apponant.queen] = "◎",
}

local swap = {
    [player.pawn]    = apponant.pawn,
    [player.queen]   = apponant.queen,
    [apponant.pawn]  = player.pawn,
    [apponant.queen] = player.queen,
}

board.reset = function()
    for y = 1, board.size do
        local cell = empty
        if y <= board.formation then
            cell = player.pawn
        elseif y > board.size - board.formation then
            cell = apponant.pawn
        end
        local row = {}
        for x = 1, board.size do
            if (y + x) % 2 == 0 then
                row[x] = cell
            else
                row[x] = blank
            end
        end
        board[y] = row
    end
end

board.apply = function(new)
    for y, row in ipairs(new) do
        board[y] = row
    end
end

board.reverse = function()
    local reversed = {}
    for y = 1, board.size do
        reversed[board.size - y + 1] = board[y]
    end
    board.apply(reversed)
end

board.invert = function()
    local inverted = {}
    for y, row in ipairs(board) do
        inverted[y] = {}
        for x, cell in ipairs(row) do
            inverted[y][x] = swap[cell] or cell
        end
    end
    board.apply(inverted)
end

board.flip = function()
    board.invert()
    board.reverse()
end

board.update = function(move)
    local piece = board[move.origin.y][move.origin.x]
    board[move.origin.y][move.origin.x] = empty
    for _, c in ipairs(move.captured) do
        board[c.y][c.x] = empty
    end
    if piece == player.pawn and move.target.y == board.size then
        piece = player.queen
    end
    board[move.target.y][move.target.x] = piece
end

board.render = function(flipped)
    local lines = {}
    for i = 1, board.size do
        local y = flipped and (board.size - i + 1) or i
        local line = {}
        for x = 1, board.size do
            local cell = board[y][x]
            if flipped and swap[cell] then cell = swap[cell] end
            line[x] = characters[cell]
        end
        lines[i] = table.concat(line, " ")
    end
    return lines
end

board.print = function(flipped)
    print()
    for _, line in ipairs(board.render(flipped)) do
        print(line)
    end
end

return board