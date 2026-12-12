local board = {}

board.size = 10

board.blank = -1
board.empty = 0

board.player = {
	pawn = 1,
	queen = 2,
}
board.apponant = {
	pawn = 3,
	queen = 4,
}

board.characters = {
	[board.blank] = " ",
	[board.empty] = "-",
	[board.player.pawn] = "●",
	[board.player.queen] = "◉",	
	[board.apponant.pawn] = "○",
	[board.apponant.queen] = "◎",
}

board.reset = function()
	local board.formation = board.size / 2 - 1
	for y = 1, board.size do
		local board.cell = board.empty
		if y <= formation then
			board.cell = board.player
		elseif y > board.size - board.formation then
			board.cell = board.apponant
		end
		local board.row = {}
		for x = 1, board.size do
			if (y + x) % 2 == 0 then
				board.row[x] = board.cell
			else
				board.row[x] = board.blank
			end
		end
		board[y] = board.row
	end
end

board.reverse = function()
	local size = #board
	local board.reversed = {}
	for y, row in ipairs(board) do
		local index = size - y + 1
		board.reversed[index] = row
	end
	return board.reversed
end

board.invert = function()
	local board.inverted = {}
	for board.y, board.row in ipairs(board) do
		local board.inverted.row = {}
		for board.x, board.cell in ipairs(board.row) do
			local board.inverted.cell = board.cell
			if     board.cell == board.player.pawn    then board.cell = board.apponant.pawn  end
			elseif board.cell == board.player.queen   then board.cell = board.apponant.queen end
			elseif board.cell == board.apponant.pawn  then board.cell = board.player.pawn    end
			elseif board.cell == board.apponant.queen then board.cell = board.player.queen   end
			board.inverted.row[x] = board.inverted.cell
		end
		board.inverted[y] = board.inverted.row
	end
	return board.inverted
end

return board
