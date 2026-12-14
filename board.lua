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

board.apply = function(board.new)
	for y, row in ipairs(board.new) then
		board[y] = row
	end
end

board.reverse = function()
	local reversed = {}
	reversed.board = board
	for y, row in ipairs(board) do
		local index = board.size - y + 1
		reversed[index] = row
	end
	board = reversed.board
end

board.invert = function()
	local inverted = {}
	inverted.board = {}
	for y, row in ipairs(board) do
		inverted.row = {}
		for x, cell in ipairs(row) do
			inverted.cell = cell
			if     cell == player.pawn    then inverted.cell = apponant.pawn
			elseif cell == player.queen   then inverted.cell = apponant.queen
			elseif cell == apponant.pawn  then inverted.cell = player.pawn
			elseif cell == apponant.queen then inverted.cell = player.queen end
			inverted.row[x] = inverted.cell
		end
		inverted.board[y] = inverted.row
	end
	board.apply(inverted.board)
end

board.flip = function(board)
	board.invert()
	board.reverse()
end


board.print = function(turn)
	local printed = {}
	printed.board = board
	printed.board.reverse()
	if turn % 2 == 1 then
		printed.board = board.flip()
	end
	print()
	for y, row in ipairs(printed.board) do
		printed.row = characters[row[1]]
		for x = 2, board.size do
			local cell = row[x]
			printed.row = printed.row .. characters[cell]
		end
		print(printed.row)
	end
end

return board
