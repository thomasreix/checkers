local checkers = require("checkers")
local board = require("board")

board.reset()
print(#board, board[1][1])
checkers.board.print(board, 1)
