local game = require("game")

local baudelaire = require("baudelaire")
local roulette = require("roulette")

game.amount = 1
game.players = { baudelaire, roulette }
game.play(4)
