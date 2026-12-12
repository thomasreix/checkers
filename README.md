# introduction
this repo aims to learn more about the game of checkers  
the internatianal rules are used here for the games

# checkers
- board: is a table of tables of defined integers
```lua
{ 
	{-1, 1, -1, 0, -1, 0, -1, 1, -1, 0},
	{1, -1, 1, -0, 1, -0, 1, -1, 1, -0},
	{-1, 1, -1, 0, -1, 0, -1, 1, -1, 0},
	...
}
```

- available.moves: returns all your available moves  
```lua
{ 
	{ start = { x = 4, y = 3}, end = { x = 5,  y = 4} },
	{ start = { x = 1, y = 6}, end = { x = 2,  y = 7} },
	{ start = { x = 9, y = 7}, end = { x = 10, y = 8} },
	{ start = { x = 5, y = 5}, end = { x = 4,  y = 6} } 
}
```

# create player
## requirements
### play
- must get the board as input
- must output the start and end cell of the moved piece

