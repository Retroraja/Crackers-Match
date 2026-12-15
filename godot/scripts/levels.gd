# Area 1 levels 1-10, same boards as the web build (levels28.js, 15 Nov 2026).
# Area 1 = levels 1-30 (factory at 30), Area 2 = 31-60 (Ghilli Crackers shop), Area 3 = 61-80 (order room). Hard (2 diyas): 10 and every 5th level
#   from 15. New cabinets: 15 bottles (B), 20 cups (U), 25 kaapi (Q).
# Map letters: . cracker   # no cell   c crate   w 2-hit crate   g gold floor
#   breakables (18 Nov): p clay pot  s soda  n coconut  m matchbox stack  e newspaper  b bangles  f gift wrap  d diya stack
#   (one breakable type per level, one cabinet type per level; moves cut 30% / Hard 15% on 18 Nov)
#   x crate on gold   X 2-hit crate on gold   o hidden hole   K/k sweet-shop cabinet 2x2 (B bottles, U cups, Q kaapi)
#   1 Rocket   2 Bomb   3 Colour Matchbox   4 Ground Chakra (placed at the start)
extends RefCounted
class_name Levels

const C3 := [0, 1, 2]
const C4 := [0, 1, 2, 5]

static func base() -> Array:
	return [
		{"name": "Crate Start", "moves": 20, "colors": C3, "luck": 0.5,
		 "rows": ["##....##", "#......#", "........", "........", "........", "........", "........", ".cccccc.", "..cccc.."]},
		{"name": "Rocket Lesson", "moves": 18, "colors": C3, "luck": 0.5, "teach": "rocket", "intro": ["rocket"],
		 "rows": ["........", "........", "........", "........", "........", "cccccccc", "cccccccc", "cccccccc", "########"]},
		{"name": "Hidden Hole", "moves": 20, "colors": C3, "luck": 0.5, "teach": "line5", "intro": ["hole"],
		 "rows": ["........", "........", "........", "cccccccc", "ccoooocc", "ccoooocc", "ccoooocc", "cccccccc", "########"]},
		{"name": "Gold Floor", "moves": 14, "colors": C3, "luck": 0.5, "intro": ["gold"],
		 "rows": ["........", "........", "..1.....", "gggggggg", "gggggggg", "gggggggg", "#gggggg#", "##gggg##", "###gg###"]},
		{"name": "Chakra Lesson", "moves": 13, "colors": C3, "luck": 0.5, "teach": "square", "intro": ["chakra"],
		 "rows": ["........", "........", "........", "........", "cc....cc", "cc....cc", "cccccccc", "cccccccc", "########"]},
		{"name": "Gold Under Crates", "moves": 14, "colors": C3, "luck": 0.5,
		 "rows": ["........", "........", ".....2..", "gggxxggg", "ggxxxxgg", "gxxxxxxg", "xxxxxxxx", "gggggggg", "gggggggg"]},
		{"name": "Dig Down", "moves": 18, "colors": C3, "luck": 0.5, "intro": ["wood"],
		 "rows": ["........", "........", "..1.....", "........", "........", "xxxxxxxx", "xxxxxxxx", "xxxxxxxx", "XxxXXxxX"]},
		{"name": "Plus Board", "moves": 18, "colors": C3, "luck": 0.5, "teach": "lshape", "intro": ["atom"],
		 "rows": ["........", "........", "........", "cccccc2c", "c2cccccc", "cccccccc", "##cccc##", "##c2cc##", "##cccc##"]},
		{"name": "First Cabinets", "moves": 18, "colors": C3, "luck": 0.5, "intro": ["cab"],
		 "rows": ["........", "........", "....1...", "........", "cccccccc", "xxKkKkxx", "xxkkkkxx", "xxxxxxxx", "cccccccc"]},
		{"name": "Opening Blast", "moves": 24, "colors": C4, "luck": 0.34, "ltype": "h", "combo": {"r": 1, "c": 3, "dr": 0, "dc": 1},
		 "rows": ["........", "...31...", "........", "xKkggKkx", "xkkggkkx", "cccccccc", "........", "XxxxxxxX", "xxXxxXxx"]},
		# ---------------- Area 2: Bunder Street, Chennai (levels 11-25)
		{"name": "Shop Floor", "moves": 17, "colors": C4, "luck": 0.45, "intro": ["pot"],
		 "rows": ["........", "........", "........", "........", "pppppppp", "ppppcccc", "cwcwwcwc", "cccccccc", "########"]},
		{"name": "Gold Aisle", "moves": 17, "colors": C4, "luck": 0.45,
		 "rows": ["........", "...gg...", "...gg...", "ppggggpp", "ppggggpp", "pggggggp", "gggggggg", "gggggggg", "gggggggg"]},
		{"name": "Box Stack", "moves": 18, "colors": C4, "luck": 0.42,
		 "rows": ["........", "........", "..1..1..", "........", "wwwwwwww", "cccccccc", "wwwwwwww", "cccccccc", "cccccccc"]},
		{"name": "Diamond", "moves": 15, "colors": C4, "luck": 0.42,
		 "rows": ["###..###", "##....##", "#......#", "...pp...", "..pppp..", "..pppp..", "#ppppp.#", "##pppp##", "###..###"]},
		{"name": "Bottle Shop", "moves": 21, "colors": C4, "luck": 0.34, "ltype": "h", "intro": ["cab_bottles"],
		 "rows": ["##.....##", "##.....##", "##.....##", "Bk.....Bk", "kkxXxXxkk", "BkXxXxXBk", "kkgggggkk", "Bkg...gBk", "kkgggggkk"]},
		{"name": "Twin Towers", "moves": 18, "colors": C4, "luck": 0.4,
		 "rows": ["........", "........", "cc....cc", "cc....cc", "xx....xx", "xx....xx", "XX.11.XX", "XXggggXX", "XXggggXX"]},
		{"name": "Wall Shelves", "moves": 18, "colors": C4, "luck": 0.4,
		 "rows": ["........", "........", "pppppppp", "........", "pppppppp", "........", "pppppppp", "ppppcccc", "cccccccc"]},
		{"name": "Gold Rush", "moves": 18, "colors": C4, "luck": 0.4, "intro": ["soda"],
		 "rows": ["........", "...3....", "gggggggg", "gsgssgsg", "gggggggg", "sgsggsgs", "gggggggg", "sggggggs", "XXggggXX"]},
		{"name": "Cabinet Corners", "moves": 20, "colors": C4, "luck": 0.38,
		 "rows": ["........", "........", "KkxxxxKk", "kkxccxkk", "xxccccxx", "xxccccxx", "KkxccxKk", "kkxxxxkk", "cccccccc"]},
		{"name": "Tea Cups", "moves": 23, "colors": C4, "luck": 0.34, "ltype": "h", "intro": ["cab_cups"],
		 "rows": ["........", "........", "........", "XXXXXXXX", "xUkXxUkX", "xkkXxkkX", "XXXXXXXX", "gggggggg", "gggggggg"]},
		{"name": "Hourglass", "moves": 17, "colors": C4, "luck": 0.38,
		 "rows": ["........", "#......#", "##....##", "###..###", "###..###", "##ssss##", "#ssssss#", "sssssssc", "wwwwwwww"]},
		{"name": "Gold Vault", "moves": 21, "colors": C4, "luck": 0.36,
		 "rows": ["........", "........", "........", "XXXXXXXX", "XXXXXXXX", "xxxxxxxx", "xxxxxxxx", "########", "########"]},
		{"name": "Checkerboard", "moves": 20, "colors": C4, "luck": 0.36, "intro": ["coco"],
		 "rows": ["........", "........", "nnnnnncw", "wcwcwcwc", "cwcwcwcw", "wcwcwcwc", "gggggggg", "gggggggg", "########"]},
		{"name": "Sweet Shop", "moves": 21, "colors": C4, "luck": 0.36,
		 "rows": ["........", "....4...", "KkKkKkKk", "kkkkkkkk", "........", "KkKkKkKk", "kkkkkkkk", "xxxxxxxx", "xxxxxxxx"]},
		{"name": "Kaapi Corner", "moves": 23, "colors": C4, "luck": 0.32, "ltype": "h", "intro": ["cab_kaapi"],
		 "rows": ["........", "........", "XXQkQkXX", "XXkkkkXX", "xXxXxXxX", "XxQkQkXX", "XxkkkkXX", "gggggggg", "gggggggg"]},
		# ---------------- levels 26-60 (17-18 Nov): generated from board patterns; Hard every 5th level
		{"name": "Diwali Lights", "moves": 20, "colors": C4, "luck": 0.42,
		 "rows": ["........", "........", "KkKkKkKk", "kkkkkkkk", "........", "....KkKk", "....kkkk", "xxxxxxxx", "xxxxxxxx"]},
		{"name": "Sparkler Lane", "moves": 19, "colors": C4, "luck": 0.42,
		 "rows": ["..1..2..", "#......#", "##....##", "###..###", "##pppp##", "#pppppp#", "pppppppp", "pppppXXx", "gggggggg"]},
		{"name": "Flowerpot Row", "moves": 21, "colors": C4, "luck": 0.41,
		 "rows": ["........", "........", "........", "cccccccc", "cccccccc", "gggggggg", "xxxxxxxx", "xxxxxxxx", "gggggggg"]},
		{"name": "Rocket Road", "moves": 20, "colors": C4, "luck": 0.41,
		 "rows": ["........", "........", "....KkKk", "....kkkk", "xxxxxxxx", "Kk....Kk", "kk....kk", "gggggggg", "gggggggg"]},
		{"name": "Grand Finale", "moves": 23, "colors": C4, "luck": 0.36, "ltype": "h",
		 "rows": ["###..###", "##....##", "#......#", "...nn...", "..nnnn..", ".nnnXxn.", "..nXxn..", "#..nn..#", "##gggg##"]},
		{"name": "Bijili Box", "moves": 20, "colors": C4, "luck": 0.4,
		 "rows": ["........", "........", "ww....ww", "cc....cc", "xx....xx", "XX.gg.XX", "XXggggXX", "XXggggXX", "XXggggXX"]},
		{"name": "Atom Alley", "moves": 21, "colors": C4, "luck": 0.4,
		 "rows": ["...##...", "...##...", "...##...", "ppp##ppp", "ppp##ppp", "ggg##ggg", "pgp##pgp", "ggg##ggg", "ggg##ggg"]},
		{"name": "Garland Gate", "moves": 20, "colors": C4, "luck": 0.39,
		 "rows": ["..1..2..", "........", "KkKkKkKk", "kkkkkkkk", "........", "Kk..Kk..", "kk..kk..", "xxxxxxxx", "xxxxxxxx"]},
		{"name": "Lantern Lane", "moves": 19, "colors": C4, "luck": 0.39, "intro": ["match"],
		 "rows": ["........", "#......#", "##....##", "###..###", "##mmmm##", "#cwwwwc#", "cxxxxxxc", "xXXXXXXx", "gggggggg"]},
		{"name": "Grand Finale", "moves": 23, "colors": C4, "luck": 0.34, "ltype": "h",
		 "rows": ["........", "........", "........", "mmmmmmmm", "mmcwcwcw", "gggggggg", "xXxXxXxX", "xXxXxXxX", "gggggggg"]},
		{"name": "Bunder Street", "moves": 20, "colors": C4, "luck": 0.38,
		 "rows": ["..1..2..", "........", "Kk....Kk", "kk....kk", "xxxxxxxx", "....KkKk", "....kkkk", "gggggggg", "gggggggg"]},
		{"name": "Parrys Corner", "moves": 18, "colors": C4, "luck": 0.38,
		 "rows": ["###..###", "##....##", "#......#", "...cc...", "..cxxc..", ".cxXXxc.", "..cxxc..", "#..cc..#", "##gggg##"]},
		{"name": "Cracker Crates", "moves": 20, "colors": C4, "luck": 0.37,
		 "rows": ["........", "........", ".#....#.", "pp.pp.pp", "pp#pp#pp", "pp.gg.pp", "pp#gg#pp", "pXggggXX", "XXggggXX"]},
		{"name": "Shutter Up", "moves": 21, "colors": C4, "luck": 0.37, "intro": ["news"],
		 "rows": ["..1..2..", "........", "eeeeeecw", "wcwcwcwc", "gggggggg", "xgxgxgxg", "gxgxgxgx", "gggggggg", "########"]},
		{"name": "Fresh Paint", "moves": 23, "colors": C4, "luck": 0.32, "ltype": "h",
		 "rows": ["........", "........", "KkKkKkKk", "kkkkkkkk", "........", "KkKkKkKk", "kkkkkkkk", "xXxXxXxX", "xXxXxXxX"]},
		{"name": "Tube Light", "moves": 19, "colors": C4, "luck": 0.36,
		 "rows": ["........", "#......#", "##....##", "###..###", "##eeee##", "#eeeeee#", "exxxxxxc", "xXXXXXXx", "gggggggg"]},
		{"name": "Counter Top", "moves": 21, "colors": C4, "luck": 0.36,
		 "rows": ["....####", ".....###", "......##", ".......#", "pppppppp", "pppppppp", "#ggggggg", "##ppXXXX", "###ggggg"]},
		{"name": "Shelf Stack", "moves": 20, "colors": C4, "luck": 0.35,
		 "rows": ["........", "........", "Kk..Kk..", "kk..kk..", "xxxxxxxx", "..KkKk..", "..kkkk..", "gggggggg", "gggggggg"]},
		{"name": "Display Rack", "moves": 18, "colors": C4, "luck": 0.35, "intro": ["bangle"],
		 "rows": ["###..###", "##....##", "#......#", "...bb...", "..bxxb..", ".bxXXxb.", "..bxxb..", "#..bb..#", "##gggg##"]},
		{"name": "Striped Awning", "moves": 23, "colors": C4, "luck": 0.3, "ltype": "h",
		 "rows": ["........", "........", "bb....bb", "bb....bb", "bb....bb", "bb.gg.bb", "bbggggbb", "bbggggbb", "XXggggXX"]},
		{"name": "Marigold", "moves": 21, "colors": C4, "luck": 0.34,
		 "rows": ["........", "........", "cwcwcwcw", "wcw##cwc", "gg####gg", "xg####gx", "gxg##gxg", "gggggggg", "########"]},
		{"name": "Lantern Glow", "moves": 20, "colors": C4, "luck": 0.34,
		 "rows": ["........", "........", "KkKkKkKk", "kkkkkkkk", "........", "..KkKk..", "..kkkk..", "xxxxxxxx", "xxxxxxxx"]},
		{"name": "Thatha’s Photo", "moves": 19, "colors": C4, "luck": 0.33,
		 "rows": ["#..#.##.", "#..#..#.", "#.....#.", "........", "pppppppp", "pppppppp", "pppppppp", "pppppppx", "gggggggg"]},
		{"name": "Big City", "moves": 21, "colors": C4, "luck": 0.33, "intro": ["gift"],
		 "rows": ["........", "........", "........", "ffffffcc", "wwwwwwww", "gggggggg", "xxxxxxxx", "XXXXXXXX", "gggggggg"]},
		{"name": "Busy Bazaar", "moves": 23, "colors": C4, "luck": 0.28, "ltype": "h",
		 "rows": ["........", "........", "KkKk..Kk", "kkkk..kk", "xXxXxXxX", "....KkKk", "....kkkk", "gggggggg", "gggggggg"]},
		{"name": "Night Market", "moves": 18, "colors": C4, "luck": 0.32,
		 "rows": ["##1..2##", "##....##", "#......#", "...ff...", "..fxxf..", ".fxXXxf.", "..fxxf..", "#..fc..#", "##gggg##"]},
		{"name": "Festival Rush", "moves": 20, "colors": C4, "luck": 0.32,
		 "rows": ["........", "........", "wwwwwwww", "cccccccc", "###..###", "###..###", "#XXggXX#", "XXggggXX", "XXggggXX"]},
		{"name": "Gift Boxes", "moves": 21, "colors": C4, "luck": 0.31, "intro": ["dstack"],
		 "rows": ["........", "........", "dddddddd", "ddwcwcwc", "gggggggg", "xgxgxgxg", "gxgxgxgx", "gggggggg", "########"]},
		{"name": "Sweet Treats", "moves": 20, "colors": C4, "luck": 0.31,
		 "rows": ["..1..2..", "........", "KkKkKkKk", "kkkkkkkk", "........", "....KkKk", "....kkkk", "xxxxxxxx", "xxxxxxxx"]},
		{"name": "Ghilli Opening", "moves": 23, "colors": C4, "luck": 0.26, "ltype": "h",
		 "rows": ["........", "#......#", "##....##", "###pp###", "##pppp##", "#pppppp#", "pppppppp", "pppppppp", "gggggggg"]},
		{"name": "Lucky Star", "moves": 21, "colors": C4, "luck": 0.3,
		 "rows": ["###..###", "##....##", "#......#", "dddddddd", "dddddddd", "gggggggg", "dxxxxxxx", "XXXXXXXX", "gggggggg"]},
		{"name": "Silver Rain", "moves": 20, "colors": C4, "luck": 0.3,
		 "rows": ["..1..2..", "........", "..KkKk..", "..kkkk..", "xxxxxxxx", "....KkKk", "....kkkk", "gggggggg", "gggggggg"]},
		{"name": "Golden Sky", "moves": 18, "colors": C4, "luck": 0.29,
		 "rows": ["........", "........", "ccc##ccc", "cxc##cxc", "xXx##xXx", "cxc##cxc", "ccc##ccc", "gg....gg", "gggggggg"]},
		{"name": "Mega Blast", "moves": 20, "colors": C4, "luck": 0.29,
		 "rows": ["........", "........", "pp....pp", "pp....pp", "pp....pp", "pp.gg.pp", "ppggggpp", "ppggggXX", "XXggggXX"]},
		{"name": "Ghilli Night", "moves": 23, "colors": C4, "luck": 0.24, "ltype": "h",
		 "rows": ["........", "........", "ssssssss", "ssssssss", "gggggggg", "sgsgsgsg", "gsgsgsgs", "gggggggg", "########"]},
		# ---------------- Area 3: Busy Days at GHILLI, the order room (levels 61-80, 23 Nov). Hard 65/70/75, Super Hard 80,
		#   a breather (3 colours) after each Hard. About one board in three has a new shape (islands, pillars, ring...).
		{"name": "Back Room Door", "moves": 19, "colors": C4, "luck": 0.0,
		 "rows": ["........", "........", "........", "pppppppp", "pppppppp", "cccccccc", "wwwwwwww", "gggggggg", "gggggggg"]},
		{"name": "Phone Rings", "moves": 20, "colors": C4, "luck": 0.0,
		 "rows": ["........", "........", "QkQkQkQk", "kkkkkkkk", "........", "xxxxxxxx", "XxXxXxXx", "gggggggg", "########"]},
		{"name": "Order Book", "moves": 20, "colors": C4, "luck": 0.0,
		 "rows": ["........", "........", "ssssssss", "sss##sss", "ss####ss", "gg####gg", "ggg##ggg", "gggggggg", "XXXXXXXX"]},
		{"name": "Carton Stack", "moves": 20, "colors": C4, "luck": 0.0,
		 "rows": ["........", "........", "..1.....", "wwwwwwww", "cccccccc", "wwwwwwww", "xxxxxxxx", "XXXXXXXX", "gggggggg"]},
		{"name": "Rush Hour", "moves": 23, "colors": C4, "luck": 0.0, "ltype": "h",
		 "rows": ["...##...", "...##...", "eee##eee", "eee##eee", "eXe##eXe", "ggg##ggg", "XXX##XXX", "ggg##ggg", "ggg##ggg"]},
		{"name": "Tea Break", "moves": 20, "colors": C3, "luck": 0.0,
		 "rows": ["........", "........", "........", "UkUkUkUk", "kkkkkkkk", "cccccccc", "gggggggg", "########", "########"]},
		{"name": "Brown Paper", "moves": 20, "colors": C4, "luck": 0.0,
		 "rows": ["........", "........", "..#..#..", "nn#nn#nn", "nn....nn", "..#..#..", "gg#gg#gg", "xxxxxxxx", "gggggggg"]},
		{"name": "String & Tape", "moves": 20, "colors": C4, "luck": 0.0,
		 "rows": ["........", "........", "mmmmmmmm", "mcmcmcmc", "gggggggg", "xgxgxgxg", "gxgxgxgx", "gggggggg", "########"]},
		{"name": "Gift Wrap", "moves": 20, "colors": C4, "luck": 0.0,
		 "rows": ["#.##.#.#", "#..#...#", "#......#", "........", "ffffffff", "ffffffff", "gggggggg", "xxxxxxxx", "XXXXXXXX"]},
		{"name": "Big Order", "moves": 26, "colors": C4, "luck": 0.0, "ltype": "h",
		 "rows": ["##.....##", "##.....##", "Bk.....Bk", "kkxxxxxkk", "BkXxXxXBk", "kkgggggkk", "Bkg...gBk", "kkgggggkk", "##.....##"]},
		{"name": "Bill Desk", "moves": 19, "colors": C3, "luck": 0.0,
		 "rows": ["........", "........", "........", "bbbbbbbb", "bbbbbbbb", "gggggggg", "gggggggg", "########", "########"]},
		{"name": "Weighing Scale", "moves": 21, "colors": C4, "luck": 0.0,
		 "rows": ["....####", ".....###", "......##", "dddddddd", "dddddddd", "gggggggg", "#xxxxxxx", "##XXXXXX", "###ggggg"]},
		{"name": "Sand Buckets", "moves": 21, "colors": C4, "luck": 0.0,
		 "rows": ["........", "........", "pppppppp", "pppppppp", "###..###", "###..###", "##gggg##", "#xxxxxx#", "XXggggXX"]},
		{"name": "Fire Drill", "moves": 21, "colors": C4, "luck": 0.0,
		 "rows": ["........", "....4...", "KkKkKkKk", "kkkkkkkk", "........", "KkKkKkKk", "kkkkkkkk", "XXXXXXXX", "gggggggg"]},
		{"name": "Delivery Cycle", "moves": 23, "colors": C4, "luck": 0.0, "ltype": "h",
		 "rows": ["........", "........", "ssssssss", "sss##sss", "sx####xs", "gg####gg", "xxg##gxx", "gggggggg", "XXxxxxXX"]},
		{"name": "Carrier Loaded", "moves": 19, "colors": C3, "luck": 0.0,
		 "rows": ["........", "........", "........", "cccccccc", "cccccccc", "xxxxxxxx", "gggggggg", "gggggggg", "########"]},
		{"name": "Parcel Tags", "moves": 21, "colors": C4, "luck": 0.0,
		 "rows": ["........", "........", ".#....#.", "ff.ff.ff", "ff#ff#ff", "ff.gg.ff", "ff#gg#ff", "XXggggXX", "XXggggXX"]},
		{"name": "Orders Pile Up", "moves": 21, "colors": C4, "luck": 0.0,
		 "rows": ["...##...", "...##...", "...##...", "Uk.##.Uk", "kk.##.kk", "xxx##xxx", "XXX##XXX", "gggggggg", "gggggggg"]},
		{"name": "Night Shift", "moves": 21, "colors": C4, "luck": 0.0,
		 "rows": ["#..#.##.", "#..#..#.", "#.....#.", "eeeeeeee", "eeeeeeee", "gggggggg", "xxxxxxxx", "XXXXXXXX", "gggggggg"]},
		{"name": "Busy Days", "moves": 24, "colors": C4, "luck": 0.0, "ltype": "s",
		 "rows": ["........", "........", "dddddddd", "ddd##ddd", "dX####Xd", "XX####XX", "gXX##XXg", "gggggggg", "XXXXXXXX"]},
	]


