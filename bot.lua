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

return bot