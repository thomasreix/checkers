require("game")
bot = require("bot")

describe("bot.play", function()
  it("returns the first available move", function()
    local board = defaultBoard(8)
    board[4][6] = APPONANT
    printBoard(board, 0)
    local move = bot.play(board)

    assert.same({
      start = { y = 3, x = 1 },
      finish = { y = 4, x = 2 },
    }, move)
  end)
end)