# ================================================================== 25 Nov build (docs/plans.md NEXT BUILD LIST)
# Only what the list says changes; every existing goal stays as it is.
#   v potli bag, t pambaram (bring down, goal 3 each). "portal": [[r_out, c_out, r_in, c_in], ...]
#   "blast": {colour: n} = extra goal "Blast n crackers of that colour" (about 1 level in 5).
const COLNAME := ["red", "blue", "green", "yellow", "purple", "teal"]   # 5 Dec: kind 5 is the soft teal canister (was orange)
# 7 Dec: OPEN BOARDS - his "hand tied" complaint (claude/plan-balance-combos-5dec.md). Generated by tools/open_boards.py
# from the final boards: same obstacles (same goals) stacked up from the bottom of each column so every free cell
# refills from the top, a different skyline shape each level, an open square >= 4x4 (5x5 on 1-10, 3x3 where the board
# shape is split), free space >= 50% (60% on 1-10). Too-packed boards: two 1-hit crates -> one 2-hit crate; a few
# levels lost 1-4 cabinets or 2-6 breakables. Portal boards (28, 46, 71) and boards 9, 82 unchanged.
const OPEN_ROWS := {
	3: ["........", "........", "........", "........", "wwooooww", "wwooooww", "ccoooocc", "cccccccc", "########"],
	5: ["........", "........", "c.......", "cc......", "ccc.....", "ccccc...", "cccccc..", "ccccccc.", "########"],
	6: ["........", "........", "..v..2v.", "gggggggg", "gggggggg", "xxggxxgg", "xxggxxgg", "xxggxxgg", "xxxxxxxx"],
	7: ["........", "........", "..1.....", "........", "........", "ggXXXxxX", "ggxXXxxx", "XXxxxxxx", "xxxxxxxx"],
	8: ["........", "........", "ww......", "cc2...2.", "ccw2....", "ccww..c.", "##www.##", "##ccww##", "##cccc##"],
	10: ["........", "...31...", "........", "g..gg..g", "X..gg..X", "Kk....Kk", "kkw..wkk", "XxXXXXxx", "XxxxXxXx"],
	13: ["...##...", "...##...", "ww1##1..", "ccw##...", "ccc##...", "wwc##w..", "www##c..", "www..cww", "www..wcc"],
	14: ["###..###", "##....##", "#......#", "........", ".p......", "ppp..ppp", "#pppppp#", "##pppp##", "###pp###"],
	17: ["........", "........", "..#..#..", "..#..#..", "ww#..#ww", "pp....ww", "pp....pp", "pp....pp", "pppppppp"],
	18: ["........", "...3....", "gggggggg", "gsg..gsg", "gggggggg", "sgsggsgs", "gggggggg", "sggggggs", "XXggggXX"],
	19: ["........", "........", "..gggg..", "..X..g.w", "gXw.w.gX", "gXwww.XX", "wcxwcXwc", "KkxxxxKk", "kkcccckk"],
	20: ["........", "........", "........", "gggggggg", "gUkggUkg", "XkkggkkX", "xXXggXXX", "XxxXXXXX", "XXXxXXXX"],
	21: ["........", "#......#", "##...w##", "###..###", "###.w###", "##.wwc##", "#.wwsss#", ".wsssss.", "wsssssss"],
	22: ["........", "........", "........", "XXggggXX", "XXg##gXX", "XXX##gXX", "XXXXXXXX", "########", "########"],
	23: ["........", "........", "wc......", "cwwc....", "nnwc....", "nnnnwc..", "XxXxxXxX", "xXXxXxxX", "########"],
	24: ["........", "....4...", "........", "KkKk....", "kkkk....", "KkKkKk..", "kkkkkk..", "XXXXXXXg", "xxxxxxxx"],
	25: ["........", "........", "gg....gg", "XX....gg", "Xxgggggg", "xXQkQkgg", "xXkkkkXX", "XXXxXXXX", "XXxXXXxX"],
	26: ["........", "..v..v..", "........", "....KkKk", "....kkkk", "..KkKkKk", "..kkkkkk", "XgXXxxxx", "xxxxxxxx"],
	27: ["#..#.##.", "#..#..#.", "#.1...2.", ".p.....p", ".p....pp", "pp....pp", "ppppp.pp", "pppppggg", "XXggggxg"],
	30: ["###..###", "##....##", "#......#", "........", ".n......", "nnnngg..", "nnngg...", "#nnnnnn#", "##XxXx##"],
	33: ["..1..2..", "........", "........", "KkKk....", "kkkk....", "KkKkKk..", "kkkkkk..", "xxxxxxXg", "xxxxxxXX"],
	34: ["........", "#......#", "##....##", "###..###", "##....##", "#mmmm..#", ".XXXXXx.", "xxxxxxxX", "xXXXXxxx"],
	35: ["........", "........", "mm......", "mm....mm", "mm....mm", "xXggggxX", "xXggggxX", "xXxXggxX", "xXxXxXxX"],
	37: ["###..###", "##....##", "#......#", "........", "...gg.c.", "..ggggcc", "c..gxccc", "#cccwwc#", "##xxxx##"],
	38: ["........", "........", "p#....#p", "pp....pp", "pp#..#pp", "pppggppp", "pp#gg#pp", "pXggggXX", "XXggggXX"],
	39: ["..1..2..", "........", "ee......", "eeee....", "xxgggggg", "xxxxgggg", "xXXxxggg", "xXXxXxxg", "########"],
	40: ["........", "........", "........", "Kk....Kk", "kk....kk", "KkKk..Kk", "kkkk..kk", "XXXXgXXX", "XXXXXXXX"],
	41: ["........", "#......#", "##.tte##", "###ee###", "##.eee##", "#.eeeee#", ".gggxXX.", "gggXXXxx", "gXxxxxxx"],
	43: ["........", "........", "........", "........", "gggggggg", "KkKk....", "kkkk....", "xxXXgggg", "xxxxxxgg"],
	44: ["###..###", "##....##", "#......#", "........", "...gg...", "bcgggg.c", "bbcgg.wb", "#bbbbbb#", "##xxxX##"],
	47: ["........", "........", "........", "....KkKk", "....kkkk", "..KkKkKk", "..kkkkkk", "XgXXxxxx", "xxxxxxxx"],
	48: ["#..#.##.", "#..#..#.", "#p....#p", ".p.....p", ".p.....p", "pppppppp", "pppppppp", "pppppppg", "xggggggg"],
	49: ["........", "........", "........", "..f....f", ".ff.f..f", "ggXgXggX", "XXxXxgXx", "xxXxxXxX", "XXxXXXXx"],
	51: ["##1..2##", "##....##", "#.t..t.#", "........", "...gg...", "fcggggcf", "ff.gg.ff", "#ffccwf#", "##xxXx##"],
	52: ["........", "........", "......ww", ".....www", "###..###", "###.w###", "#XXXxxx#", "XXxxxxXX", "XxXXXXXX"],
	53: ["........", "........", "dddd....", "dddd....", "xxgggggg", "xxgggggg", "Xxxxgggg", "XxXxxxgg", "########"],
	54: ["..1..2..", "........", "........", "KkKk....", "kkkk....", "KkKkKk..", "kkkkkk..", "xxxxXXXg", "xxxxxxxx"],
	55: ["........", "#......#", "##p...##", "###p.###", "##pppp##", "#pppppp#", ".pppppp.", "pppppppp", "gggggggg"],
	56: ["###..###", "##....##", "#.vddv.#", "...dd...", ".dddddd.", "gggggggg", "dXggggXX", "xxggggxX", "xxXXXXxx"],
	58: ["........", "........", "...##...", ".gc##.gc", "ggx##ggx", ".xc##.xc", "ccc##ccw", "xxccwcxx", "xxxxxxxx"],
	60: ["........", "........", "ssss....", "ssssssss", "gggggggg", "sgsgsgsg", "gsgsgsgs", "gggggggg", "########"],
	61: ["........", "........", "..t..t..", "p......p", "pp....pp", "pp....pp", "ppp..ppp", "xXXXXXXx", "xxxXXxxx"],
	62: ["........", "........", "........", "....QkQk", "....kkkk", "gggXxXxx", "ggXxXXxx", "gXxxxxxx", "########"],
	63: ["........", "........", "ssssssss", "sss##sss", "ss####ss", "gg####gg", "ggg##ggg", "XXgggggg", "XXXXXXgg"],
	64: ["........", "........", "..1.....", "........", "wwww....", "wwwwwwww", "xxxxxxxx", "XXXXXXXX", "XXXXXXXX"],
	65: ["...##...", "...##...", "eee##eee", "eee##eee", "ege##ege", "ggg##ggg", "ggg##gXg", "gggggXXX", "ggXggXXX"],
	66: ["........", "........", "Ukv..v..", "kk......", "UkUkUk..", "kkkkkk..", "xxxxxxxx", "########", "########"],
	68: ["........", "........", "mm....mm", "mmmmmmmm", "gggggggg", "gggggggg", "XXggggXX", "xxggggxx", "########"],
	69: ["#.##.#.#", "#..#...#", "#......#", ".ff.....", ".ffffff.", "ffffffff", "gggggggg", "XXXXXXgg", "xxxxXXXX"],
	72: ["....####", ".....###", "dddd..##", "dddd....", "dddd....", "xxXggggg", "#xXXgggg", "##xXXXgg", "###xxxgg"],
	73: ["........", "........", "ppp...pp", "ppp.pppp", "###pp###", "###pp###", "##gggg##", "#gXgXgg#", "XxxxxXxx"],
	74: ["........", "....4...", "........", "KkKk....", "kkkk....", "KkKk....", "kkkk....", "XXXXgggg", "XXXXXXXX"],
	75: ["........", "........", "ssssssss", "sss##sss", "sg####gs", "gg####gg", "XXg##ggg", "xxggggXX", "xxxxxxxx"],
	76: ["........", "........", "..v..v..", "........", "........", "xxxxxxxx", "xxxxxxxx", "xxxxxxxx", "########"],
	77: ["........", "........", "f#....#f", "ff....ff", "ff#..#ff", "fffggfff", "ff#gg#ff", "XXggggXX", "XXggggXX"],
	79: ["#..#.##.", "#..#..#.", "#ee.e.#.", ".ee.ee.e", ".eeeee.e", "Xggggggg", "XXXggggg", "xxXXXggg", "xxxxxxXg"],
	80: ["........", "........", "...ddddd", "..d##ddd", ".g####gd", "gg####XX", "ggg##XXX", "ggXXXXXX", "gXXXXXXX"],
	81: ["t.......", "......t.", ".......p", "pp.....p", "pp....pp", "gggggggg", "xggggggx", "xxxggxxX", "xxxxxXXX"],
	85: ["........", "........", "ssssssss", "sgsgsgsg", "xXggggxX", "xXggggxX", "XxggggXx", "XXXxXxXX", "########"],
	86: [".v......", "......v.", ".......e", "....eeee", "..e.eeee", "..eeeeee", "ggggggxx", "ggxxxxxx", "########"],
	87: ["###..###", "##....##", "#......#", "........", ".w.gg.c.", "ddggggdd", "dd.gg.dd", "#dcc..d#", "##xxxX##"],
	88: ["........", "........", "mm....mm", "mmmmmmmm", "gggggggg", "gggggggg", "XXggggXX", "xxggggxx", "########"],
	89: ["........", "#......#", "##f...##", "###f.###", "##ffff##", "#ffffff#", ".gggggg.", "XXXXXxgg", "xxxxxxxX"],
	91: ["t.......", "......t.", ".......b", "bb.....b", "bb....bb", "gggggggg", "bbbbbbbb", "xxxxxxxx", "########"],
	93: ["........", "........", "ee....ee", "ee....ee", "ee.##.ee", "ggg##ggg", "XXggggXX", "xxggggxx", "xxXXXXxx"],
	94: ["#..#.##.", "#..#..#.", "#...s.#s", "....ss.s", "....ss.s", "..ssssss", "ggggggXX", "ggXXXXxx", "XXxxxxxx"],
	95: ["...##...", "...##...", "nnn##nnn", "ngn##ngn", "xgg##ggg", "xXg##ggg", "Xxx##ggg", "xXxggggg", "XXXggXXg"],
	96: [".v......", "......v.", ".......d", "....dddd", "..d.dddd", "..dddddd", "ggggggxx", "ggxxxxxx", "########"],
	97: ["........", "........", "........", "Qk....Qk", "kk....kk", "XxggggXx", "xxXXggxx", "xxXxXxxx", "########"],
	98: ["........", "........", "f#....#f", "ff....ff", "ff#..#ff", "fffggfff", "ff#gg#ff", "XXggggXX", "XXggggXX"],
	99: ["###..###", "##....##", "#..pp..#", "..pppp..", ".pppppp.", "gXgggggg", "pXXggggg", "xxXXXggg", "xxxxxXXg"],
	100: ["........", "........", "...ddddd", "..d##ddd", ".g####gd", "gg####XX", "ggg##XXX", "ggXXXXXX", "gXXXXXXX"],
}

