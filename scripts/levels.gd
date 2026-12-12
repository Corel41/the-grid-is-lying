extends RefCounted

# Level data for THE GRID IS LYING.
#
# Map legend:
#   #  wall
#   .  floor
#   r  red tile
#   s  spike (kills you)
#   X  exit
#   P  player start
#
# Every level carries the rules the panel SHOWS. Levels 2 and 3 have lies:
# the shown rules are false, the "glitch" line is the truth (shown once,
# briefly, after the player's first death in that level).

const DATA := [
	{
		"rules": [
			"Arrow keys or WASD move you one tile.",
			"Walls block you.",
			"Reach the green exit.",
		],
		"controls_lie": false,
		"glitch": "",
		"map": [
			"##########",
			"#P.......#",
			"#..####..#",
			"#..#.....#",
			"#..#..X..#",
			"#........#",
			"##########",
		],
	},
	{
		"rules": [
			"Red tiles kill you. Do not step on them.",
			"Grey tiles with an X are safe.",
			"Reach the green exit.",
		],
		"controls_lie": false,
		"glitch": "RED IS SAFE. THE GREY Xs KILL.",
		"map": [
			"##########",
			"#P..s....#",
			"#.rrrrr..#",
			"#....s..X#",
			"#.s......#",
			"#........#",
			"##########",
		],
	},
	{
		"rules": [
			"Arrow keys move you one tile.",
			"WASD is disabled.",
			"Reach the green exit.",
		],
		"controls_lie": true,
		"glitch": "YOUR ARROWS ARE MIRRORED. USE WASD.",
		"map": [
			"##########",
			"#P.#.....#",
			"#..#.###.#",
			"#....#...#",
			"#.##.#.#.#",
			"#....#..X#",
			"##########",
		],
	},
]
