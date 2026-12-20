extends Control
## Palette and 13-pixel badges shared by the Field Journal and the unlock banner.
const FONT := preload("res://assets/fonts/yukipixels_bold_pixels/BoldPixels.ttf")
const INK := Color("29263e")
const PAPER := Color("fff1cf")
const CARAMEL := Color("b66241")
const GOLD := Color("ffbe37")
const WHITE := Color("fffff1")
const MUTE := Color("afaec4")
const TEAL := Color("124045")
const COLORS := {
	"#": INK, "Y": GOLD, "C": WHITE, "R": Color("f45f43"), "O": Color("e9913a"),
	"V": Color("a269f3"), "B": Color("4e8bd8"), "A": Color("78f1cc"), "G": Color("1aa988"),
	"P": Color("ff90b7"), "S": Color("93dfff"), "D": Color("a35249")
}
const ART := {
	"collector": [
		"..#########..", "###CYYYYYO###", "#Y#CYCCYYO#Y#", "#O#CYCCYYO#O#",
		".##YCCCCYO##.", "..#YYCCYOO#..", "...#YYYYO#...", "....##O##....",
		".....#Y#.....", "....#CYO#....", "..#########..", "..#VRYYYRV#..",
		"..#########..",
	],
	"fool": [
		".###.....###.", "#RRR#####RRR#", "#RCRRRRRRRCR#", "#ORROOOOORRO#",
		".#OCCOOOCCO#.", "#OCRRCCCRRCO#", "#CCR#CRC#RCC#", "#CCRR###RRCC#",
		".##CC###CC##.", "...##YYY##...", "...#YCYYY#...", "...#YYYOY#...",
		"....#####....",
	],
	"stomp": [
		"..#######....", "..#SSSSS#....", "..#######....", "..#RROOR#....",
		"..#CCRRR##...", "..#RRCCRCR##.", ".#RRRRRRRRRR#", ".#CCCCCCCCCC#",
		"..##########.", "Y.....Y.....Y", ".Y..#####..Y.", "...#BSCSS#...",
		"...#######...",
	],
	"dance": [
		".............", "......#######", ".....#PCCCCC#", "....#PPPPPPP#",
		"....#PP####P#", "..Y.#P#...#P#", ".YCY#P#..##P#", "..Y.#P#.#VPP#",
		"..###P#.#VVV#", ".#VPPP#..###.", ".#VVVV#......", "..####.......",
		".............",
	],
	"terminator": [
		"....#####....", "..##SSSSS##..", ".#SSCCSSSBB#.", ".#SBSSSSSBB#.",
		"#BBBBBBBBBBB#", "#RRR##B##RRR#", ".###SSBSS###.", "...#SSSSB#...",
		"..#B#####B#..", "..#S#C#C#S#..", "..#B#C#C#B#..", "...#######...",
		".............",
	],
	"debt": [
		".#######.....", "#CCCCCCC#....", "#CRCRCCC####.", "#CRRR#CCCCCC#",
		"#CCRC#CC##CC#", "#CCCC#C####C#", "#CCCC#CC##CC#", "#CCCC#C####C#",
		"#CCCC#CC##CC#", ".#####CCCCCC#", ".....#CCCCCC#", "......######.",
		".............",
	],
	"hoodie": [
		"...#######...", "..#VVPPPVV#..", ".#VV#####VV#.", "#VV#DDDDD#VV#",
		"#VY#######YV#", "#VVYVVVVVYVV#", "#VVVYYYYYVVV#", "#V#VV#Y#VV#V#",
		"#V#V#YCY#V#V#", "#V#VV#Y#VV#V#", "###VVVVVVV###", "..#########..",
		".............",
	],
	"stars": [
		"...A.........", "..ACA.....Y..", "...A..Y......", ".....#Y#.....",
		".....#C#.....", "..###YCY###..", ".#YYCCCCYYY#.", "..##YCCYY##..",
		"....#YCY#....", "...#YY#YY#...", "...#Y#.#Y#...", "....#...#....",
		".............",
	],
	"perfect": [
		"..###.###....", ".#RCC#RCR#...", "#RCCRRRRRR#..", "#RRRRRRRRR#..",
		"#RRRRRRRRR#..", ".#RRRRRRR#...", "..#RRRRR#....", "...#RRR#..Y..",
		"....#R#..YCY.", ".....#....Y..", "..#######....", ".#YYYYYYY#...",
		"..#######....",
	],
	"sweep": [
		"..Y...Y...Y..", ".#Y#.#Y#.#Y#.", ".#CY#YCY#YC#.", ".#YYYYYYYYY#.",
		"..#########..", ".##BBBBBBB##.", "#BSSSSSSSSBB#", "#BSCCCCCCCSB#",
		"#BSCC#CC#CSB#", "#BSCCCCCCCSB#", ".##BBBBBBB##.", "..##D###D##..",
		"..###...###..",
	],
	"sky": [
		".......A.....", "......ACA....", ".......A..Y..", "...Y.....YCY.",
		"..YCY.....Y..", "...Y.####....", "....#CCCC#...", "..##CCCCCC##.",
		".#CCCCCCCCCC#", ".#CSSSSSSSSC#", "..##SS##SS##.", "....##..##...",
		".............",
	],
	"closet": [
		"..#########..", ".#YYYYYYYYY#.", ".#D#DD#DD#D#.", ".#D#DD#DD#D#.",
		".##A##B##P##.", ".#AAA#BB#PPP#", "#AAAA#BB#PPP#", "#AGGA#SB#PRP#",
		"##AG##SB##PP#", ".#AA##BB##PP#", ".###########.", ".DD.......DD.",
		".............",
	],
	"heart": [
		"..###...###..", ".#RCR#.#RRR#.", "#RCCCR#RRRRR#", "#RCRRRRRRRRR#",
		"#RRRRRRRRRRD#", "#RRRRRRRDDD##", ".#RRRRRD##A#.", "..#RRDD#AAAA#",
		"...#DDD#AAAA#", "....#D###GA#.", ".....#...##..", ".............",
		".............",
	],
	"ferry": [
		".............", "....#####....", "...#SSCCS#...", "..#SSSSSSS#..",
		"..#BSCSSCS#..", "..#BSCSSCS#..", ".##BBBBBBB##.", "#CC##CCC##CC#",
		"#BBBBBBBBBBB#", ".#DD#DDD#DD#.", "..##.###.##..", ".SS..SSS..SS.",
		"BSSBBSSSBBSSB",
	],
	"bat": [
		"..Y.......Y..", ".............", ".###########.", "#SSSSSSSSSSS#",
		"#VSS#####SSV#", ".#V#DOOOD#V#.", "..##DCOCO##..", "...#DCOCO#...",
		"....#DDD#....", ".....###.....", ".A.........A.", "SSS.......SSS",
		".............",
	],
	"finish": [
		"..##.........", ".#YY#........", "..##.####....", "..#C#RRRR###.",
		"..#C#RCCRRRR#", "..#C#RRRRRRR#", "..#C#####RRR#", "..#C#....###.",
		"..#C#........", "..#C#........", "..#C#........", ".#####.......",
		"#GGGGG#......",
	],
	"coins": [
		"....#####....", "..##YYYYY##..", ".#YCCCCYYYY#.", ".#YCYYYYYYO#.",
		"#YCCYYOOYYYO#", "#YCYYOYYOYYO#", "#YYYYOYYOYYO#", "#YYYYYOOYYYO#",
		".#YYYYYYYYO#.", ".#OYYYYYYOO#.", "..##OOOOO##..", "....#####....",
		".............",
	],
	"heist": [
		"..#########..", ".#YOODODDOY#.", "#YOOOOOOOOOY#", "#YOOO###OOOY#",
		"#############", "#YCCC#Y#CCCY#", "#YYY#####YYY#", "#OOO#Y#Y#OOO#",
		"#DDD#YYY#DDD#", "#DOOD###DOOD#", "#YDDDDDDDDDY#", ".###########.",
		".............",
	],
	"fare": [
		".........###.", ".....####YO#.", "..###YYOYOYO#", ".#OY#YYY#YYY#",
		".#YYY#YYY#YY#", "#OYOYY#Y#YY#.", ".#YYOYY#Y##..", ".#YY#OY##....",
		"..#YY##..S...", "..###...SSS..", ".SSS....S....", ".S...........",
		".............",
	],
	"swim": [
		"......S......", ".....#S#..S..", "....#SS#.....", "...#SCS#.....",
		"..#SCCSS#....", "..#SCSSSB#...", ".#SSSSSSSB#..", ".#SBBSSSBB#..",
		"..#BBBBBB#...", "...######...S", ".SS..SSS..SS.", "BSSBBSSSBBSSB",
		".............",
	],
	"cards": [
		".....#####...", "....#SSSSS#..", "....#SSC#S#..", "....#BSSSSYY#",
		"....#AASSB#..", "...#BGGGB#...", "..#SSBBBBS#..", ".#SBBSSSSS#..",
		"#BBSSSSSSB#..", "###BBBBBB#...", "...##Y#Y#....", "....YY.YY....",
		".............",
	],
}


func box(x: int, y: int, w: int, h: int, color: Color) -> void:
	draw_rect(Rect2(x, y, w, h), color)


func panel(x: int, y: int, w: int, h: int, color: Color, edge: Color = INK) -> void:
	box(x + 3, y, w - 6, h, edge)
	box(x, y + 3, w, h - 6, edge)
	box(x + 2, y + 3, w - 4, h - 6, color)
	box(x + 3, y + 2, w - 6, h - 4, color)


func text_at(x: int, y: int, message: String, color: Color = INK, height: int = 16) -> void:
	draw_string(FONT, Vector2(x, y), message, HORIZONTAL_ALIGNMENT_LEFT, -1, height, color)


func badge(id: String, x: int, y: int, locked: bool = false, pixel: int = 2) -> void:
	var rows: Array = ART[id]
	for v in rows.size():
		var line: String = rows[v]
		for u in line.length():
			if line[u] == ".":
				continue
			var color: Color = COLORS[line[u]]
			if locked:
				color = INK.lerp(MUTE, color.get_luminance() * 0.6 + 0.22)
			box(x + u * pixel, y + v * pixel, pixel, pixel, color)