# 10 Dec: every board that missed a board rule, re-laid (tools: /tmp fix_rules.py logic, see claude/next-build-list).
# 9 First Cabinets (open 5x5 top, 66% free, the 2 cabinets low at the sides inside crates) and
# 82 Order Board (open 4x4+, 62% free, the 4 cabinets in the corners, steel/gold between).
const HAND_ROWS := {
	9: ["........", "........", "....1...", "........", "........", "cc....cc", "cKk..Kkc", "ckk..kkc", "cccggccc"],
	82: ["........", "........", "........", "........", "Kk....Kk", "kk....kk", "KkxXxXKk", "kkggggkk", "########"],
	# 10 Dec: the hidden holes must sit under crates (they open when a neighbour is open; open at the start they
	# dropped the whole board one row and broke the Line-of-5 lesson)
	3: ["........", "........", "........", "........", "........", "cccccccc", "ccoooocc", "cccccccc", "########"],
	6: ["........", "x.......", "xxvxx2vx", "gggggggg", "gggggggg", "xxgg..gg", "xxgg..gg", "xxgg..gg", "xxxxxxxx"],
	13: ["...#....", "...#....", "ww1#.1..", "ccw#....", "ccc##...", "wwc##w..", "www##c..", "www..cww", "www..wcc"],
	17: ["........", "........", ".....#..", ".....#..", "ww#..#ww", "pp....ww", "pp....pp", "pp....pp", "pppppppp"],
	21: ["........", "#......#", "##....##", "##....##", "###.w###", "##.wwc##", "#.wwsss#", "wwsssss.", "wsssssss"],
	26: ["v......v", "........", "........", "....KkKk", "....kkkk", "..KkKkKk", "..kkkkkk", "XgXXxxxx", "Xgxxxxxx"],
	32: ["...##...", "...##...", "p..##..p", "ppp##ppp", "ppp##ppp", "ggg.#ggg", ".g..#pgp", "gggggggg", "gggggggg"],
	34: ["........", "#......#", "##....##", "##....##", "##....##", "#mmmm..#", ".XXXXXx.", "xxxxxxxX", "xXXXXxxx"],
	41: ["........", "#Xx...x#", "##Xtte##", "###ee###", "##eeee##", "....eee#", ".gggxXXe", "ggg.XXxx", "g...Xgxx"],
	48: ["#..#.##.", "#.....#.", "#p....#p", ".p.....p", ".p.....p", "pppppppp", "pppppppp", "pppppppg", "xggggggg"],
	55: ["........", "#......#", "##.14.##", "##....##", "##pppp##", "#pppppp#", "pppppppp", "pppppppp", "gggggggg"],
	56: ["###..###", "##....##", "#.vddv.#", "d..dd..d", "dd....dd", "gggggggg", "dXggggXX", "xxggggxX", "xxXXXXxx"],
	58: ["........", "........", "...#....", ".gc#..g.", "ggx##ggx", "cxc##.xc", "ccc##ccw", "xxccwcxx", "xxxxxxxx"],
	60: ["s.......", "sss12...", "ssss....", "ssss....", "gggggggg", "sgsgsgsg", "gsgsgsgs", "gggggggg", "########"],
	61: ["........", "........", "..t..t..", "pp....pp", "pp....pp", "pp....pp", "pp....pp", "xXXXXXXx", "xxxXXxxx"],
	63: ["........", "X......X", "ssssssss", "sss##sss", "ss####ss", "gg##..gg", "ggg#.ggg", "XXgggggg", "XXXX..gg"],
	65: ["...##...", "X34##...", "eee##eee", "eee##eee", "ege##ege", "ggg.#ggg", "ggg.#gXg", "gggggXXX", "gg.ggXXX"],
	66: ["........", "........", "Ukv....v", "kk......", "UkUkUk..", "kkkkkk..", "xxxxxxxx", "########", "########"],
	67: ["........", "........", ".....#..", "n....#nn", "nn....nn", "nn#..#.n", "gg#gg#gg", "xxxxxxxx", "gggggggg"],
	69: ["#.#....#", "#......#", "#......#", ".ff.....", ".ffffff.", "ffffffff", "gggggggg", "XXXXXXgg", "xxxxXXXX"],
	73: ["........", "pp....pp", "pp....pp", "pp....pp", "###pp###", "###pp###", "##gggg##", "#gXgXgg#", "XxxxxXxx"],
	75: ["....ssss", "...24sss", "....ssss", "....#sss", "sg####gs", "gg####gg", "XXg##ggg", "xxggggXX", "xxxxxxxx"],
	76: ["........", "........", "..v..v..", "xx....xx", "xx....xx", "xx....xx", "xx....xx", "xxxxxxxx", "########"],
	78: ["...##...", "...##...", "X..##..X", "Ukx##XUk", "kkx##xkk", "....#xxx", "....#XXX", "gggggggg", "gggggggg"],
	79: ["#..#.##.", "#..#..#.", "#ee.e.#.", "eeeXeeee", "eeee....", "Xggggggg", "XXXggggg", "xxXX.ggg", "xxxxxxXg"],
	80: ["........", "...14..d", "....dddd", "....#ddd", "dg####gd", "gg####XX", "ggg##XXX", "ggXXXXXX", "gXXXXXXX"],
	83: ["...##...", "xx.##..x", "nnn##nnn", "nnn##nnn", "ggg##ggg", "....#xxx", "ggg.#ggg", "gggggggg", "gggggggg"],
	84: ["........", "........", ".....#..", "f....#ff", "ff....ff", "ff#..#.f", "gg#gg#gg", "xxxxxxxx", "gggggggg"],
	85: ["........", "s..12..s", "ssssssss", "sg.g.gsg", "xXggggxX", "xXggggxX", "XxggggXx", "XXXxXxXX", "########"],
	86: [".v......", "......v.", ".......e", "....eeee", "....eeee", "e.eeeeee", "ggggggxx", "ggxxxxxx", "########"],
	89: ["........", "#......#", "##....##", "##....##", "##ffff##", "#ffffff#", "fggggggf", "XXXXXxgg", "xxxxxxxX"],
	94: ["#..#.##.", "#..#..#.", "#...s.#s", "....ssss", "....ssss", "....ssss", "ggggggXX", "ggXXXXxx", "XXxxxxxx"],
	95: ["...##...", ".13##...", "nnn##nnn", "ngn##ngn", "xgg#.ggg", "xXg#.ggg", "Xxx#.ggg", "xXxggggg", "XXXggXXg"],
	96: [".v......", "......v.", ".......d", "....dddd", "....dddd", "d.dddddd", "ggggggxx", "ggxxxxxx", "########"],
	99: ["###..###", "##....##", "#..pp..#", "pXpppp.p", "pppp....", "gXgggggg", "pXXggggg", "xxXX.ggg", "xxxxxXXg"],
	100: ["........", "...24..d", "....dddd", "....#ddd", "dg####gd", "gg####XX", "ggg##XXX", "ggXXXXXX", "gXXXXXXX"],
}

