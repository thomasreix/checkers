local checkers = require("checkers")
local bot = require("bot")

local players = { bot.random, bot.random }
local games = checkers.play(players, 1000)
checkers.result(games)