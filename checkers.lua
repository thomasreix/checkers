local board = require("board")

local checkers = {}


checkers.play = function(players, games)
	local board = checkers.board
	for game = 1, games do
		board.reset()
		if game % 2 == 0 then 
			board = board.reverse(board.invert(board)) 
		end
		
		local turn = 1
		local finished = false
		while not finished do
			board.print(board, turn)
			players.current = players[(game + turn) % 2 + 1]
			
			local move = player.current.play(board)
			board = board.update(board, move)
			finished = checkers.status(board, move)

			turn = turn + 1
		end
		players.winner = player.current
		errors = checkers.error(board, move)
		checkers.finish(errors, board)
	end
end


checkers.error = function(board, move)
	local error = nil
	local size = #board

	if move == nil then
		error = "the move is not moving anything"
	elseif move.start.y > size or move.start.y < 1 then
		error = "the selected pawn is outside the board"
	elseif move.start.x > size or move.start.x < 1 then
		error = "the selected pawn is outside the board"
	elseif move.finish.x > size or move.finish.x < 1 then
		error = "the selected destination is outside the board"
	elseif (move.start.y + move.start.y) % 2 ~= 0 then
		error = "the selected pawn is on the wrong color"
	elseif board[move.start.y][move.start.x] ~= PLAYER then
		error = "the selected pawn is not a player"
	elseif move.finish.y - move.start.y ~= 1 then
		error = "the pawn's destination is wrong"
	elseif move.start.x - 1 ~= move.finish.x and move.start.x + 1 ~= move.finish.x then
		error = "the pawn's destination is wrong"
	end

	if error ~= nil then
		print("incorect move: " .. error)
		print(
			tostring(move.start.y) .. " " .. tostring(move.start.x),
			tostring(move.finish.y) .. " " .. tostring(move.finish.x)
		)
	end

	return error
end

checkers.update = function(board, move)
	local updatedBoard = board
	updatedBoard[move.start.y][move.start.x] = EMPTY
	updatedBoard[move.finish.y][move.finish.x] = PLAYER
	return updatedBoard
end

checkers.status = function(board, move)
	local finished = false
	for x, cell in ipairs(board[1]) do
		if cell == APPONANT then
			finished = true
		end
	end

	local availableMove = false
	for y, row in ipairs(board) do
		for x, cell in ipairs(row) do
			if cell == PLAYER then
				if x == 1 then
					if board[y + 1][x + 1] == EMPTY then
						availableMove = true
					end
				elseif x == size then
					if board[y + 1][x - 1] == EMPTY then
						availableMove = true
					end
				else
					if board[y + 1][x - 1] == EMPTY then
						availableMove = true
					end
					if board[y + 1][x + 1] == EMPTY then
						availableMove = true
					end
				end
			end
		end
	end

	if not availableMove then
		finished = true
	end

	return finished
end

return checkers