static func all() -> Array:
	var L: Array = base()
	# Area 1 board shapes (item 10): 13 two islands = U shape (item 11), 17 pillars (2 short columns of no-cells), 22 ring, 27 skyline.
	L[12].rows = ["...##...", "...##...", "..1##1..", "...##...", "www##www", "ccc##ccc", "www##www", "cccccccc", "cccccccc"]
	L[16].rows = ["........", "........", "pp#pp#pp", "..#..#..", "pp#pp#pp", "........", "pppppppp", "ppppcccc", "cccccccc"]
	L[21].rows = ["........", "........", "........", "XXXXXXXX", "XXX##XXX", "xxx##xxx", "xxxxxxxx", "########", "########"]
	L[26].rows = ["#..#.##.", "#..#..#.", "#.1...2.", "........", "..pppp..", "..pppp..", "pppppppp", "pppppXXx", "gggggggg"]
	# split boards -> U shape: the last 2 rows are one joined row (item 11): 32, 65 (78 already joins at the bottom)
	L[31].rows[7] = "gggggggg"
	L[31].rows[8] = "gggggggg"
	L[64].rows[7] = "gggggggg"
	L[64].rows[8] = "gggggggg"
	# portals (item 15): 28 first (plain); left board top-left, right board bottom-right, 4 portals between them
	var P4 := [[5, 0, 3, 4], [5, 1, 3, 5], [5, 2, 3, 6], [5, 3, 3, 7]]
	L[27].rows = ["....####", "....####", "....####", "cccc....", "gggg....", "....cccc", "####gggg", "####xxxx", "####gggg"]
	L[27].portal = P4
	L[27].intro = ["portal"]
	# 46 portal + potli bag, 71 portal + pambaram (the piece goes down the left board, through, down the right)
	L[45].rows = ["v...####", "...v####", "....####", "cwcw....", "gg##....", "....cwcw", "####gxxg", "####xggx", "####gggg"]
	L[45].portal = P4
	L[70].rows = ["t...####", "...t####", "....####", "bbbb....", "gggg....", "....bbbb", "####gggg", "####gbbg", "####gggg"]
	L[70].portal = P4
	# bring down (item 13): bag 6, 16, 26 ... 96; pambaram 41, 51, 61 ... 91. Two start on the board, 3 to bring down.
	for lv in [6, 16, 26, 36, 56, 66, 76]:
		_toy(L[lv - 1], "v")
	for lv in [41, 51, 61]:
		_toy(L[lv - 1], "t")
	for lv in [46, 71]:
		L[lv - 1].moves = int(L[lv - 1].moves) + 5
	L[5].intro = L[5].get("intro", []) + ["bag"]
	L[40].intro = L[40].get("intro", []) + ["top"]
	# Area 4 GHILLI Delivery Hub, levels 81-100
	L.append_array(area4())
	# 9 Dec: Area 5 MERSAL Crackers, Madurai, levels 101-130 (appended after the 1-100 passes below)
	# Blast X (item 12): an extra goal on about 1 level in 5 (4, 9, 14 ... 99), never instead of a goal
	for lv in range(4, 101, 5):
		var o: Dictionary = L[lv - 1]
		if o.has("blast"):
			continue
		var cols: Array = o.colors
		var k: int = cols[(lv / 5) % cols.size()]
		var f := 1.1 if cols.size() <= 3 else 0.85
		var n := clampi(roundi(int(o.moves) * f / 5.0) * 5, 10, 30)
		o.blast = {k: n}
	L[3].intro = L[3].get("intro", []) + ["blast"]
	for lv in OPEN_ROWS:
		L[lv - 1].rows = OPEN_ROWS[lv]
	# 10 Dec: the two boards the tool could not re-lay, done by hand with the same rules
	for lv in HAND_ROWS:
		L[lv - 1].rows = HAND_ROWS[lv]
	# 7 Dec combo lever d: every 5th level starts with two specials side by side (a free combo to open with)
	var pairs := ["14", "12", "34", "13", "24"]
	for i in range(4, L.size(), 5):
		_start_pair(L[i], pairs[(i / 5) % pairs.size()])
	var A5 := area5()
	for i in A5.size():
		if i % 5 == 4 and i != 29:
			_start_pair(A5[i], pairs[(i / 5) % pairs.size()])
	L.append_array(A5)
	return L

