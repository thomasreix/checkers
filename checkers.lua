local empty = 0

local player   = { pawn = 1, queen = 2 }
local apponant = { pawn = 3, queen = 4 }

local checkers = {}
checkers.board = require("board")

local directions = {
    { dx = -1, dy = -1 }, { dx = 1, dy = -1 },
    { dx = -1, dy =  1 }, { dx = 1, dy =  1 },
}

local function at(board, x, y)
    return board[y] and board[y][x]
end

local function isOpponent(cell)
    return cell == apponant.pawn or cell == apponant.queen
end

-- depth-first search over every capture sequence from (x, y)
-- the moving piece must already be lifted off the board
local function search(board, isQueen, x, y, taken, captured, results, origin)
    local extended = false
    for _, d in ipairs(directions) do
        local vx, vy = x + d.dx, y + d.dy
        if isQueen then
            while at(board, vx, vy) == empty do
                vx, vy = vx + d.dx, vy + d.dy
            end
        end
        local key = vy * 100 + vx
        if isOpponent(at(board, vx, vy)) and not taken[key] then
            local lx, ly = vx + d.dx, vy + d.dy
            while at(board, lx, ly) == empty do
                extended = true
                taken[key] = true
                captured[#captured + 1] = { x = vx, y = vy }
                search(board, isQueen, lx, ly, taken, captured, results, origin)
                captured[#captured] = nil
                taken[key] = nil
                if not isQueen then break end
                lx, ly = lx + d.dx, ly + d.dy
            end
        end
    end
    if not extended and #captured > 0 then
        local copy = {}
        for i, c in ipairs(captured) do copy[i] = c end
        results[#results + 1] = {
            origin   = { x = origin.x, y = origin.y },
            target   = { x = x, y = y },
            captured = copy,
        }
    end
end

local function quiet(board, isQueen, x, y, results)
    for _, d in ipairs(directions) do
        if isQueen or d.dy == 1 then  -- men only step forward
            local tx, ty = x + d.dx, y + d.dy
            while at(board, tx, ty) == empty do
                results[#results + 1] = {
                    origin   = { x = x, y = y },
                    target   = { x = tx, y = ty },
                    captured = {},
                }
                if not isQueen then break end
                tx, ty = tx + d.dx, ty + d.dy
            end
        end
    end
end

-- every legal move for `player`; captures are mandatory and the longest wins
checkers.available = function(board)
    local captures, steps = {}, {}
    for y, row in ipairs(board) do
        for x, cell in ipairs(row) do
            if cell == player.pawn or cell == player.queen then
                local isQueen = cell == player.queen
                board[y][x] = empty
                search(board, isQueen, x, y, {}, {}, captures, { x = x, y = y })
                board[y][x] = cell
                quiet(board, isQueen, x, y, steps)
            end
        end
    end

    if #captures == 0 then return steps end

    local most = 0
    for _, m in ipairs(captures) do most = math.max(most, #m.captured) end
    local best = {}
    for _, m in ipairs(captures) do
        if #m.captured == most then best[#best + 1] = m end
    end
    return best
end

local function sameMove(a, b)
    return a.origin.x == b.origin.x and a.origin.y == b.origin.y
       and a.target.x == b.target.x and a.target.y == b.target.y
end

local function count(board, pawn, queen)
    local total = 0
    for _, row in ipairs(board) do
        for _, cell in ipairs(row) do
            if cell == pawn or cell == queen then total = total + 1 end
        end
    end
    return total
end

checkers.play = function(players, total)
    local board = checkers.board
    local games = {}
    for count_ = 1, total do
        local game = {
            moves = {}, frames = {},
            names = { players[1].name, players[2].name },
            queens = { 0, 0 },  -- queens made by players[1] and players[2]
        }
        board.reset()
        if count_ % 2 == 0 then board.flip() end

        local turn = 1
        while turn <= 300 do
            local mover = (count_ + turn) % 2 + 1
            game.frames[turn] = board.render(mover == 2)

            local moves = checkers.available(board)
            if #moves == 0 then
                -- the board is in the mover's view: the mover lost, the apponant won
                local winnerPieces = count(board, apponant.pawn, apponant.queen)
                local loserPieces  = count(board, player.pawn, player.queen)
                game.winnerIndex = 3 - mover
                game.winner = players[3 - mover].name
                game.pieces = winnerPieces
                game.advantage = winnerPieces - loserPieces
                break
            end

            local move = players[mover].play(board)
            assert(move, players[mover].name .. " returned no move")

            -- use the generated move so `captured` is always filled in
            local legal
            for _, m in ipairs(moves) do
                if sameMove(m, move) then legal = m break end
            end
            assert(legal, players[mover].name .. " played an illegal move")

            if board[legal.origin.y][legal.origin.x] == player.pawn
               and legal.target.y == board.size then
                game.queens[mover] = game.queens[mover] + 1
            end

            board.update(legal)
            board.flip()
            game.moves[turn] = legal
            turn = turn + 1
        end
        game.turns = turn - 1
        games[count_] = game
    end
    return games
end

checkers.print = function(game, columns)
    local frames = game.frames
    for first = 1, #frames, columns do
        local last = math.min(first + columns - 1, #frames)
        for row = 1, checkers.board.size do
            local parts = {}
            for i = first, last do
                parts[#parts + 1] = frames[i][row]
            end
            print(table.concat(parts, "     "))
        end
        print()
    end
    if game.winner then
        print(string.format("%s has won the game in %d turns with %d piece%s",
            game.winner, game.turns, game.pieces, game.pieces == 1 and "" or "s"))
    else
        print("draw after " .. game.turns .. " turns")
    end
end

checkers.result = function(games)
    local total = #games
    local names = games[1].names
    local label = {}
    for i = 1, 2 do
        label[i] = names[i]
        if names[1] == names[2] then label[i] = names[i] .. " #" .. i end
    end

    local wins, queens = { 0, 0 }, { 0, 0 }
    local draws, advantage, decided = 0, 0, 0
    for _, g in ipairs(games) do
        if g.winnerIndex then
            wins[g.winnerIndex] = wins[g.winnerIndex] + 1
            advantage = advantage + g.advantage
            decided = decided + 1
        else
            draws = draws + 1
        end
        queens[1] = queens[1] + g.queens[1]
        queens[2] = queens[2] + g.queens[2]
    end

    if wins[1] == wins[2] then
        print("who won: tie")
    else
        print("who won: " .. label[wins[1] > wins[2] and 1 or 2])
    end

    print(string.format("average piece advantage per game: %.2f",
        decided > 0 and advantage / decided or 0))

    print(string.format("average queens made per game: %s %.2f, %s %.2f",
        label[1], queens[1] / total, label[2], queens[2] / total))

    print(string.format("win percentage: %s %.1f%%, %s %.1f%%, draws %.1f%%",
        label[1], wins[1] / total * 100,
        label[2], wins[2] / total * 100,
        draws / total * 100))
end

return checkers