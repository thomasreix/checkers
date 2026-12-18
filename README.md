# introduction
this repo aims to learn more about the game of checkers  
the international rules are used here for the games

# checkers
- cells: they are defined with a list of integers
```lua
blank = -1
empty = 0
player.pawn = 1
player.queen = 2
apponant.pawn = 3
apponant.queen = 4
```

- board: table of tables of cells, integers
```lua
{
        {-1, 1, -1, 0, -1, 0, -1, 3, -1, 0},
        {1, -1, 1, 0, 1, 0, 1, -1, 1, 0},
        {-1, 2, -1, 4, -1, 0, -1, 2, -1, 3},
        ...
}
```

- move: an origin and a target defined with an x and a y, plus the pieces it captures
```lua
{ origin = { x = 4, y = 3 }, target = { x = 6, y = 5 }, captured = { { x = 5, y = 4 } } }
```
`captured` is empty for a move that doesn't capture.

- checkers.available(board): returns all your legal moves  
  captures are mandatory and you must take the sequence that captures the most pieces

- game: the moves and board frames of one game, plus the result
```lua
{ moves = {...}, frames = {...}, winner = "bot.first", turns = 37, pieces = 5 }
```

# create player
## requirements
### play
- must get the board as input
- must return one of the legal moves (see `checkers.available`), or the game stops with an error
- the board is always seen from your side: you are `player` and move down the rows
- must have a `name`

## bots
- `first`: plays the first legal move
- `random`: plays a random legal move