static func _start_pair(o: Dictionary, pr: String) -> void:
	var rows: Array = o.rows.duplicate()
	for row in rows:
		for ch in ["1", "2", "3", "4"]:
			if String(row).contains(ch):
				return
	var h := rows.size()
	var best := -1
	var bc := 0
	var bs := -999.0
	for r in range(h):
		var row: String = rows[r]
		for c in range(row.length() - 1):
			if row[c] != "." or row[c + 1] != ".":
				continue
			# prefer the middle of the board, a bit low (inside the open area)
			var sc := -absf(c + 0.5 - (row.length() - 1) / 2.0) - absf(r - h * 0.55)
			if sc > bs:
				bs = sc
				best = r
				bc = c
	if best < 0:
		return
	var rw: String = rows[best]
	rows[best] = rw.substr(0, bc) + pr + rw.substr(bc + 2)
	o.rows = rows

# put 2 toys in the free top rows (columns 2 and 5, lowest free row first), +5 moves for the longer goal
static func _toy(o: Dictionary, ch: String) -> void:
	var rows: Array = o.rows.duplicate()
	var put := 0
	for want in [2, 5]:
		var done := false
		for r in [2, 1, 0]:
			for dc in [0, 1, -1, 2, -2]:
				var c: int = want + dc
				if done or c < 0 or c > 7:
					continue
				var row: String = rows[r]
				if row[c] == "." and _open_below(rows, r, c):
					rows[r] = row.substr(0, c) + ch + row.substr(c + 1)
					done = true
					put += 1
		if done:
			continue
	o.rows = rows
	o.moves = int(o.moves) + 5

