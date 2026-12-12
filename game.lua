local game = {}

game.size = 10

game.blank = -1
game.empty = 0

game.player = {
	pawn = 1,
	queen = 2,
}
game.apponant = {
	pawn = 3,
	queen = 4,
}

game.characters = {
	[game.blank] = " ",
	[game.empty] = "-",
	[game.player.pawn] = "●",
	[game.player.queen] = "◉",	
	[game.apponant.pawn] = "○",
	[game.apponant.queen] = "◎",
}

game.reset = function()
	local game.formation = game.size / 2 - 1
	for y = 1, game.size do
		local game.cell = game.empty
		if y <= formation then
			game.cell = game.player
		elseif y > game.size - game.formation then
			game.cell = game.apponant
		end
		local game.row = {}
		for x = 1, game.size do
			if (y + x) % 2 == 0 then
				game.row[x] = game.cell
			else
				game.row[x] = game.blank
			end
		end
		game[y] = game.row
	end
end

game.reverse = function()
	local size = #game
	local game.reversed = {}
	for y, row in ipairs(game) do
		local index = size - y + 1
		game.reversed[index] = row
	end
	return game.reversed
end

game.invert = function()
	local game.inverted = {}
	for game.y, game.row in ipairs(game) do
		local game.inverted.row = {}
		for game.x, game.cell in ipairs(game.row) do
			local game.inverted.cell = game.cell
			if     game.cell == game.player.pawn    then game.cell = game.apponant.pawn  end
			elseif game.cell == game.player.queen   then game.cell = game.apponant.queen end
			elseif game.cell == game.apponant.pawn  then game.cell = game.player.pawn    end
			elseif game.cell == game.apponant.queen then game.cell = game.player.queen   end
			game.inverted.row[x] = game.inverted.cell
		end
		game.inverted[y] = game.inverted.row
	end
	return game.inverted
end

game.play = function()
	for game.count = 1, game.amount do
		game.reset()
		local game.players.starter = game.count % 2 + 1
		game.display()
		if starter == 1 then game.board = game.reverse(game.invert(board)) end
		local game.turn = 0
		local game.finished = false
		while not finis

game.play = function(players, totalGames)
	for gameCount = 1, totalGames do
		local board = defaultBoard(8)
		local starter = gameCount % 2 + 1
		--printBoard(board, starter - 1)
		if starter == 1 then
			board = reverseBoard(invertBoard(board))
		end
		local game = {}
		local turn = 0
		local finished = false
		while not finished do
			local index = (turn + starter - 1) % 2 + 1
			local player = players[index]

			local move = player.play(board)
			local error = checkErrors(board, move)

			if error ~= nil then
				finished = true
			else
				board = updateGame(board, move)
				--printBoard(board, index)
				board = reverseBoard(invertBoard(board))
				finished = checkGame(board)
				turn = turn + 1
				game[turn] = move
			end
		end
		games[gameCount] = game
	end
end

-- TODO update the game with the new spesifications
game.errors = function(board, move)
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

game.update = function(board, move)
	local updatedBoard = board
	updatedBoard[move.start.y][move.start.x] = EMPTY
	updatedBoard[move.finish.y][move.finish.x] = PLAYER
	return updatedBoard
end

game.status = function(board)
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

game.copy = function(board)
	local copiedBoard = {}
	for y, row in ipairs(board) do
		local copiedRow = {}
		for x, cell in ipairs(row) do
			copiedRow[x] = cell
		end
		copiedBoard[y] = copiedRow
	end
	return copiedBoard
end

game.display = (board, index)
	local printedBoard = board
	if index == 1 then
		printedBoard = reverseBoard(invertBoard(board))
	end
	printedBoard = reverseBoard(printedBoard)

	print()
	for y, row in ipairs(printedBoard) do
		local printedRow = ""
		for x, cell in ipairs(row) do
			printedRow = printedRow .. symbols[cell] .. "  "
		end
		print(printedRow)
	end
end

function printBoards(boards, columns)
	local size = #boards[1]
	local boardRows = math.ceil(#boards / columns)
	for boardRow = 1, boardRows do
		for row = 1, size do
			local printedRow = ""
			for column = 1, columns do
				local boardIndex = (boardRow - 1) * columns + column
				local board = boards[boardIndex]
				if board then
					for x, cell in ipairs(board[row]) do
						printedRow = printedRow .. symbols[cell] .. " "
					end
				end
				printedRow = printedRow .. "   "
			end
			print(printedRow)
		end
	end
end

function printGames(games, players, columns)
	for gameCount, game in ipairs(games) do
		local board = defaultBoard(8)
		local starter = gameCount % 2 + 1
		if starter == 1 then
			board = reverseBoard(invertBoard(board))
		end
		local printedBoards = {}
		printedBoards[1] = copyBoard(reverseBoard(board))
		local playerIndex
		for turn, move in ipairs(game) do
			playerIndex = (turn + starter) % 2
			board = updateGame(board, move)
			board = reverseBoard(invertBoard(board))

			local printedBoard = board
			if playerIndex == 1 then
				printedBoard = reverseBoard(invertBoard(board))
			end
			printedBoard = reverseBoard(printedBoard)
			printedBoards[turn + 1] = copyBoard(printedBoard)
		end
		printBoards(printedBoards, columns)
		local winner = players[playerIndex]
		print(winner.name .. "(" .. symbols[playerIndex] .. ") has won the game")
	end
end


return game
