local checkers = require("checkers")

local bot = {}
bot.name = "bot"

bot.play = function(board)
    return checkers.available(board)[1]
end

return bot