static func _open_below(rows: Array, r: int, c: int) -> bool:
	# the column must go on to the bottom without a no-cell gap
	var seen_hole := false
	for q in range(r + 1, rows.size()):
		if String(rows[q])[c] == "#":
			seen_hole = true
		elif seen_hole:
			return false
	return true

# ---------------------------------------------------------------- Area 4: GHILLI Delivery Hub (levels 81-100, 25 Nov)
# 20 levels for its 9 builds, like Area 3. Hard 85, 90, 95, Super Hard 100, a 3-colour breather after each Hard.
# Hard: 22-24 moves, no free start special, every second crate a 2-hit crate.
static func area4() -> Array:
	var C4 := [0, 1, 2, 5]
	var C3 := [0, 1, 2]
	return [
		{"name": "Van Repair", "moves": 24, "colors": C4, "luck": 0.0,
		 "rows": ["t.......", "......t.", "........", "pppppppp", "cwcwcwcw", "gggggggg", "xxxxxxxx", "gggggggg", "gggggggg"]},
		{"name": "Order Board", "moves": 20, "colors": C4, "luck": 0.0,
		 "rows": ["........", "........", "KkKkKkKk", "kkkkkkkk", "........", "xXxXxXxX", "gggggggg", "gggggggg", "########"]},
		{"name": "Packing Table", "moves": 20, "colors": C4, "luck": 0.0,
		 "rows": ["...##...", "...##...", "nnn##nnn", "nnn##nnn", "ggg##ggg", "xxx##xxx", "ggg##ggg", "gggggggg", "gggggggg"]},
		{"name": "Brown Boxes", "moves": 20, "colors": C4, "luck": 0.0,
		 "rows": ["........", "........", "..#..#..", "ff#ff#ff", "ff....ff", "..#..#..", "gg#gg#gg", "xxxxxxxx", "gggggggg"]},
		{"name": "Delivery Rush", "moves": 23, "colors": C4, "luck": 0.0, "ltype": "h",
		 "rows": ["........", "........", "ssssssss", "sXsXsXsX", "gggggggg", "XxXxXxXx", "xXxXxXxX", "gggggggg", "########"]},
		{"name": "Bike Bells", "moves": 24, "colors": C3, "luck": 0.0,
		 "rows": [".v......", "......v.", "........", "eeeeeeee", "eeeeeeee", "cccccccc", "gggggggg", "gggggggg", "########"]},
		{"name": "Temple Order", "moves": 21, "colors": C4, "luck": 0.0,
		 "rows": ["###..###", "##....##", "#......#", "...dd...", "..dxxd..", ".dxXXxd.", "..dxxd..", "#..dd..#", "##gggg##"]},
		{"name": "Flower Garlands", "moves": 21, "colors": C4, "luck": 0.0,
		 "rows": ["........", "........", "mmmmmmmm", "mcmcmcmc", "gggggggg", "xgxgxgxg", "gxgxgxgx", "gggggggg", "########"]},
		{"name": "Wedding Hall", "moves": 21, "colors": C4, "luck": 0.0,
		 "rows": ["........", "#......#", "##....##", "###..###", "##ffff##", "#ffffff#", "fxxxxxxf", "xXXXXXXx", "gggggggg"]},
		{"name": "Kalyana Mahal", "moves": 26, "colors": C4, "luck": 0.0, "ltype": "h",
		 "rows": ["##.....##", "##.....##", "Bk.....Bk", "kkxXxXxkk", "BkXxXxXBk", "kkgggggkk", "Bkg...gBk", "kkgggggkk", "##.....##"]},
		{"name": "School Bell", "moves": 24, "colors": C3, "luck": 0.0,
		 "rows": ["t.......", "......t.", "........", "bbbbbbbb", "bbbbbbbb", "gggggggg", "cccccccc", "gggggggg", "########"]},
		{"name": "Classroom", "moves": 21, "colors": C4, "luck": 0.0,
		 "rows": ["........", "........", "cc#..#cc", "cc#..#cc", "pp#..#pp", "pp....pp", "XX....XX", "XXggggXX", "XXggggXX"]},
		{"name": "Sports Day", "moves": 21, "colors": C4, "luck": 0.0,
		 "rows": ["........", "........", "........", "eeeeeeee", "eee##eee", "ggg##ggg", "xxxxxxxx", "XXXXXXXX", "gggggggg"]},
		{"name": "Flats Gate", "moves": 21, "colors": C4, "luck": 0.0,
		 "rows": ["#..#.##.", "#..#..#.", "#.....#.", "........", "ssssssss", "ssssssss", "gggggggg", "xxxxxxxx", "XXXXXXXX"]},
		{"name": "Lift Lobby", "moves": 23, "colors": C4, "luck": 0.0, "ltype": "h",
		 "rows": ["...##...", "...##...", "nnn##nnn", "nXn##nXn", "ggg##ggg", "XxX##XxX", "xXx##xXx", "gggggggg", "gggggggg"]},
		{"name": "Balcony Lights", "moves": 24, "colors": C3, "luck": 0.0,
		 "rows": [".v......", "......v.", "........", "dddddddd", "dddddddd", "cccccccc", "gggggggg", "gggggggg", "########"]},
		{"name": "Marina Road", "moves": 21, "colors": C4, "luck": 0.0,
		 "rows": ["........", "........", "QkQkQkQk", "kkkkkkkk", "........", "xxxxxxxx", "XxXxXxXx", "gggggggg", "########"]},
		{"name": "Beach Party", "moves": 21, "colors": C4, "luck": 0.0,
		 "rows": ["........", "........", ".#....#.", "ff.ff.ff", "ff#ff#ff", "ff.gg.ff", "ff#gg#ff", "XXggggXX", "XXggggXX"]},
		{"name": "Lighthouse", "moves": 21, "colors": C4, "luck": 0.0,
		 "rows": ["###..###", "##....##", "#......#", "pppppppp", "pppppppp", "gggggggg", "pxxxxxxx", "XXXXXXXX", "gggggggg"]},
		{"name": "Madurai Calling", "moves": 24, "colors": C4, "luck": 0.0, "ltype": "s",
		 "rows": ["........", "........", "dddddddd", "ddd##ddd", "dX####Xd", "XX####XX", "gXX##XXg", "gggggggg", "XXXXXXXX"]},
	]

# 9 Dec: Area 5 MERSAL Crackers, Madurai, levels 101-130 (claude/plan-area5-shops-8dec.md). New items:
# 103 jasmine basket (J drops jasmine j), 107 kuthu vilakku (l), 112 shop shutter (h), 117 temple elephant (E 2x2),
# 122 pushcart belt (conv rows), 127 smoke (z). 101 starts with a Mayil Matchbox (5). Hard 105-125, super hard 130.
static func area5() -> Array:
	var C4 := [0, 1, 2, 5]
	var C3 := [0, 1, 2]
	return [
		{"name": "Madurai Morning", "moves": 24, "colors": C4, "luck": 0.0, "intro": ["mayil"],
		 "rows": ["........", "........", "........", "...5....", "........", "pp....pp", "pppccppp", "gggccggg", "gggggggg"]},
		{"name": "Flower Street", "moves": 23, "colors": C4, "luck": 0.0,
		 "rows": ["........", "........", "........", "........", "b......b", "bb....bb", "bbbccbbb", "xxxccxxx", "gggggggg"]},
		{"name": "Jasmine Basket", "moves": 24, "colors": C4, "luck": 0.0, "intro": ["jas"], "jas_n": 10,
		 "rows": ["........", "........", "J......J", "........", "........", "c......c", "cc....cc", "cccggccc", "gggggggg"]},
		{"name": "Malli Poo Stall", "moves": 23, "colors": C4, "luck": 0.0, "jas_n": 12,
		 "rows": ["........", "...JJ...", "........", "........", "e......e", "ee....ee", "eeeggeee", "xxxggxxx", "########"]},
		{"name": "Temple Crowd", "moves": 27, "colors": C4, "luck": 0.0, "ltype": "h", "jas_n": 14,
		 "rows": ["J......J", "........", "........", "........", "nn....nn", "nnn..nnn", "XXXggXXX", "xxxggxxx", "gggggggg"]},
		{"name": "Konar Mess", "moves": 22, "colors": C3, "luck": 0.0,
		 "rows": ["........", "........", "........", "........", "ff....ff", "ffwwwwff", "ffwggwff", "gggggggg", "gggggggg"]},
		{"name": "Lamp Lighting", "moves": 24, "colors": C4, "luck": 0.0, "intro": ["lamp"],
		 "rows": ["........", "........", "........", "........", "l......l", "cc....cc", "cccllccc", "gggggggg", "gggggggg"]},
		{"name": "Brass Street", "moves": 23, "colors": C4, "luck": 0.0,
		 "rows": ["........", "........", "........", "...l....", "........", "pl....lp", "ppp..ppp", "xxxggxxx", "gggggggg"]},
		{"name": "Evening Pooja", "moves": 23, "colors": C4, "luck": 0.0, "jas_n": 10,
		 "rows": ["J.......", "........", "........", "........", "dd....dd", "ddl..ldd", "dddggddd", "gggggggg", "########"]},
		{"name": "Chithirai Festival", "moves": 29, "colors": C4, "luck": 0.0, "ltype": "h",
		 "rows": ["........", "........", "........", "........", "ll....ll", "mm....mm", "mmmggmmm", "XXXggXXX", "gggggggg"]},
		{"name": "Silk Saree Shop", "moves": 22, "colors": C3, "luck": 0.0,
		 "rows": ["........", "........", "........", "........", "ss....ss", "sss..sss", "ggg..ggg", "xxxxxxxx", "gggggggg"]},
		{"name": "Shutter Street", "moves": 24, "colors": C4, "luck": 0.0, "intro": ["shut"],
		 "rows": ["........", "........", "..hhhh..", "........", "........", "c......c", "cc....cc", "ccggggcc", "gggggggg"]},
		{"name": "Market Hours", "moves": 23, "colors": C4, "luck": 0.0,
		 "rows": ["........", "........", "hh....hh", "........", "........", "bb....bb", "bbbppbbb", "xxxggxxx", "gggggggg"]},
		{"name": "Closing Time", "moves": 24, "colors": C4, "luck": 0.0, "jas_n": 10,
		 "rows": ["J......J", "........", "...hh...", "...hh...", "........", "ee....ee", "eeeggeee", "gggggggg", "########"]},
		{"name": "Night Bazaar", "moves": 25, "colors": C4, "luck": 0.0, "ltype": "h",
		 "rows": ["........", "........", "h......h", "h......h", "l......l", "nn....nn", "nnnggnnn", "XXXXXXXX", "gggggggg"]},
		{"name": "Jigarthanda", "moves": 22, "colors": C3, "luck": 0.0,
		 "rows": ["........", "........", "........", "........", "ff....ff", "fff..fff", "ggg..ggg", "xxxggxxx", "gggggggg"]},
		{"name": "Temple Elephant", "moves": 24, "colors": C4, "luck": 0.0, "intro": ["eleph"],
		 "rows": ["........", "........", "........", "........", "........", "Ek....Ek", "kk....kk", "cccggccc", "gggggggg"]},
		{"name": "Elephant Walk", "moves": 23, "colors": C4, "luck": 0.0,
		 "rows": ["........", "........", "........", "........", "Ek....pp", "kk....pp", "pppggEkp", "gggggkkg", "gggggggg"]},
		{"name": "Banana Market", "moves": 24, "colors": C4, "luck": 0.0, "jas_n": 10,
		 "rows": ["J......J", "........", "........", "........", "........", "Ek....Ek", "kk....kk", "xxxggxxx", "########"]},
		{"name": "Meenakshi Gate", "moves": 26, "colors": C4, "luck": 0.0, "ltype": "h",
		 "rows": ["........", "........", "........", "........", "ll....ll", "Ek....Ek", "kkmmmmkk", "XXXggXXX", "gggggggg"]},
		{"name": "Sweet Corner", "moves": 22, "colors": C3, "luck": 0.0,
		 "rows": ["........", "........", "........", "........", "dd....dd", "ddd..ddd", "dddggddd", "gggggggg", "gggggggg"]},
		{"name": "Pushcart Belt", "moves": 24, "colors": C4, "luck": 0.0, "intro": ["conv"], "conv": [4],
		 "rows": ["........", "........", "........", "........", "........", "c......c", "cc....cc", "cccggccc", "gggggggg"]},
		{"name": "Rolling Carts", "moves": 23, "colors": C4, "luck": 0.0, "conv": [2, 5],
		 "rows": ["........", "........", "........", "........", "........", "........", "bb....bb", "bbbggbbb", "xxxxxxxx"]},
		{"name": "Busy Belts", "moves": 24, "colors": C4, "luck": 0.0, "conv": [3], "jas_n": 10,
		 "rows": ["J......J", "........", "........", "........", "........", "ee....ee", "eeeggeee", "gggggggg", "########"]},
		{"name": "Masi Street Rush", "moves": 25, "colors": C4, "luck": 0.0, "ltype": "h", "conv": [2],
		 "rows": ["........", "........", "........", "h......h", "l......l", "nn....nn", "nnnggnnn", "XXXggXXX", "gggggggg"]},
		{"name": "Kolam Square", "moves": 22, "colors": C3, "luck": 0.0,
		 "rows": ["........", "........", "........", "........", "gg....gg", "gpp..ppg", "gpp..ppg", "gggggggg", "gggggggg"]},
		{"name": "Smoke Alert", "moves": 24, "colors": C4, "luck": 0.0, "intro": ["smoke"],
		 "rows": ["........", "........", "........", "........", "........", "z......z", "zz....zz", "cccggccc", "gggggggg"]},
		{"name": "Smoky Kitchen", "moves": 23, "colors": C4, "luck": 0.0,
		 "rows": ["........", "........", "........", "........", "zz....zz", "z......z", "ffffffff", "xxxggxxx", "gggggggg"]},
		{"name": "Fire Watch", "moves": 24, "colors": C4, "luck": 0.0,
		 "rows": ["........", "........", "........", "........", "l......l", "zz....zz", "zzzllzzz", "XXXggXXX", "gggggggg"]},
		{"name": "Grand Opening", "moves": 28, "colors": C4, "luck": 0.0, "ltype": "s", "conv": [2], "jas_n": 8,
		 "rows": ["J......J", "........", "........", "h......h", "l......l", "Ek....Ek", "kkzzzzkk", "XXXggXXX", "gggggggg"]},
	]
