# Crackers Match board: a line-by-line copy of the web game engine (www/fx.js Game + feel.js + flow.js
# + b27.js small pieces + b28.js holes/no-shuffle + b30.js smooth play). Same numbers, same drawing order.
# Board space = the web "board" canvas: 390 x 530, placed at y = 112 on the 390 x 844 screen.
extends Node2D
class_name CMGame

signal moves_changed(n: int)
signal goal_changed(goal: Dictionary)
signal score_changed(v: int)
signal level_won(moves_left: int)
signal level_lost()
signal fly(k, x: float, y: float)     # a goal piece flies to the HUD (colours); obstacles only bump
signal cheer(c: int)
signal big()
signal meter(n: int)
signal daily_ev(k: String, n: int)
signal say(txt: String)   # 9 Dec: a big word on screen (Mayil Matchbox: "MAYIL!")
signal buzz(ms: int, amp: float)   # 4 Dec: soft haptics (app.vib checks Settings + min gap)   # 23 Nov daily tasks: make_rocket, fire_chakra, break

var gspeed := 1.2   # web GSPEED: speed x1 = 1.2, x2 = 1.65, x3 = 2.2
var mN := 0

const COL := ["#E8123C", "#1E5BFF", "#0DB865", "#2B3FBF", "#8A2BE2", "#0E6B6E"]  # 5 Dec: kind 5 is now the soft teal canister  # fx.js COL (big smash)
const COLS := {0: "#E8343B", 1: "#2F6FE0", 2: "#3DBB4A", 3: "#FFD24A", 4: "#8B5CF6", 5: "#1A8A8C"}  # b27 COLS (small pieces)
const ID := {"rocket": 6, "flowerpot": 7, "chakra": 8, "skyshot": 9, "atom": 10, "sparkler": 11, "wala": 12, "rail": 13, "matchbox": 14}
const OT := {"coin": {"hp": 1, "k": "b"}, "crate": {"hp": 1, "k": "b"}, "steel": {"hp": 2, "k": "b"}, "gold": {"hp": 1, "k": "f"}, "hole": {"hp": 999, "k": "b"}, "big": {"hp": 999, "k": "b"},
	# 18 Nov breakables (approved preview v3.1): 1 cell each, stay in place like a crate
	"pot": {"hp": 1, "k": "b"}, "soda": {"hp": 1, "k": "b"}, "coco": {"hp": 2, "k": "b"}, "match": {"hp": 3, "k": "b"},
	"news": {"hp": 2, "k": "b"}, "bangle": {"hp": 1, "k": "b"}, "gift": {"hp": 2, "k": "b"}, "dstack": {"hp": 1, "k": "b"},
	# 9 Dec Area 5: smoke (spreads), jasmine (dropped by the basket), kuthu vilakku (5 wicks), basket + shutter (never break)
	"smoke": {"hp": 1, "k": "b"}, "jas": {"hp": 1, "k": "b"}, "lamp": {"hp": 5, "k": "b"}, "basket": {"hp": 999, "k": "b"}, "shut": {"hp": 999, "k": "b"}}
const FIX := {"big": 1, "crate": 1, "steel": 1, "hole": 1, "pot": 1, "soda": 1, "coco": 1, "match": 1, "news": 1, "bangle": 1, "gift": 1, "dstack": 1,
	"smoke": 1, "jas": 1, "lamp": 1, "basket": 1, "shut": 1}
# map letters for the breakables (levels.gd rows); 9 Dec Area 5: z smoke, j jasmine, l lamp, J basket, h shutter cell,
# E elephant (2x2, top-left; the other 3 cells are k), conveyor rows come from the level's "conv" list
const BRK_CH := {"p": "pot", "s": "soda", "n": "coco", "m": "match", "e": "news", "b": "bangle", "f": "gift", "d": "dstack",
	"z": "smoke", "j": "jas", "l": "lamp"}
const NO_GOAL := {"basket": 1, "shut": 1}
const GRAV := 1200.0   # web 1500; 20% slower fall (Rajarajan, 17 Nov)
const VMAX := 432.0    # web 540
const SWAP := 0.13
var CHAIN_CAP := 2   # chains after a move before refills go quiet (17 Nov: long auto chains felt silly)

var R := 9
var C := 8
var U := 46
var OX := 11.0
var OY := 82.0
var W := 390.0
var H := 530.0

var lv: Dictionary
var b: Array = []
var fx: Array = []
var ev: Array = []
var polys: Array = []
var clock := 0.0
var stop := 0.0
var flash := 0.0
var dim := 0.0
# 19 Nov: the board is only redrawn while something on it moves or glows
var _anim := true
var _quiet := 0
var _last_dim := -1.0
var busy := false
var over := false
var stopped := false
var paused := false
var moves := 0
var casc := 0
var score := 0
var goal := {}
var fl := {}
var moved := false
# 9 Dec Area 5 items
var shut_cells: Array = []
var shut_closed := false
var shut_turn := 0
var shut_anim := 0.0
var a5_turn := 0
var jas_made := 0
var smoke_cut := false
var dirty := false
var pq = null
var arm = null
var was_rest := false
var stall := 0.0
var fin_t := 0.0
var holes_done := false
var teach = null
var ended := false
var no_match := false
var hl = null
var frame_dt := 0.016
static var PERF := {}
static func perf_add(k: String, us: int) -> void:
	var a: Array = PERF.get(k, [0, 0, 0])
	a[0] += us
	a[1] += 1
	a[2] = maxi(a[2], us)
	PERF[k] = a

var T: Array = []          # tile pictures by kind (CRK.t)
var B: Array = []          # bare special pictures (CRK.b), used for flying specials
var IC := {}               # obstacle pictures
var PAINT := {}            # painted item pictures on the cabinet doors (18 Nov)
var GLOW: Texture2D
var deb: CMDeb
var brk: CMBrk
var blast_src = null      # centre of the blast that is hitting now (breakable pieces fly away from it)
var fly3d: CMFly
var sfx: Sfx
var lite := false
var floor_node: Node2D
var floor_a := Color("#CAC3EE")   # 26 Nov: level theme sets these (cream floor, edge in the area colour)
var floor_b := Color("#D8D2F3")
var floor_edge := Color("#3A1466")

func rnd(a: float, b_: float) -> float:
	return a + randf() * (b_ - a)

# ------------------------------------------------------------------ setup
func _init() -> void:
	for i in 20:
		var p := "res://art/crk/t%d.webp" % i
		T.append(load(p) if ResourceLoader.exists(p) else null)
		var p2 := "res://art/crk/b%d.webp" % i
		B.append(load(p2) if ResourceLoader.exists(p2) else null)
	T.append(load("res://art/toy/mayil.png"))   # 9 Dec: kind 20 = Mayil Matchbox (legendary, level 101)
	B.append(null)
	IC["ui-coin"] = load("res://art/web/ui-coin.webp")
	for n in ["crate", "crate2", "goldfloor", "cab-base", "cab-items", "cab-door"]:
		IC[n] = load("res://art/%s.webp" % n)
	for v in CAB_R:
		if v != "":
			for part in ["base", "items", "door"]:
				IC["cab-%s-%s" % [v, part]] = load("res://art/cab-%s-%s.webp" % [v, part])
	IC["crate2_top"] = _top_half(IC["crate2"])
	# 4 Dec: new soda cabinet - damage stages, one picture per grape bottle, grape splash flipbooks
	for i in range(1, 8):
		IC["cab-bottles-base%d" % i] = load("res://art/cab-bottles-base%d.webp" % i)
	for j in 6:
		IC["cab-bottles-b%d" % j] = load("res://art/cab-bottles-b%d.webp" % j)
	for v in 3:
		IC["grape%d" % v] = load("res://art/fx/grape_splash%d.webp" % v)
	PAINT = {"": load("res://ui/img/8ac48ac9b449.png"), "bottles": load("res://art/brk/goal_bottles.png"),
		"cups": load("res://art/brk/goal_cups.png"), "kaapi": load("res://art/brk/goal_kaapi.png")}
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.42, 0.7, 1.0])
	g.colors = PackedColorArray([Color(1, 0.784, 0.235, 0.95), Color(1, 0.667, 0.078, 0.55), Color(1, 0.55, 0, 0.18), Color(1, 0.47, 0, 0)])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	gt.width = 128
	gt.height = 128
	GLOW = gt
	for i in 10:
		var a := i / 10.0 * 6.283
		var b2 := (i + 1) / 10.0 * 6.283
		var m := (a + b2) / 2.0
		polys.append([Vector2(0.5 + rnd(-0.08, 0.08), 0.5 + rnd(-0.08, 0.08)), Vector2(0.5 + cos(a) * 0.8, 0.5 + sin(a) * 0.8),
			Vector2(0.5 + cos(m) * 0.86, 0.5 + sin(m) * 0.86), Vector2(0.5 + cos(b2) * 0.8, 0.5 + sin(b2) * 0.8)])

# b30 TOP30: the top half of the 2-hit crate (its red plank layer) for its flying pieces
func _top_half(t: Texture2D) -> Texture2D:
	if t == null:
		return null
	var img := t.get_image()
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	var y0 := int(img.get_height() * 0.52)
	img.fill_rect(Rect2i(0, y0, img.get_width(), img.get_height() - y0), Color(0, 0, 0, 0))
	return ImageTexture.create_from_image(img)

# levels28.js mk(): map rows -> shape, obstacles, goals
static func make_level(o: Dictionary, idx: int) -> Dictionary:
	var rows: Array = o.rows
	var shape: Array = []
	var ob := {}
	var big: Array = []
	var hide: Array = []
	var pre: Array = []
	var toys: Array = []
	var SPK := {"1": 6, "2": 10, "3": 14, "4": 8, "5": 20}   # 9 Dec: 5 = Mayil Matchbox
	for r in rows.size():
		var row: String = rows[r]
		var sh := ""
		for c in row.length():
			var ch := row[c]
			sh += "." if ch == "#" else "x"
			if ch == "c": _add(ob, "crate", r, c)
			elif ch == "w": _add(ob, "steel", r, c)
			elif ch == "g": _add(ob, "gold", r, c)
			elif ch == "x":
				_add(ob, "crate", r, c)
				_add(ob, "gold", r, c)
			elif ch == "X":
				_add(ob, "steel", r, c)
				_add(ob, "gold", r, c)
			elif BRK_CH.has(ch): _add(ob, BRK_CH[ch], r, c)
			elif ch == "o": hide.append([r, c])
			elif ch == "K": big.append({"t": "cab", "r": r, "c": c, "w": 2, "h": 2, "n": 6, "v": ""})
			elif ch == "E": big.append({"t": "eleph", "r": r, "c": c, "w": 2, "h": 2, "n": 4, "v": ""})
			elif ch == "J": _add(ob, "basket", r, c)
			elif ch == "h": _add(ob, "shut", r, c)
			elif CAB_V.has(ch): big.append({"t": "cab", "r": r, "c": c, "w": 2, "h": 2, "n": 6, "v": CAB_V[ch]})
			elif SPK.has(ch): pre.append([r, c, SPK[ch]])
			elif ch == "v": toys.append([r, c, "bag"])     # 25 Nov: potli bag (bring down)
			elif ch == "t": toys.append([r, c, "top"])     # 25 Nov: pambaram (bring down)
		shape.append(sh)
	var L := {"name": o.name, "moves": o.moves, "colors": o.colors, "shape": shape, "ob": ob, "big": big, "goal": {}, "hide": hide,
		"pre": pre, "luck": o.get("luck", 0.0), "teach": o.get("teach", null), "idx": idx, "combo": o.get("combo", null),
		"intro": o.get("intro", []), "ltype": o.get("ltype", "n"), "reward": o.get("reward", null),
		"diyas": 2 if o.get("ltype", "n") == "h" else (3 if o.get("ltype", "n") == "s" else 1),
		"toys": toys, "portal": o.get("portal", []), "conv": o.get("conv", []), "jas_n": int(o.get("jas_n", 0))}
	for k in o.get("goal", {}):
		L.goal[k] = o.goal[k]
	# 18 Nov: each cabinet kind is its own goal (bottles / cups / kaapi / sweets) with its own icon
	for bb in big:
		var gk: String = "cab" if String(bb.get("v", "")) == "" else "cab_" + String(bb.v)
		if bb.t == "eleph":
			gk = "eleph"
			bb["gk"] = gk
			L.goal[gk] = L.goal.get(gk, 0) + 1     # 9 Dec: the goal is the number of elephants fed
			continue
		bb["gk"] = gk
		L.goal[gk] = L.goal.get(gk, 0) + bb.n
	for k in ob:
		if NO_GOAL.has(k):
			continue
		L.goal[k] = ob[k].size()
	# 9 Dec jasmine: collect jas_n in total (the basket drops more until that many have been made)
	if ob.has("basket"):
		L.goal["jas"] = maxi(int(o.get("jas_n", 12)), ob.get("jas", []).size())
	# 25 Nov bring down: the goal is how many reach the bottom (more drop in from the top until it is done)
	for t in toys:
		if not L.goal.has(t[2]):
			L.goal[t[2]] = int(o.get("toy_n", 3))
	# 25 Nov "Blast X crackers": an extra goal on some levels, e.g. {"0": 25} = blast 25 red crackers
	for k in o.get("blast", {}):
		L.goal[str(k)] = int(o.blast[k])
	return L

static func _add(ob: Dictionary, t: String, r: int, c: int) -> void:
	if not ob.has(t):
		ob[t] = []
	ob[t].append([r, c])

func start(level: Dictionary) -> void:
	lv = level
	R = lv.shape.size()
	C = String(lv.shape[0]).length()
	U = int(floor(minf(372.0 / C, (H - 24.0) / R)))
	OX = (390.0 - U * C) / 2.0
	OY = (H - U * R) / 2.0 + maxf(0.0, minf(24.0, (H - U * R) / 2.0 - 6.0))
	moves = lv.moves
	casc = 0
	score = 0
	goal = lv.goal.duplicate()
	over = false
	ended = false
	no_match = false
	busy = false
	stopped = false
	fl = {}
	fx.clear()
	ev.clear()
	clock = 0.0
	holes_done = false
	was_rest = false
	pq = null
	arm = null
	if deb:
		deb.clear()
	if brk == null:
		brk = CMBrk.new()
		brk.g = self
		brk.lite = lite
		add_child(brk)
	brk.clear()
	setup_portals()
	fresh()
	if floor_node:
		floor_node.queue_free()
	if gold_node:
		gold_node.queue_free()
		gold_node = null
	floor_node = _bake_floor()
	_portal_sprites(floor_node)
	floor_node.show_behind_parent = true
	add_child(floor_node)
	move_child(floor_node, 0)
	moves_changed.emit(moves)
	goal_changed.emit(goal)
	_prewarm()

# draw every kind of effect once off-screen at the start, so the first real blast does not stutter
func _prewarm() -> void:
	var x := -300.0
	pop(x, 50, "#FFB800", 1.0)
	spark2(x, 50, 4, ["#FFFFFF"], 100)
	ring(x, 50, "#FFFFFF", 30, 4)
	puff(x, 50)
	if T[0] != null:
		deb.small(T[0], x, 50, U)
		deb.chunks(T[0], x, 50, U, 2, 2, 1.0)
	deb.bits(x, 50, 4, ["#FFFFFF"], 5, 1.0)
	fx.append({"k": "shard", "po": polys[0], "im": T[0], "x": x, "y": 50.0, "z": 0.0, "vx": 0.0, "vy": 0.0, "vz": 0.0, "r": 0.0, "vr": 0.0, "f": 0.0, "vf": 0.0, "a": 0.5})
	if sfx:
		sfx.warm()

func tile(k: int) -> Dictionary:
	return {"k": k, "fy": 0.0, "v": 0.0, "p": 0}

func rk() -> int:
	var a: Array = lv.colors
	return a[randi() % a.size()]

func rows() -> int: return R
func cols() -> int: return C
func uu() -> float: return float(U)
func cx(c: float) -> float: return OX + c * U + U / 2.0
func cy(r: float) -> float: return OY + r * U + U / 2.0

func at(t: float, f: Callable) -> void:
	ev.append({"t": clock + t, "f": f})

func at2(r: int, c: int):
	if r >= 0 and r < R and c >= 0 and c < C:
		return b[r][c]
	return null

func hole(r: int, c: int) -> bool:
	return String(lv.shape[r])[c] == "."

# ------------------------------------------------------------------ level start (fx.js fresh chain + b28 fresh)
func _fresh_base() -> void:
	b = []
	for r in R:
		var row: Array = []
		for c in C:
			var k := 0
			while true:
				k = randi() % 6
				if not ((c > 1 and row[c - 1].k == k and row[c - 2].k == k) or (r > 1 and b[r - 1][c].k == k and b[r - 2][c].k == k)):
					break
			row.append(tile(k))
		b.append(row)

func fresh() -> void:
	_quiet = 0
	var t := 0
	while true:
		_fresh_base()
		for r in R:
			for c in C:
				if hole(r, c):
					b[r][c] = null
				else:
					b[r][c].k = rk()
		var fix: Array = find()
		var g := 0
		while not fix.is_empty() and g < 400:
			g += 1
			for p in fix[0].cells:
				b[p[0]][p[1]].k = rk()
			fix = find()
		t += 1
		if not ((not find().is_empty()) or not has_move()) or t >= 60:
			break
	stamp()
	shut_cells = []
	shut_closed = false
	shut_turn = 0
	a5_turn = 0
	jas_made = 0
	smoke_cut = false
	for tt in lv.ob:
		for p in lv.ob[tt]:
			var e = at2(p[0], p[1])
			if e == null:
				continue
			if tt == "shut":
				shut_cells.append([p[0], p[1]])
				continue
			if tt == "jas":
				jas_made += 1
			if OT[tt].k == "f":
				fl["%d,%d" % [p[0], p[1]]] = {"t": tt, "hp": OT[tt].hp}
			else:
				e.ob = {"t": tt, "hp": OT[tt].hp, "sq": 0.0, "fl": 0.0}
				if tt == "basket":
					e.k = -1
	var q := 0
	while not has_move() and q < 30:
		q += 1
		shuffle()
	# fresh0 wrap: a special move is always there at the start
	var all: Array = []
	for r in R:
		for c in C:
			if at2(r, c) != null:
				all.append([r, c])
	if spmoves().is_empty():
		nudge(all, true)
	# fx.js fresh1: big obstacles over several cells
	for d in lv.big:
		var BB := {"t": d.t, "gk": d.get("gk", d.t), "v": d.get("v", ""), "r": d.r, "c": d.c, "w": d.w, "h": d.h, "n": d.n, "max": d.n, "sq": 0.0, "safe": 0.0, "door": 1, "done": {}, "hits": 0, "cracks": []}
		if d.t == "eleph":
			BB.door = 0
		for r in range(d.r, d.r + d.h):
			for c in range(d.c, d.c + d.w):
				var e = at2(r, c)
				if e == null:
					continue
				e.k = -1
				e.ob = {"t": "big", "B": BB, "hp": 999, "sq": 0.0, "fl": 0.0, "anchor": r == d.r and c == d.c}
	# b28: hidden holes, placed specials, no shuffle
	for p in lv.hide:
		var e = at2(p[0], p[1])
		if e != null:
			e.ob = {"t": "hole", "hp": 999, "sq": 0.0, "fl": 0.0}
			e.k = -3
	for p in lv.pre:
		var e = at2(p[0], p[1])
		if e != null and not e.has("ob"):
			e.k = p[2]
	toy_spawn = 0
	var on_board := {}
	for p in lv.get("toys", []):
		var e = at2(p[0], p[1])
		if e != null and not e.has("ob"):
			_make_toy(e, p[2])
			on_board[p[2]] = on_board.get(p[2], 0) + 1
	if lv.ob.has("basket"):
		at(0.9, func(): _basket_drop(2))
	toy_kind = ""
	for tk in on_board:
		toy_kind = tk
		toy_spawn = maxi(0, int(goal.get(tk, 0)) - int(on_board[tk]))
	make_move()

# b28 lesson patterns in the free top rows
func stamp() -> void:
	var tt = lv.get("teach")
	if tt == null:
		return
	var a: int = lv.colors[0]
	var bb: int = lv.colors[1]
	# 5 Dec: "ban" = cells at both ends of the line, never the line colour (rocket lesson must make exactly 4, never 5)
	var M := {"rocket": {"put": [[0, 1], [0, 2], [0, 4], [1, 3]], "not": [0, 3], "mv": [1, 3, -1, 0], "ban": [[0, 0], [0, 5]]},
		"line5": {"put": [[0, 1], [0, 2], [0, 4], [0, 5], [1, 3]], "not": [0, 3], "mv": [1, 3, -1, 0], "ban": [[0, 0], [0, 6]]},
		"square": {"put": [[0, 1], [0, 2], [1, 1], [1, 3]], "not": [1, 2], "mv": [1, 3, 0, -1]},
		# 10 Dec: the old L lesson made a row of 4 (a Rocket, or a Colour Matchbox). Now: swap the cracker at (0,3) left
		# into (0,2): (0,0)(0,1) + (1,2)(2,2) + the moved one = an L of 5 = Bomb
		"lshape": {"put": [[0, 0], [0, 1], [1, 2], [2, 2], [0, 3]], "not": [0, 2], "mv": [0, 3, 0, -1], "ban": [[3, 2]]}}
	var want_n := {"rocket": 4, "line5": 5, "square": 4, "lshape": 5}
	if not M.has(tt):
		return
	var m: Dictionary = M[tt]
	for p in m.put + [m.not]:
		var e = at2(p[0], p[1])
		if e == null or e.has("ob") or e.k >= 6:
			return
	var keep := {}
	for p in m.put:
		b[p[0]][p[1]].k = a
		keep[str(p)] = 1
	b[m.not[0]][m.not[1]].k = bb
	keep[str(m.not)] = 1
	var other: int = a
	for ck in lv.colors:
		if ck != a and ck != bb:
			other = ck
	if other == a:
		other = bb
	for p in m.get("ban", []):
		var e = at2(p[0], p[1])
		if e != null and not e.has("ob") and e.k < 6:
			e.k = other
			keep[str(p)] = 1
	var g := 0
	var f: Array = find()
	while not f.is_empty() and g < 300:
		g += 1
		for q in f:
			for p in q.cells:
				if not keep.has(str(p)):
					var e = b[p[0]][p[1]]
					if e != null and not e.has("ob") and e.k < 6:
						e.k = rk()
		f = find()
	# 10 Dec: the lesson swap must make ONLY the lesson shape. The colour that drops down could make a second line
	# (level 2 made a rocket AND a line of 5 in the row below); re-roll the cells of any extra match, keep no ready match.
	var mv: Array = m.mv
	for tries in 80:
		var e1 = b[mv[0]][mv[1]]
		var e2 = b[mv[0] + mv[2]][mv[1] + mv[3]]
		var t0: int = e1.k
		e1.k = e2.k
		e2.k = t0
		var bad: Array = []
		for q in find():
			if q.k != a or q.cells.size() > int(want_n.get(tt, 99)):
				for p in q.cells:
					if not keep.has(str(p)) and p != [mv[0], mv[1]] and p != [mv[0] + mv[2], mv[1] + mv[3]]:
						bad.append(p)
		e2.k = e1.k
		e1.k = t0
		if bad.is_empty():
			break
		for p in bad:
			var e = b[p[0]][p[1]]
			if e != null and not e.has("ob") and e.k < 6:
				e.k = rk()
		var g2 := 0
		var f2: Array = find()
		while not f2.is_empty() and g2 < 300:
			g2 += 1
			for q in f2:
				for p in q.cells:
					if not keep.has(str(p)):
						var e = b[p[0]][p[1]]
						if e != null and not e.has("ob") and e.k < 6:
							e.k = rk()
			f2 = find()
	teach = m.mv

# ------------------------------------------------------------------ rules
func stuck(e) -> bool:
	return e.has("ob")

func fixed(e) -> bool:
	return e != null and e.has("ob") and FIX.has(e.ob.t)

func rest(e) -> bool:
	return e != null and not e.get("dead", false) and not e.get("firing", false) and not e.get("swp", false) and not e.get("top", false) and not (e.fy > 0)

# fx.js kind + flow.js kind: only resting, plain crackers can match
func kind(r: int, c: int) -> int:
	var e = at2(r, c)
	if e == null or e.get("dead", false) or e.has("ob") or e.k >= 6 or e.k < 0:
		return -1
	return e.k if rest(e) else -1

func raw_k(r: int, c: int) -> int:
	if r < 0 or c < 0 or r >= R or c >= C:
		return -1
	var e = b[r][c]
	if e != null and not e.get("dead", false) and not e.has("ob") and not e.get("diya", false) and e.k >= 0 and e.k < 6:
		return e.k
	return -1

func find() -> Array:
	var M := {}
	var Hh := {}
	var V := {}
	for r in R:
		var c := 0
		while c < C:
			var k := kind(r, c)
			var n := 1
			while k >= 0 and kind(r, c + n) == k:
				n += 1
			if k >= 0 and n >= 3:
				for i in n:
					M[Vector2i(r, c + i)] = k
					Hh[Vector2i(r, c + i)] = n
			c += n
	for c in C:
		var r := 0
		while r < R:
			var k := kind(r, c)
			var n := 1
			while k >= 0 and kind(r + n, c) == k:
				n += 1
			if k >= 0 and n >= 3:
				for i in n:
					M[Vector2i(r + i, c)] = k
					V[Vector2i(r + i, c)] = n
			r += n
	var Sq := {}
	for r in R - 1:
		for c in C - 1:
			var k := kind(r, c)
			if k >= 0 and kind(r, c + 1) == k and kind(r + 1, c) == k and kind(r + 1, c + 1) == k:
				for p in [Vector2i(r, c), Vector2i(r, c + 1), Vector2i(r + 1, c), Vector2i(r + 1, c + 1)]:
					M[p] = k
					Sq[p] = 1
	var seen := {}
	var out: Array = []
	for s0 in M.keys():
		if seen.has(s0):
			continue
		var st: Array = [s0]
		var cells: Array = []
		var h := 0
		var v := 0
		var sq := false
		var kk: int = M[s0]
		seen[s0] = 1
		while not st.is_empty():
			var q: Vector2i = st.pop_back()
			cells.append([q.x, q.y])
			h = maxi(h, Hh.get(q, 0))
			v = maxi(v, V.get(q, 0))
			sq = sq or Sq.has(q)
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var z: Vector2i = q + d
				if M.get(z, -9) == kk and not seen.has(z):
					seen[z] = 1
					st.append(z)
		out.append({"cells": cells, "h": h, "v": v, "sq": sq, "k": kk})
	return out

func has_move() -> bool:
	for r in R:
		for c in C:
			var e = b[r][c]
			if e == null:
				continue
			if e.k >= 6:
				return true
			for o in [[r, c + 1], [r + 1, c]]:
				var f = at2(o[0], o[1])
				if f == null or stuck(e) or stuck(f):
					continue
				var t: int = e.k
				e.k = f.k
				f.k = t
				# only the two swapped cells can start a new match: check around them, not the whole board
				var ok := makes(r, c) or makes(o[0], o[1])
				f.k = e.k
				e.k = t
				if ok:
					return true
	return false

func shuffle() -> void:
	var L: Array = []
	for r in R:
		for c in C:
			var e = b[r][c]
			if e != null and e.k < 6 and e.k >= 0 and not e.has("ob"):
				L.append(e)
	var g := 0
	while true:
		var ks: Array = []
		for e in L:
			ks.append(e.k)
		ks.shuffle()
		for i in L.size():
			L[i].k = ks[i]
		g += 1
		if not ((not find().is_empty()) or not has_move()) or g >= 80:
			break

# b28: no shuffling; quietly recolour one tile to make a move
func make_move() -> bool:
	if has_move():
		return true
	var L: Array = []
	for r in R:
		for c in C:
			var e = b[r][c]
			if e != null and not e.has("ob") and not e.get("diya", false) and e.k >= 0 and e.k < 6:
				L.append(e)
	L.shuffle()
	for e in L:
		var k0: int = e.k
		for k in lv.colors:
			if k == k0:
				continue
			e.k = k
			if find().is_empty() and has_move():
				e.shakeT = 0.3
				return true
		e.k = k0
	return false

func run_at(r: int, c: int):
	var k := kind(r, c)
	if k < 0:
		return null
	var h := 1
	var v := 1
	var i := 1
	while kind(r, c + i) == k: h += 1; i += 1
	i = 1
	while kind(r, c - i) == k: h += 1; i += 1
	i = 1
	while kind(r + i, c) == k: v += 1; i += 1
	i = 1
	while kind(r - i, c) == k: v += 1; i += 1
	var sq := false
	for d in [[0, 0], [0, -1], [-1, 0], [-1, -1]]:
		var a: int = r + d[0]
		var bb: int = c + d[1]
		if kind(a, bb) == k and kind(a, bb + 1) == k and kind(a + 1, bb) == k and kind(a + 1, bb + 1) == k:
			sq = true
	return {"h": h, "v": v, "sq": sq}

func is_sp(m) -> bool:
	return m != null and (m.h >= 4 or m.v >= 4 or (m.h >= 3 and m.v >= 3) or m.sq)

func spmoves() -> Array:
	var out: Array = []
	for r in R:
		for c in C:
			for d in 2:
				var r2 := r + d
				var c2 := c + 1 - d
				var e = at2(r, c)
				var f = at2(r2, c2)
				if e == null or f == null or e.k < 0 or f.k < 0 or e.k >= 6 or f.k >= 6 or stuck(e) or stuck(f) or e.k == f.k:
					continue
				var t: int = e.k
				e.k = f.k
				f.k = t
				if is_sp(run_at(r, c)) or is_sp(run_at(r2, c2)):
					out.append({"r": r, "c": c, "dr": d, "dc": 1 - d})
				f.k = e.k
				e.k = t
	return out

func makes(r: int, c: int) -> bool:
	var k := kind(r, c)
	if k < 0:
		return false
	var m = run_at(r, c)
	if m.h >= 3 or m.v >= 3:
		return true
	return m.sq

func calm_lv() -> float:
	var i: int = lv.get("idx", 0)
	return 0.8 if i < 10 else (0.7 if i < 30 else 0.95)

func nudge(cells: Array, keep_clean: bool) -> bool:
	for t in 70:
		var p = cells[randi() % cells.size()]
		var e = at2(p[0], p[1])
		if e == null or e.has("ob") or e.k < 0 or e.k >= 6:
			continue
		var old: int = e.k
		e.k = rk()
		if keep_clean and not find().is_empty():
			e.k = old
			continue
		if not spmoves().is_empty():
			return true
	return false

func left() -> int:
	var n := 0
	for k in goal:
		n += maxi(0, goal[k])
	return n

func add_score(n: int) -> void:
	score += n
	score_changed.emit(score)

func count(k, r = null, c = null) -> void:
	var key = str(k)
	if goal.get(key, 0) > 0:
		goal[key] -= 1
		if r != null:
			fly.emit(key, cx(c), cy(r))
		goal_changed.emit(goal)

func sync() -> void:
	var n := {}
	var ch := false
	for t in OT:
		n[t] = 0
	for r in R:
		for c in C:
			var e = b[r][c]
			if e != null and e.has("ob"):
				n[e.ob.t] = n.get(e.ob.t, 0) + 1
	for k in fl:
		n[fl[k].t] = n.get(fl[k].t, 0) + 1
	for t in OT:
		if t == "jas":
			continue
		if goal.has(t) and goal[t] != n[t]:
			goal[t] = n[t]
			ch = true
	if ch:
		goal_changed.emit(goal)

# ------------------------------------------------------------------ effects (fx.js)
func ring(x: float, y: float, col: String, size: float = 70.0, w: float = 8.0) -> void:
	fx.append({"k": "ring", "x": x, "y": y, "a": 0.0, "col": Color(col), "sz": size, "w": w, "l": 0.32})

# b30 cut: fewer pieces per blast, fewer still when busy or on a light phone
func _cut(n: int) -> int:
	var L := fx.size()
	if L > 160: return maxi(1, ceili(n * 0.12))
	if L > 120 or lite: return maxi(1, ceili(n * 0.3))
	return maxi(1, ceili(n * 0.5))

func spark(x: float, y: float, n: int, col, sp: float = 330.0, up: float = 60.0) -> void:
	n = _cut(n)
	for i in n:
		var a := randf() * 6.283
		var v := rnd(0.3, 1.0) * sp
		var cc = col if col is String else col[i % col.size()]
		fx.append({"k": "spark", "x": x, "y": y, "vx": cos(a) * v, "vy": sin(a) * v - up, "col": Color(cc), "a": 0.0, "l": rnd(0.3, 0.65)})

func spark2(x: float, y: float, n: int, cols: Array, sp: float, life: float = 0.0) -> void:
	# 10 Dec combo lag: fewer new sparks when the screen is already full of them (big combos)
	var L := fx.size() * (2 if lite else 1)   # 14 Dec: weak phones (lite) cut sooner
	if lite:
		n = maxi(1, n / 2)
	if L > 420:
		n = maxi(1, n / 4)
	elif L > 260:
		n = maxi(1, n / 2)
	for i in n:
		var a := randf() * 6.283
		var v := rnd(0.3, 1.0) * sp
		fx.append({"k": "spark", "x": x, "y": y, "vx": cos(a) * v, "vy": sin(a) * v, "col": Color(cols[i % cols.size()]), "a": 0.0, "l": life if life > 0.0 else rnd(0.3, 0.5)})

func burst(x: float, y: float, cols: Array, n: int, sp: float = 300.0) -> void:
	n = _cut(n)
	for i in n:
		var a := float(i) / n * 6.283
		var v := sp * rnd(0.72, 1.0)
		fx.append({"k": "spark", "x": x, "y": y, "vx": cos(a) * v, "vy": sin(a) * v, "col": Color(cols[i % cols.size()]), "a": 0.0, "l": rnd(0.5, 0.8), "g": 320.0, "w": 3.4})
	ring(x, y, cols[0], 130, 9)

func puff(x: float, y: float, col: String = "#FFFFFF", r: float = 10.0) -> void:
	fx.append({"k": "puff", "x": x, "y": y, "r": r, "col": Color(col), "a": 0.0, "l": 0.45, "vy": -rnd(8, 28), "vx": rnd(-14, 14)})

func obj(fn: Callable, l: float) -> void:
	fx.append({"k": "obj", "fn": fn, "a": 0.0, "l": l})

func pop(x: float, y: float, col: String, pw: float) -> void:
	var cc := Color(col)
	obj(func(t, dt):
		var q := minf(t / 0.2, 1.0)
		var rr := 14.0 + 30.0 * pw * sqrt(q)
		var al := 1.0 - q
		draw_circle(Vector2(x, y), rr, Color("#FF7A1A", al))
		draw_circle(Vector2(x, y), rr * 0.74, Color(cc, al))
		draw_circle(Vector2(x, y), rr * 0.48, Color("#FFE16B", al))
		draw_circle(Vector2(x, y), rr * 0.24, Color(1, 1, 1, al))
		return q < 1.0, 0.2)

# ------------------------------------------------------------------ hits
func hit(r: int, c: int, o: Dictionary = {}) -> void:
	var e = at2(r, c)
	if e == null:
		return
	# feel.js: a special hit by another special fires at once (step 2)
	if e.k >= 6 and not e.get("firing", false) and not e.get("dead", false) and not e.has("ob") and not (e.get("safe", 0.0) > clock):
		var d: float = o.get("d", 0.0)
		e.firing = true
		e.shakeT = 0.12
		at(d + 0.04, func():
			var f = at2(r, c)
			if not is_same(f, e):
				return
			busy = true
			special_sound(e.k)
			go(r, c, e.k, 0, 0))
		return
	var ok: bool = not e.get("dead", false) and not e.get("diya", false) and not (e.get("safe", 0.0) > clock) and not e.has("ob") and not (e.k >= 6 and not e.get("firing", false))
	if e.get("dead", false) or e.get("diya", false) or e.get("safe", 0.0) > clock:
		return
	if e.has("ob"):
		if o.has("src"):
			blast_src = o.src
		elif o.has("dx") or o.has("dy"):
			blast_src = Vector2(cx(c), cy(r)) - Vector2(o.get("dx", 0.0), o.get("dy", 0.0)).normalized() * U
		else:
			blast_src = null
		hit_ob(e, [r, c], true)
		blast_src = null
		return
	if e.k >= 6 and not e.get("firing", false):
		e.queued = true
		return
	e.dead = true
	e.p = 1
	var dd: float = o.get("d", 0.0)
	if dd == 0.0:
		dd = 0.05
	at(dd, smash.bind(r, c, o))
	if ok:
		add_score(roundi(30.0 * (1.0 + minf(casc, 6) * 0.4)))

func smash(r: int, c: int, o: Dictionary = {}) -> void:
	var e = b[r][c]
	if e == null:
		return
	if not e.has("ob") and not e.get("diya", false) and e.k >= 0 and e.k < 6 and not ended:
		mN += 1
		meter.emit(mN)
	if e.has("ob"):
		hit_ob(e, [r, c], true)
		return
	if e.k < 6 and e.k >= 0:
		count(e.k, r, c)
	hit_fl(r, c)
	var x := cx(c)
	var y := cy(r)
	var lite_hit: bool = not (o.get("pw", 1.0) > 1.0) and not o.get("d2", false)
	if lite_hit:
		# b27 "small pieces": a soft pop, two halves of the cracker, a few specks
		var col: String = COLS.get(e.k, "#FFB800")
		pop(x, y, col, 0.35)
		if e.k >= 0 and e.k < T.size() and T[e.k] != null:
			deb.small(T[e.k], x, y + 0.0, U)
		spark(x, y, 3, [col, "#FFFFFF"], 190)
		b[r][c] = null
		return
	# fx.js big smash (special hits)
	var col2: String = COL[e.k] if e.k >= 0 and e.k < 6 else "#FFB800"
	var pw: float = o.get("pw", 1.0) * 1.25
	pop(x, y, col2, pw)
	for po in polys:
		var mx: float = (po[1].x + po[3].x) / 2.0 - 0.5
		var my: float = (po[1].y + po[3].y) / 2.0 - 0.5
		var v := rnd(190, 360) * pw
		fx.append({"k": "shard", "po": po, "im": T[e.k] if e.k >= 0 and e.k < T.size() else null, "x": x, "y": y, "z": 0.0,
			"vx": mx * v * 1.5 + o.get("dx", 0.0), "vy": my * v * 1.5 - 90.0 + o.get("dy", 0.0), "vz": rnd(160, 420) * pw,
			"r": 0.0, "vr": rnd(-14, 14), "f": rnd(0, 6), "vf": rnd(7, 16), "a": 0.0})
	spark(x, y, 20, [col2, "#FFFFFF", "#FFD24A", "#FF7A1A"], 360.0 * pw)
	ring(x, y, "#FFC62B", U * 0.8, 4)
	b[r][c] = null

func hit_ob(e: Dictionary, p: Array, blast_: bool) -> void:
	if not e.has("ob"):
		return
	var o: Dictionary = e.ob
	var t: String = o.t
	if t == "hole" or t == "basket" or t == "shut":
		return
	if t == "big":
		if o.B.t == "eleph":
			_eleph_hit(o.B, p, blast_)
		else:
			hit_big(o.B, blast_)
		return
	if e.get("safe", 0.0) > clock or o.get("dying", false):
		return
	if CMBrk.is_brk(t):
		_hit_brk(e, p, blast_)
		return
	var x := cx(p[1])
	var y := cy(p[0])
	var S := U - 4.0
	var Lx := x - S / 2.0
	var Ty := y - S / 2.0
	var pw := 1.3 if blast_ else 1.0
	e.safe = clock + 0.3
	o.hp -= 1
	o.sq = 1.0
	o.fl = 1.0
	var dead: bool = o.hp <= 0
	ring(x, y, "#FFFFFF", S * 0.9, 5)
	if sfx:
		if t == "coin":
			sfx.coin(randi() % 8)
		elif dead:
			# 26 Nov: real wood-crate break (his Pixabay file) when any crate breaks; the steel crate's
			# first hit (bands snap) = a short, softer crack
			sfx.ob("ob_crate", 1.0, 1.0)
		else:
			sfx.ob("ob_crate_hit", 1.0, 0.95)
	if t == "coin":
		deb.bits(x, y, 9, ["#FFD23F", "#FFF3B0", "#F5A623"], 5, 1)
		spark(x, y, 10, ["#FFE27A", "#FFFFFF"], 200)
	if t == "crate" or (t == "steel" and dead):
		deb.chunks(IC.crate, Lx, Ty, S, 1, 4, pw, {"poly": false})
		deb.bits(x, y, 10, ["#B9772F", "#8A5520", "#E8123C"], 6, pw)
	elif t == "steel":
		deb.bits(x, Ty + S * 0.25, 10, ["#E8402C", "#FFD24A", "#B0700C"], 5, 1)
		deb.chunks(IC.crate2_top, Lx, Ty, S, 2, 2, 1.1, {"poly": false})
	if dead:
		_ob_gone(e, p)

# 20 Nov: a fixed obstacle (crate, steel, breakables) sat on a hidden cracker that just appeared in its place when it
# broke. Now the cell empties, so the crackers above fall in and new ones come from the top. Gold floor (fl) stays.
func _ob_gone(e: Dictionary, p: Array) -> void:
	var fixed_ob: bool = e.has("ob") and FIX.has(e.ob.t)
	if e.has("ob") and String(e.ob.t) != "gold":
		daily_ev.emit("break", 1)
	e.erase("ob")
	var r: int = p[0]
	var c: int = p[1]
	if fixed_ob and r >= 0 and r < R and c >= 0 and c < C and b[r][c] == e:
		b[r][c] = null
	sync()

# one hit on a breakable: its own sound and effect (CMBrk); cracks / flames play before the cell is free
const BRK_SND := {"pot": ["ob_pot", "ob_pot"], "soda": ["ob_soda", "ob_soda"], "coco": ["ob_coco_knock", "ob_coco_split"],
	"match": ["ob_match_flick", "ob_match_spark"], "news": ["ob_news_loose", "ob_news_burst"], "bangle": ["ob_bangle", "ob_bangle"],
	"gift": ["ob_gift_tear", "ob_gift_open"], "dstack": ["ob_diya", "ob_diya"],
	"smoke": ["ob_news_loose", "ob_news_loose"], "jas": ["ob_jas", "ob_jas"], "lamp": ["ob_match_flick", "ob_match_spark"]}   # 9 Dec Area 5
func _hit_brk(e: Dictionary, p: Array, blast_: bool) -> void:
	var o: Dictionary = e.ob
	var t: String = o.t
	var x := cx(p[1])
	var y := cy(p[0])
	o.hp -= 1
	o.sq = 1.0
	o.fl = 0.6
	var dead: bool = o.hp <= 0
	e.safe = clock + 0.3
	if sfx:
		var nm: String = BRK_SND[t][1 if dead else 0]
		sfx.ob(nm, 1.8, randf_range(0.96, 1.05))   # 24 Nov: all obstacles loud (bangle = plate smash)
	var src = blast_src
	if blast_ and src != null:
		brk.boom(x, y, U * 0.98)
	var d: float = brk.hit(t, o.hp, x, y, U * 0.98, src)
	if dead and t == "smoke":
		smoke_cut = true
	if dead and t == "jas":
		count("jas", p[0], p[1])
		if goal.get("jas", 0) <= 0:
			at(0.15, func(): snd("ob_jas_last", {"v": 0.8}))   # 10 Dec: the last jasmine = a small bell chime
	if dead and t == "lamp":
		var rr: int = p[0]
		var cc: int = p[1]
		at(d + 0.12, func(): _fire_cross(rr, cc))
	if dead:
		if d > 0.0:
			o.dying = true
			e.safe = clock + d + 0.05
			at(d, func():
				if e.has("ob") and e.ob.get("dying", false):
					_ob_gone(e, p))
		else:
			_ob_gone(e, p)

func hit_fl(r: int, c: int) -> void:
	var key := "%d,%d" % [r, c]
	if not fl.has(key):
		return
	var f: Dictionary = fl[key]
	if f.get("safe", 0.0) > clock:
		return
	f.safe = clock + 0.3
	f.hp -= 1
	var x := cx(c)
	var y := cy(r)
	var S := U - 4.0
	if f.t == "gold":
		deb.chunks(IC.goldfloor, x - S / 2, y - S / 2, S, 2, 2, 0.9, {"g": 1100.0})
		spark(x, y, 16, ["#FFF3B0", "#FFD24A", "#FFFFFF"], 240)
		ring(x, y, "#FFE58A", S * 0.8, 4)
	if sfx:
		if f.t == "gold":
			sfx.ob("ob_gold", 1.0, rnd(0.94, 1.1))   # 27 Nov: his coin clink (double), not paper
		else:
			sfx.ob("paper", 1.3)
	if f.hp <= 0:
		fl.erase(key)
		if f.t == "gold":
			gold_changed()
		sync()

# 4 Dec: smart special spot (off with -- --nosmart for balance checks)
var SMART_SP := not Array(OS.get_cmdline_user_args()).has("--nosmart")
func _cell_next_to_special(cells: Array):
	var best = null
	for z in cells:
		for d in [[1, 0], [-1, 0], [0, 1], [0, -1]]:
			var e = at2(z[0] + d[0], z[1] + d[1])
			if e == null or e.has("ob") or e.has("toy"):
				continue
			if int(e.get("k", -1)) >= 6:
				var inside := false
				for w in cells:
					if w[0] == z[0] + d[0] and w[1] == z[1] + d[1]:
						inside = true
				if not inside:
					return z
	# 7 Dec combo lever a: no special touching -> the matched cell closest (<= 2 away) to a special
	var bd := 3
	for r in R:
		for c in C:
			var e = b[r][c]
			if e == null or e.has("ob") or e.get("dead", false) or int(e.get("k", -1)) < 6:
				continue
			var inside2 := false
			for w in cells:
				if w[0] == r and w[1] == c:
					inside2 = true
			if inside2:
				continue
			for z in cells:
				var dd: int = absi(z[0] - r) + absi(z[1] - c)
				if dd < bd:
					bd = dd
					best = z
	return best

# ------------------------------------------------------------------ a match
func blast(g: Array, pref) -> void:
	buzz.emit(12, 0.25)
	_land_buzzed = false
	var mk := false
	var seen := {}
	for q in g:
		for p in q.cells:
			for d in [[1, 0], [-1, 0], [0, 1], [0, -1]]:
				var a: int = p[0] + d[0]
				var bb: int = p[1] + d[1]
				var e = at2(a, bb)
				var id := "%d,%d" % [a, bb]
				if e != null and e.has("ob") and not seen.has(id):
					seen[id] = 1
					hit_ob(e, [a, bb], false)
				if e != null and not seen.has("f" + id):
					seen["f" + id] = 1
					hit_fl(a, bb)
	for q in g:
		var type = null
		if ended: pass
		elif maxi(q.h, q.v) >= 5: type = "matchbox"
		elif q.h >= 3 and q.v >= 3: type = "atom"
		elif q.h == 4 or q.v == 4: type = "rocket"
		elif q.sq: type = "chakra"
		var need := {"rocket": 1, "matchbox": 2, "chakra": 4, "atom": 7}
		if type != null and lv.get("idx", 0) < need.get(type, 0):
			type = null
		var sp = null
		if type != null:
			if pref != null:
				for p in pref:
					if sp == null:
						for z in q.cells:
							if z[0] == p[0] and z[1] == p[1]:
								sp = p
			# 4 Dec (more combos, Dream Mania): if a cell of THIS match touches a special already on the board,
			# the new special forms there, so the two sit side by side. Same number of specials; never a random spot.
			var nb = _cell_next_to_special(q.cells) if SMART_SP else null
			if nb != null:
				sp = nb
			if sp == null:
				sp = q.cells[q.cells.size() >> 1]
		var i := 0
		for p in q.cells:
			var e = b[p[0]][p[1]]
			if e == null:
				i += 1
				continue
			if e.has("ob"):
				hit_ob(e, p, false)
				i += 1
				continue
			if sp != null and p[0] == sp[0] and p[1] == sp[1]:
				hit_fl(p[0], p[1])
				count(q.k, p[0], p[1])
				e.k = (15 if q.h == 4 else (6 if q.v == 4 else 15)) if type == "rocket" else ID[type]
				e.safe = clock + 0.5
				ring(cx(p[1]), cy(p[0]), "#FFC62B", U * 1.6, 9)
				burst(cx(p[1]), cy(p[0]), ["#FFD24A", "#FFFFFF", "#FF7A1A"], 18, 260)
				flash = maxf(flash, 0.25)
				mk = true
				daily_ev.emit("make_" + String(type), 1)
				add_score(150)
			else:
				hit(p[0], p[1], {"d": 0.02 + i * 0.016})
			i += 1
	if sfx:
		var n := 0
		for q in g:
			if n >= 4:
				break
			sfx.match_sound(casc, q.cells.size() >= 4)
			n += 1
		if mk:
			sfx.play("sparkler", 0.4, 1.6, 0.0, 0.22)
	finish(0.24)

func finish(t: float) -> void:
	fin_t = maxf(fin_t, clock + t)


# ------------------------------------------------------------------ flow.js: gravity, falling, swaps
func mov(e) -> bool:
	return not e.get("dead", false) and not e.get("firing", false) and not e.get("swp", false) and not e.get("top", false) and not fixed(e)

func gravity() -> bool:
	var moved_any := false
	var born: Array = []
	for c in C:
		var r := R - 1
		var spawn := 0
		while r >= 0:
			if hole(r, c):
				r -= 1
				continue
			var e = b[r][c]
			if e != null:
				r -= 1
				continue
			var q := r - 1
			var src := -1
			var top := true
			var bar := -1
			while q >= 0:
				if hole(q, c):
					q -= 1
					continue
				var f = b[q][c]
				if f != null:
					if mov(f): src = q
					elif fixed(f): bar = q
					else: top = false
					break
				q -= 1
			if src < 0 and top and _portal_in.has(c):
				# 25 Nov portal: this column's top is fed from the bottom of a left-board column
				var po: Array = _portal_in[c]
				var f3 = b[po[0]][po[1]]
				if f3 != null and mov(f3) and not (f3.fy > 0) and r >= int(po[2]):
					b[r][c] = f3
					b[po[0]][po[1]] = null
					f3.fy = (r - int(po[2]) + 1) * U
					f3.v = 0.0
					f3.wt = 0.0
					f3.bo = 0.0
					f3.ported = 1
					moved_any = true
				r -= 1
				continue
			if src >= 0:
				var f2 = b[src][c]
				b[r][c] = f2
				b[src][c] = null
				if not (f2.fy > 0):
					f2.wt = 0.0
				f2.fy = f2.fy + (r - src) * U
				f2.bo = 0.0
				moved_any = true
				r -= 1
				continue
			if top:
				var n := tile(rk())
				if toy_spawn > 0 and toy_kind != "" and not ended and _toys_on_board() < 2:
					toy_spawn -= 1
					_make_toy(n, toy_kind)
				n.fy = ((r - bar) * U * 0.6 if bar >= 0 else (r + 1) * U + U * 0.15) + spawn * U
				n.v = 0.0
				n.fresh = 1
				n.wt = 0.0
				b[r][c] = n
				born.append([r, c])
				spawn += 1
				moved_any = true
				r -= 1
				continue
			r -= 1
	if not born.is_empty():
		luck(born)
		if casc >= CHAIN_CAP and not ended:
			quiet(born)
	return moved_any

# after CHAIN_CAP chains: give each new cracker a colour that makes no match where it will land
# (b already holds the final places, raw_k reads them without waiting for the fall)
func quiet(born: Array) -> void:
	for q in born:
		var n = b[q[0]][q[1]]
		if n == null or n.k < 0 or n.k >= 6 or n.get("lucky", 0):
			continue
		if not makes_raw(q[0], q[1]):
			continue
		var ks: Array = lv.colors.duplicate()
		ks.shuffle()
		for k in ks:
			n.k = k
			if not makes_raw(q[0], q[1]):
				break

func makes_raw(r: int, c: int) -> bool:
	var k := raw_k(r, c)
	if k < 0:
		return false
	var h := 1
	var v := 1
	var i := 1
	while raw_k(r, c + i) == k: h += 1; i += 1
	i = 1
	while raw_k(r, c - i) == k: h += 1; i += 1
	i = 1
	while raw_k(r + i, c) == k: v += 1; i += 1
	i = 1
	while raw_k(r - i, c) == k: v += 1; i += 1
	if h >= 3 or v >= 3:
		return true
	for d in [[0, 0], [0, -1], [-1, 0], [-1, -1]]:
		var a: int = r + d[0]
		var bb: int = c + d[1]
		if raw_k(a, bb) == k and raw_k(a, bb + 1) == k and raw_k(a + 1, bb) == k and raw_k(a + 1, bb + 1) == k:
			return true
	return false

# b27 lucky refills
func shape_sc(r: int, c: int) -> Dictionary:
	var k := raw_k(r, c)
	if k < 0:
		return {"sc": 0}
	var h: Array = [[r, c]]
	var v: Array = [[r, c]]
	var sq: Array = []
	var i := c - 1
	while raw_k(r, i) == k: h.append([r, i]); i -= 1
	i = c + 1
	while raw_k(r, i) == k: h.append([r, i]); i += 1
	i = r - 1
	while raw_k(i, c) == k: v.append([i, c]); i -= 1
	i = r + 1
	while raw_k(i, c) == k: v.append([i, c]); i += 1
	for a in [-1, 0]:
		for bb in [-1, 0]:
			if raw_k(r + a, c + bb) == k and raw_k(r + a + 1, c + bb) == k and raw_k(r + a, c + bb + 1) == k and raw_k(r + a + 1, c + bb + 1) == k:
				sq = [[r + a, c + bb], [r + a + 1, c + bb], [r + a, c + bb + 1], [r + a + 1, c + bb + 1]]
	var sc := 4 if (h.size() >= 5 or v.size() >= 5) else (3 if (h.size() >= 3 and v.size() >= 3) else (2 if (h.size() == 4 or v.size() == 4) else (2 if not sq.is_empty() else 0)))
	return {"sc": sc, "cells": h + v + sq}

func luck(born: Array) -> void:
	var p: float = lv.get("luck", 0.0)
	var li := int(lv.get("idx", 0))
	if li >= 30:
		p = 0.0   # 23 Nov: from level 31 new crackers are never set up to match
	elif li < 5:
		p = minf(p, 0.25)   # 5 Dec: fewer free specials (learning levels)
	else:
		p = minf(p, 0.15)   # 5 Dec: fewer free specials, combos from player shapes stay
	if p <= 0.0 or ended or over or casc >= CHAIN_CAP or randf() > p:
		return
	var sp: Array = []
	for r in R:
		for c in C:
			var e = b[r][c]
			if e != null and not e.get("dead", false) and not e.has("ob") and e.k >= 6:
				sp.append([r, c])
	var best = null
	var bs := 0.0
	var near := randf() < 0.85   # 7 Dec combo lever b: luck specials land next to a special
	for q in born:
		var n = b[q[0]][q[1]]
		if n == null or n.k >= 6 or n.k < 0:
			continue
		var k0: int = n.k
		for k in lv.colors:
			n.k = k
			var sh := shape_sc(q[0], q[1])
			if sh.sc > 0:
				var sc: float = sh.sc + randf()
				if near and not sp.is_empty():
					var d := 99
					for a in sh.cells:
						for z in sp:
							d = mini(d, absi(a[0] - z[0]) + absi(a[1] - z[1]))
					if d <= 1:
						sc += 10
					elif d == 2:
						sc += 6
				if sc > bs:
					bs = sc
					best = [q, k]
		n.k = k0
	if best != null:
		var n = b[best[0][0]][best[0][1]]
		n.k = best[1]
		n.lucky = 1

func fall(dt: float) -> Dictionary:
	var landed := false
	var any := false
	for r in R:
		for c in C:
			var e = b[r][c]
			if e == null:
				continue
			if e.fy > 0:
				any = true
				if e.get("wt", 0.0) > 0.0:
					e.wt -= dt
					continue
				e.v = minf(e.v + GRAV * dt, VMAX)
				var st: float = e.v * dt
				if e.fy < U * 0.45:
					st *= maxf(0.35, e.fy / (U * 0.45))
				e.fy -= st
				if e.fy <= 0.6:
					e.fy = 0.0
					e.v = 0.0
					e.bo = 0.0
					landed = true
					if e.get("fresh", 0):
						e.fresh = 0
						calm(r, c, e)
					elif casc >= CHAIN_CAP + 1 and not ended and not no_match and e.k >= 0 and e.k < 6 and not e.has("ob"):
						# hard stop: from the 3rd chain on, a falling cracker never lands into a match
						var kk: int = e.k
						var t := 0
						while t < 6 and makes(r, c):
							e.k = rk()
							t += 1
						if makes(r, c):
							e.k = kk
			elif e.get("bo", 0.0) > 0.0:
				e.bo = maxf(0.0, e.bo - dt)
	return {"landed": landed, "any": any}

func calm(r: int, c: int, e: Dictionary) -> void:
	if e.get("lucky", 0):
		e.lucky = 0
		return
	# after the 2nd chain in one move, new crackers never land into a match (no long auto chains)
	var p: float = 1.0 if casc >= CHAIN_CAP else calm_lv()
	if ended or e.k < 0 or e.k >= 6 or randf() > p:
		return
	var kk: int = e.k
	var t := 0
	while t < 6 and makes(r, c):
		e.k = rk()
		t += 1
	if makes(r, c):
		e.k = kk

func resting() -> bool:
	if not ev.is_empty():
		return false
	for r in R:
		for c in C:
			var e = b[r][c]
			if e == null:
				if not hole(r, c):
					return false
				continue
			if e.fy > 0 or e.get("dead", false) or e.get("firing", false) or e.get("swp", false) or e.get("top", false):
				return false
	return true

func settled() -> bool:
	if not ev.is_empty():
		return false
	for f in fx:
		if f.k == "obj":
			return false
	for r in R:
		for c in C:
			var e = b[r][c]
			if e == null:
				if not hole(r, c):
					return false
				continue
			if e.fy > 0 or e.get("dead", false) or e.get("firing", false) or e.get("swp", false) or e.get("top", false):
				return false
	return true

static func back(t: float) -> float:
	var c1 := 1.4
	var c3 := c1 + 1.0
	return 1.0 + c3 * pow(t - 1.0, 3) + c1 * pow(t - 1.0, 2)

func swap(r: int, c: int, tr: int, tc: int, done: Callable) -> void:
	var a = b[r][c]
	var n = b[tr][tc]
	var dx := tc - c
	var dy := tr - r
	b[r][c] = n
	b[tr][tc] = a
	a.swp = true
	a.top = true
	a.lift = 0.0
	if n != null:
		n.swp = true
	obj(func(t, dt):
		var f := minf(t / SWAP, 1.0)
		var e := back(f)
		a.sx = -dx * (1.0 - e)
		a.sy = -dy * (1.0 - e)
		a.lift = sin(f * PI)
		if n != null:
			n.sx = dx * (1.0 - e)
			n.sy = dy * (1.0 - e)
		if f >= 1.0:
			a.sx = 0.0
			a.sy = 0.0
			a.top = false
			a.lift = 0.0
			a.swp = false
			if n != null:
				n.sx = 0.0
				n.sy = 0.0
				n.swp = false
			done.call(is_same(b[tr][tc], a), n != null and is_same(b[r][c], n))
			return false
		return true, SWAP + 0.05)

func spend() -> void:
	moved = true
	hl = null
	moves -= 1
	casc = 0
	teach = null
	moves_changed.emit(moves)

func act(r: int, c: int, dr: int, dc: int, retry: bool = false) -> void:
	if over or moves <= 0 or stopped or paused:
		return
	var e = at2(r, c)
	var t = at2(r + dr, c + dc)
	if e == null:
		return
	if stuck(e):
		if sfx: sfx.play("nope", 0.5)
		return
	if not rest(e):
		if not retry: later(r, c, dr, dc)
		return
	if t == null:
		if e.k >= 6: use(r, c, 0, 0)
		return
	if stuck(t):
		if e.k >= 6: use(r, c, 0, 0)
		elif sfx: sfx.play("nope", 0.5)
		return
	if not rest(t):
		if not retry: later(r, c, dr, dc)
		return
	if e.k >= 6 or t.k >= 6:
		buzz.emit(6, 0.1)   # 7 Dec: swapping a special is felt like any swap
	if e.k >= 6 and t.k >= 6:
		combo(r, c, r + dr, c + dc)
		return
	if e.k >= 6:
		use(r, c, dr, dc)
		return
	if t.k >= 6:
		use(r + dr, c + dc, -dr, -dc)
		return
	var r2 := r + dr
	var c2 := c + dc
	if sfx: sfx.play("swap", 0.6)
	buzz.emit(6, 0.1)
	swap(r, c, r2, c2, func(okA, okB):
		var g: Array = []
		for q in find():
			for p in q.cells:
				if (p[0] == r and p[1] == c) or (p[0] == r2 and p[1] == c2):
					g.append(q)
					break
		if g.is_empty():
			if okA and okB:
				if sfx: sfx.play("nope", 0.5)
				swap(r2, c2, r, c, func(_a, _b): pass)
			return
		spend()
		blast(g, [[r2, c2], [r, c]]))

func later(r: int, c: int, dr: int, dc: int) -> void:
	pq = {"r": r, "c": c, "dr": dr, "dc": dc, "t": clock}

func tap_sp(r: int, c: int) -> void:
	var e = at2(r, c)
	if e == null or e.k < 6 or over or moves <= 0:
		return
	if rest(e) and not e.get("queued", false):
		use(r, c, 0, 0)
	else:
		pq = {"r": r, "c": c, "tap": 1, "t": clock}

func use(r: int, c: int, dr: int, dc: int) -> void:
	var e = b[r][c]
	spend()
	if e.k in [8, 9, 10, 12, 14]:
		big.emit()
	special_sound(e.k)
	go(r, c, e.k, dr, dc)

# ------------------------------------------------------------------ end of turn (fx.js onDone + b28)
func on_done() -> void:
	if not over and not has_move():
		make_move()
	sync()
	if over:
		return
	if toy_exit():
		return
	if left() == 0:
		over = true
		busy = true
		level_won.emit(moves)
		return
	if fire_next():
		return
	var g := find() if not no_match else []
	if not g.is_empty():
		casc += 1
		busy = true
		cheer.emit(casc)
		blast(g, null)
		return
	if moved:
		moved = false
		if not over and _turn_end():
			return
		if left() == 0:
			over = true
			busy = true
			level_won.emit(moves)
			return
	if moves <= 0:
		over = true
		busy = true
		level_lost.emit()
		return

func fire_next() -> bool:
	for r in R:
		for c in C:
			var e = b[r][c]
			if e != null and e.get("queued", false):
				e.queued = false
				busy = true
				special_sound(e.k)
				go(r, c, e.k, 0, 0)
				return true
	return false

# b28 hidden holes open when a neighbour opens
func open_holes() -> void:
	var L: Array = lv.hide
	if L.is_empty() or holes_done:
		return
	var open: Array = []
	for p in L:
		if not _is_hole(p[0], p[1]):
			continue
		for d in [[1, 0], [-1, 0], [0, 1], [0, -1]]:
			var r: int = p[0] + d[0]
			var c: int = p[1] + d[1]
			if r < 0 or c < 0 or r >= R or c >= C or hole(r, c):
				continue
			var e = b[r][c]
			if not _is_hole(r, c) and (e == null or not e.has("ob")):
				open.append(p)
	if open.is_empty():
		return
	var seen := {}
	var q: Array = open.duplicate()
	while not q.is_empty():
		var p = q.pop_back()
		var k := str(p)
		if seen.has(k) or not _is_hole(p[0], p[1]):
			continue
		seen[k] = 1
		b[p[0]][p[1]] = null
		spark(cx(p[1]), cy(p[0]), 6, ["#FFD24A", "#FFFFFF"], 140)
		for d in [[1, 0], [-1, 0], [0, 1], [0, -1]]:
			q.append([p[0] + d[0], p[1] + d[1]])
	var any := false
	for p in L:
		if _is_hole(p[0], p[1]):
			any = true
	if not any:
		holes_done = true
	if sfx: sfx.play("pop", 0.4)

func _is_hole(r: int, c: int) -> bool:
	var e = at2(r, c)
	return e != null and e.has("ob") and e.ob.t == "hole"

# ------------------------------------------------------------------ frame
func _process(delta: float) -> void:
	var _t0 := Time.get_ticks_usec()
	# real time on every phone (18 Nov): a slow frame is split into small steps instead of being cut,
	# so swaps, falls and blasts take the same time at 15 fps as at 60 fps (no slow motion)
	_process2(delta)
	perf_add("logic", Time.get_ticks_usec() - _t0)

var _land_buzzed := true
func _process2(delta: float) -> void:
	if b.is_empty() or stopped:
		return
	var dt := minf(delta, 0.1) * gspeed
	if stop > 0.0:
		stop -= dt
		dt *= 0.06
	frame_dt = dt
	open_holes()
	gravity()
	var f := fall(dt)
	if not over and not paused:
		if f.landed and not _land_buzzed:
			_land_buzzed = true
			buzz.emit(8, 0.15)   # once per cascade
		if f.landed or dirty:
			dirty = false
			# once the goal is done (or the end sequence runs) new crackers only fall, they do not match again
			var g := find() if not (no_match or left() == 0) else []
			if not g.is_empty():
				casc += 1
				cheer.emit(casc - 1 if casc >= 4 else mini(casc, 2))
				blast(g, null)
		if pq != null:
			if clock - pq.t > 1.2:
				pq = null
			else:
				var e = at2(pq.r, pq.c)
				if e != null and rest(e):
					var q = pq
					pq = null
					if q.has("tap"): tap_sp(q.r, q.c)
					else: act(q.r, q.c, q.dr, q.dc, true)
	clock += dt
	var due: Array = []
	var rest_ev: Array = []
	for e in ev:
		if e.t <= clock: due.append(e)
		else: rest_ev.append(e)
	ev = rest_ev
	for e in due:
		e.f.call()
	flash *= 0.84
	var st := settled()
	if not st or _anim or flash > 0.02 or hl != null or not fx.is_empty() or absf(dim - _last_dim) > 0.001:
		_quiet = 0
	else:
		_quiet += 1
	if _quiet < 3 or _quiet % 15 == 0:
		queue_redraw()
	if st:
		stall = 0.0
		if not was_rest:
			was_rest = true
			busy = false
			if not over and not stopped:
				on_done()
	else:
		was_rest = false
		busy = true
		_unstick(dt)

func _unstick(dt: float) -> void:
	for f in fx:
		if f.k == "obj":
			stall = 0.0
			return
	if not ev.is_empty():
		stall = 0.0
		return
	stall += dt
	if stall < 4.0:
		return
	stall = 0.0
	for r in R:
		for c in C:
			var e = b[r][c]
			if e == null:
				continue
			if e.get("dead", false):
				b[r][c] = null
			else:
				e.firing = false
				e.swp = false
				e.top = false
				e.sx = 0.0
				e.sy = 0.0
				if e.fy < 0: e.fy = 0.0

# ------------------------------------------------------------------ input (flow.js bind)
func _unhandled_input(event: InputEvent) -> void:
	_quiet = 0
	if b.is_empty() or over:
		return
	if event is InputEventScreenTouch:
		var p: Vector2 = make_input_local(event).position
		if event.pressed:
			var c := int(floor((p.x - OX) / U))
			var r := int(floor((p.y - OY) / U))
			if at2(r, c) == null:
				return
			arm = {"r": r, "c": c, "x": p.x, "y": p.y}
		else:
			var a = arm
			arm = null
			if a != null:
				tap_sp(a.r, a.c)
	elif event is InputEventScreenDrag:
		var a = arm
		if a == null:
			return
		var p: Vector2 = make_input_local(event).position
		var dx: float = p.x - a.x
		var dy: float = p.y - a.y
		if absf(dx) < U * 0.24 and absf(dy) < U * 0.24:
			return
		arm = null
		var dr := 0
		var dc := 0
		if absf(dx) > absf(dy): dc = 1 if dx > 0 else -1
		else: dr = 1 if dy > 0 else -1
		act(a.r, a.c, dr, dc)

# ------------------------------------------------------------------ drawing (fx.js draw)
func rr_poly(x: float, y: float, w: float, h: float, rad: float) -> PackedVector2Array:
	rad = minf(rad, minf(w, h) / 2.0)
	var pts := PackedVector2Array()
	var cs := [[x + w - rad, y + rad, -PI / 2], [x + w - rad, y + h - rad, 0.0], [x + rad, y + h - rad, PI / 2], [x + rad, y + rad, PI]]
	for cc in cs:
		for i in 5:
			var a: float = cc[2] + i / 4.0 * PI / 2
			pts.append(Vector2(cc[0] + cos(a) * rad, cc[1] + sin(a) * rad))
	return pts

func fill_rr(x: float, y: float, w: float, h: float, rad: float, col: Color) -> void:
	draw_colored_polygon(rr_poly(x, y, w, h, rad), col)

func stroke_rr(x: float, y: float, w: float, h: float, rad: float, col: Color, width: float) -> void:
	var p := rr_poly(x, y, w, h, rad)
	p.append(p[0])
	draw_polyline(p, col, width, true)

func spr_tex(t: Texture2D, x: float, y: float, sz: float, rot: float = 0.0, sy: float = 1.0) -> void:
	if t == null:
		return
	draw_set_transform(Vector2(x, y), rot, Vector2(1, sy))
	draw_texture_rect(t, Rect2(-sz / 2, -sz / 2, sz, sz), false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw() -> void:
	var _t0 := Time.get_ticks_usec()
	_draw2()
	perf_add("board_draw", Time.get_ticks_usec() - _t0)

func _draw2() -> void:
	if b.is_empty():
		return
	var dt := frame_dt
	var u := float(U)
	_anim = gold_node != null
	_last_dim = dim
	_gold_carpet(u)
	_draw_belts(u)
	for pass_i in 2:
		for r in range(R - 1, -1, -1):
			for k in C:
				var e = b[r][k]
				if e == null or e.get("hide", false) or (pass_i == 0) == e.get("top", false):
					continue
				var x: float = OX + k * u + e.get("sx", 0.0) * u
				var y: float = OY + r * u - e.fy + e.get("sy", 0.0) * u
				var sz := u
				if e.get("lift", 0.0) != 0.0:
					sz *= 1.0 + 0.12 * e.lift
				if e.get("shakeT", 0.0) > 0.0:
					e.shakeT -= dt
					sz *= 1.0 + 0.05 * sin(maxf(0.0, minf(1.0, e.shakeT / 0.35)) * PI)
				var px := x + (u - sz) / 2.0
				var py := y + (u - sz) / 2.0
				if y + u < OY - 14:
					continue
				if e.fy != 0.0 or sz != u or e.get("shakeT", 0.0) > 0.0 or e.get("sx", 0.0) != 0.0 or e.get("sy", 0.0) != 0.0 or e.get("dead", false):
					_anim = true
				if e.has("ob") and CMBrk.is_brk(e.ob.t):
					pass   # breakables are see-through at the edges: no cracker under them
				elif e.k >= 6 and e.k < T.size():
					_draw_special(e, r, k, px, py, sz)
				elif e.k >= 0 and e.k < T.size() and T[e.k] != null:
					draw_texture_rect(T[e.k], Rect2(px + 0.5, py + 0.5, sz - 1, sz - 1), false)
				elif e.has("toy"):
					_draw_toy(e, px, py, sz)
				_draw_over(e, px, py, sz)
				if e.get("dead", false):
					fill_rr(px + 3, py + 3, sz - 6, sz - 6, 11, Color(1, 1, 1, 0.62))
	_draw_shutters(u)
	_draw_hl(u)
	if dim > 0.01:
		fill_rr(OX - 9, OY - 9, u * C + 18, u * R + 18, 22, Color(30 / 255.0, 20 / 255.0, 70 / 255.0, dim))
	var cur: Array = fx
	fx = []
	var keep: Array = []
	for f in cur:
		f.a += dt
		if f.k == "ring":
			var q: float = f.a / f.l
			if q > 1.0:
				continue
			draw_arc(Vector2(f.x, f.y), u * 0.25 + f.sz * q, 0, TAU, 40, Color(f.col, 1.0 - q), f.w * (1.0 - q) + 1.0, true)
			keep.append(f)
		elif f.k == "spark":
			f.vy += f.get("g", 720.0) * dt
			f.vx *= 0.985
			var ox: float = f.x
			var oy: float = f.y
			f.x += f.vx * dt
			f.y += f.vy * dt
			if f.a > f.l:
				continue
			var al := minf(1.0, (f.l - f.a) * 6.0)
			var w: float = f.get("w", 2.6)
			var p0 := Vector2(f.x, f.y)
			var p1 := Vector2(ox - f.vx * 0.016, oy - f.vy * 0.016)
			var col := Color(f.col, al)
			draw_line(p0, p1, col, w, true)
			keep.append(f)
		elif f.k == "puff":
			f.x += f.vx * dt
			f.y += f.vy * dt
			var q2: float = f.a / f.l
			if q2 > 1.0:
				continue
			draw_circle(Vector2(f.x, f.y), f.r * (1.0 + q2 * 1.5), Color(f.col, 0.75 * (1.0 - q2)))
			keep.append(f)
		elif f.k == "obj":
			var res = f.fn.call(f.a, dt)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			if res != false and f.a <= maxf(f.l, 0.01):
				keep.append(f)
		else:
			f.vy += 900.0 * dt
			f.vz -= 880.0 * dt
			f.x += f.vx * dt
			f.y += f.vy * dt
			f.z += f.vz * dt
			f.r += f.vr * dt
			f.f += f.vf * dt
			if f.a > 0.95 or f.im == null:
				continue
			var sc := maxf(0.35, 1.0 + f.z / 190.0)
			var xf := Transform2D(f.r, Vector2(f.x, f.y - f.z * 0.3)) * Transform2D(0.0, Vector2(sc, sc * (absf(cos(f.f)) * 0.85 + 0.15)), 0.0, Vector2.ZERO) * Transform2D(0.0, Vector2(-u / 2, -u / 2))
			draw_set_transform_matrix(xf)
			var sh: Array = _shard_poly(f.po)
			if not sh.is_empty():
				draw_colored_polygon(sh[0], Color(1, 1, 1, minf(1.0, (0.95 - f.a) * 5.0)), sh[1], f.im)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			keep.append(f)
	fx = keep + fx
	var fxcap := 300 if lite else 600   # 14 Dec: weak phones hold half the sparks
	if fx.size() > fxcap:
		fx = fx.slice(fx.size() - fxcap)   # 10 Dec combo lag: was 900
	if flash > 0.02:
		draw_rect(Rect2(0, 0, W, H), Color(1, 1, 1, flash * 0.75))

# a shard's polygon clipped to the tile, worked out once per shape (the shapes never change)
var _shard_cache := {}
func _shard_poly(po: Array) -> Array:
	var key := polys.find(po) * 1000 + U
	if _shard_cache.has(key):
		return _shard_cache[key]
	var u := float(U)
	var pts := PackedVector2Array()
	for p in po:
		pts.append(p * u)
	var out: Array = []
	var cut := Geometry2D.intersect_polygons(pts, PackedVector2Array([Vector2(0, 0), Vector2(u, 0), Vector2(u, u), Vector2(0, u)]))
	if not cut.is_empty():
		var pp: PackedVector2Array = cut[0]
		var uv := PackedVector2Array()
		for p in pp:
			uv.append(p / u)
		out = [pp, uv]
	_shard_cache[key] = out
	return out

func _draw_special(e: Dictionary, r: int, k: int, px: float, py: float, sz: float) -> void:
	_anim = true
	var pu := 0.5 + 0.5 * sin(clock * 5.0 + r + k)
	var s2 := sz * (1.08 + 0.05 * pu)
	var ox2 := px + (sz - s2) / 2.0
	var oy2 := py + (sz - s2) / 2.0 - 3.0
	var pts := PackedVector2Array()
	for i in 20:
		var a := i / 20.0 * TAU
		pts.append(Vector2(px + sz / 2 + cos(a) * sz * 0.42, py + sz * 0.96 + sin(a) * sz * 0.1))
	draw_colored_polygon(pts, Color(60 / 255.0, 30 / 255.0, 90 / 255.0, 0.28))
	if not lite:
		var gs := s2 * (1.55 + 0.12 * pu)
		draw_texture_rect(GLOW, Rect2(ox2 + s2 / 2 - gs / 2, oy2 + s2 / 2 - gs / 2, gs, gs), false, Color(1, 1, 1, 0.5 + 0.4 * pu))
	if T[e.k] != null:
		draw_texture_rect(T[e.k], Rect2(ox2, oy2, s2, s2), false)
	stroke_rr(ox2 + 1, oy2 + 1, s2 - 2, s2 - 2, 11, Color("#FFC62B"), 3)
	var sw := fmod(clock * 0.55 + (r + k) * 0.13, 1.0) * s2 * 2.4 - s2 * 0.7
	var band := PackedVector2Array([Vector2(ox2 + sw, oy2), Vector2(ox2 + sw + 12, oy2), Vector2(ox2 + sw - s2 * 0.4 + 12, oy2 + s2), Vector2(ox2 + sw - s2 * 0.4, oy2 + s2)])
	if sw > -12.0 and sw - s2 * 0.4 < s2:
		var cut := Geometry2D.intersect_polygons(band, rr_poly(ox2 + 1, oy2 + 1, s2 - 2, s2 - 2, 11))
		for p in cut:
			draw_colored_polygon(p, Color(1, 1, 1, 0.55))

func _draw_over(e: Dictionary, x: float, y: float, s: float) -> void:
	if not e.has("ob"):
		return
	var o: Dictionary = e.ob
	var t: String = o.t
	if t == "big":
		if o.anchor:
			if o.B.t == "eleph":
				_draw_eleph(o.B, x, y, s)
			else:
				_draw_cab(o.B, x, y, s)
		return
	if t == "basket":
		if brk != null:
			CMBrk.draw_ob(self, brk.TX.basket, x + s / 2, y + s / 2, s)
		return
	if t == "shut":
		return   # drawn by _draw_shutters over the whole board
	if t == "hole":
		var p := rr_poly(x + 1, y + 1, s - 2, s - 2, 8)
		var cols := PackedColorArray()
		for v in p:
			cols.append(Color("#1B0B33").lerp(Color("#3A1C66"), clampf((v.y - y) / s, 0.0, 1.0)))
		draw_polygon(p, cols)
		stroke_rr(x + 1, y + 1, s - 2, s - 2, 8, Color(1, 210 / 255.0, 90 / 255.0, 0.25), 1.5)
		return
	var k: float = 1.0 + o.get("sq", 0.0) * 0.18
	if o.get("sq", 0.0) > 0.0:
		_anim = true
		o.sq = maxf(0.0, o.sq - 0.07)
		var tr := Transform2D(0.0, Vector2(x + s / 2 + sin(clock * 60.0) * o.sq * 3.0, y + s / 2)) * Transform2D(0.0, Vector2(k, 2.0 - k), 0.0, Vector2.ZERO) * Transform2D(0.0, Vector2(-x - s / 2, -y - s / 2))
		draw_set_transform_matrix(tr)
	if CMBrk.is_brk(t):
		if t == "lamp":
			if not o.get("dying", false) and brk != null:
				_draw_lamp(o, x + s / 2, y + s / 2, s)
		elif not o.get("dying", false) and brk != null:
			CMBrk.draw_ob(self, brk.tex_for(o), x + s / 2, y + s / 2, s)
	elif t == "crate" or t == "steel":
		var im: Texture2D = IC.crate2 if (t == "steel" and o.hp > 1) else IC.crate
		draw_texture_rect(im, Rect2(x - 2, y - 2, s + 4, s + 4), false)
	elif t == "coin":
		_anim = true
		var sg := fmod(clock * 0.5 + x * 0.004 + y * 0.002, 2.0) - 0.4
		if not _coin_tile(x, y, s, sg):
			_coin_draw(x, y, s, sg)
	if o.get("fl", 0.0) > 0.0:
		_anim = true
		fill_rr(x, y, s, s, 9, Color(1, 1, 1, o.fl * 0.8))
		o.fl = maxf(0.0, o.fl - 0.12)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

# gold floor tiles (step 2 brings the fx26 carpet; this is the plain fx.js look)
func _draw_gold(u: float) -> void:
	for key in fl:
		var f: Dictionary = fl[key]
		if f.t != "gold":
			continue
		var a: PackedStringArray = key.split(",")
		var fx_ := OX + int(a[1]) * u + 2
		var fy_ := OY + int(a[0]) * u + 2
		draw_texture_rect(IC.goldfloor, Rect2(fx_ - 1, fy_ - 1, u - 2, u - 2), false)


# 20 Nov speed (Coin Blast at 21 fps on the Redmi): a coin tile was a gradient shape + outline + icon + a shine
# stripe cut by Geometry2D, ~50 times every frame. Now the tile comes from a picture sheet drawn once on the
# computer (tools/pic/coin_sheet.py: plain tile + COIN_N steps of the shine stripe); each coin shows its frame.
const COIN_N := 48
var _coin_tex: Texture2D

func _coin_draw(x: float, y: float, s: float, sg: float) -> void:
	var p := rr_poly(x + 1, y + 1, s - 2, s - 2, 10)
	var cols := PackedColorArray()
	for v in p:
		cols.append(Color("#FFE58A").lerp(Color("#E9A21C"), clampf((v.y - y) / s, 0, 1)))
	draw_polygon(p, cols)
	stroke_rr(x + 1, y + 1, s - 2, s - 2, 10, Color("#FFF4C4"), 2)
	var cs := s * 0.6
	draw_texture_rect(IC["ui-coin"], Rect2(x + (s - cs) / 2, y + (s - cs) / 2, cs, cs * 0.96), false)
	if s * sg > -7.0 and s * sg - s * 0.4 < s:
		var band := PackedVector2Array([Vector2(x + s * sg, y), Vector2(x + s * sg + 7, y), Vector2(x + s * sg - s * 0.4 + 7, y + s), Vector2(x + s * sg - s * 0.4, y + s)])
		for q in Geometry2D.intersect_polygons(band, p):
			draw_colored_polygon(q, Color(1, 1, 1, 0.45))

func _coin_tile(x: float, y: float, s: float, sg: float) -> bool:
	if OS.get_cmdline_user_args().has("--nobake=1"):
		return false
	if _coin_tex == null:
		_coin_tex = load("res://art/coin_sheet.png")
		if _coin_tex == null:
			return false
	var f := 0
	if s * sg > -7.0 and s * sg - s * 0.4 < s:
		var a := -7.0 / s
		f = 1 + clampi(int((sg - a) / (1.4 - a) * COIN_N), 0, COIN_N - 1)
	var P := float(_coin_tex.get_width()) / 8.0
	draw_texture_rect_region(_coin_tex, Rect2(x - 2, y - 2, s + 4, s + 4), Rect2((f % 8) * P, (f / 8) * P, P, P))
	return true

# the board frame and cells, drawn once (fx.js drawFloor)
# 19 Nov: the board frame and its soft shadow are ~11 stacked layers of rounded shapes per cell. They never move,
# so they are drawn once into a picture at the phone's real resolution and that picture is shown instead.
func _bake_floor() -> Node2D:
	var holder := Node2D.new()
	if OS.get_cmdline_user_args().has("--nobake=1"):
		var f0 := CMFloor.new()
		f0.g = self
		holder.add_child(f0)
		return holder
	var k := 1.0
	if is_inside_tree():
		k = get_global_transform_with_canvas().get_scale().x
	k = clampf(k, 1.0, 4.0)
	var u := float(U)
	var pad := 40.0
	var x0 := OX - pad
	var y0 := OY - pad
	var w := u * C + pad * 2.0
	var h := u * R + pad * 2.0
	var sv := SubViewport.new()
	sv.size = Vector2i(ceili(w * k), ceili(h * k))
	sv.transparent_bg = true
	sv.disable_3d = true
	sv.render_target_update_mode = SubViewport.UPDATE_ONCE
	var f := CMFloor.new()
	f.g = self
	f.scale = Vector2(k, k)
	f.position = Vector2(-x0 * k, -y0 * k)
	sv.add_child(f)
	holder.add_child(sv)
	var spr := Sprite2D.new()
	spr.texture = sv.get_texture()
	spr.centered = false
	spr.position = Vector2(x0, y0)
	spr.scale = Vector2(1.0 / k, 1.0 / k)
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA
	spr.material = mat
	holder.add_child(spr)
	return holder

class CMFloor extends Node2D:
	var g: CMGame
	func _draw() -> void:
		var u := float(g.U)
		var OX := g.OX
		var OY := g.OY
		var cells: Array = []
		for r in g.R:
			for k in g.C:
				if not g.hole(r, k):
					cells.append(Vector2(OX + k * u, OY + r * u))
		# soft drop shadow (canvas shadowBlur 22, offset 8, rgba(10,0,30,.55)), built from a few wider, fainter layers
		for i in range(6, 0, -1):
			var grow := i * 3.0
			for p in cells:
				g_fill(p.x - 8 - grow, p.y - 8 - grow + 8, u + 16 + grow * 2, u + 16 + grow * 2, 14 + grow, Color(10 / 255.0, 0, 30 / 255.0, 0.55 / 7.0))
		for p in cells:
			g_fill(p.x - 8, p.y - 8, u + 16, u + 16, 14, Color("#E9A72A"))
		for p in cells:
			g_fill(p.x - 6, p.y - 7, u + 12, u + 12, 12, Color("#FFE08A"))
		for p in cells:
			g_fill(p.x - 6, p.y - 5, u + 12, u + 11, 12, Color("#E9A72A"))
		for p in cells:
			g_fill(p.x - 3, p.y - 3, u + 6, u + 6, 9, g.floor_edge)
		for r in g.R:
			for k in g.C:
				if not g.hole(r, k):
					# 4 Dec: Royal Match style cells - thin lighter line (floor_b) around each soft-cornered cell (floor_a), no checker
					draw_rect(Rect2(OX + k * u, OY + r * u, u, u), g.floor_b)
					g_fill(OX + k * u + 1.2, OY + r * u + 1.2, u - 2.4, u - 2.4, u * 0.08, g.floor_a)
	func g_fill(x: float, y: float, w: float, h: float, rad: float, col: Color) -> void:
		draw_colored_polygon(g.rr_poly(x, y, w, h, rad), col)


# ================================================================== specials (fx.js B.go, specials2.js, fx26.js, combos.js)
func snd(n: String, o: Dictionary = {}) -> void:
	if sfx:
		sfx.play(n, o.get("v", 1.0), o.get("rate", 1.0), o.get("at", 0.0), o.get("cut", 0.0), o.get("off", 0.0))

# sound.js SFX.special
func special_sound(k: int) -> void:
	# 7 Dec haptics: rockets = quick zip; bomb / chakra / matchbox feel at their hit (bomb3, fly_chakra, bolt_box);
	# the rest a firm click as they fire. 16 zip, 13 hit, 41 thump, 17 ripple (cm_app.vib maps these)
	if k == 6 or k == 15 or k == 16:
		buzz.emit(16, 0.4)
	elif k != 8 and k != 10 and k != 14:
		buzz.emit(13, 0.5)
	if k == 6 or k == 15 or k == 16:
		snd("swoosh", {"v": 0.4, "rate": 1.3})
		snd("rocket", {"v": 0.85})
	else:
		snd("swoosh", {"v": 0.4, "rate": 1.4})

func spr(i: int, x: float, y: float, sz: float, rot: float = 0.0, sy: float = 1.0, al: float = 1.0) -> void:
	if i < 0 or i >= B.size() or B[i] == null:
		return
	draw_set_transform(Vector2(x, y), rot, Vector2(1, sy))
	draw_texture_rect(B[i], Rect2(-sz / 2, -sz / 2, sz, sz), false, Color(1, 1, 1, al))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func next_of(r: int, c: int, dr: int, dc: int) -> Array:
	var t = [r + dr, c + dc]
	if t[0] >= 0 and t[0] < R and t[1] >= 0 and t[1] < C:
		return t
	return [r, c]

func top() -> int:
	var n = {}
	for r in R:
		for c in C:
			var e = b[r][c]
			if e != null and e.k < 6 and e.k >= 0:
				n[e.k] = n.get(e.k, 0) + 1
	var bb = 0
	var m = -1
	for k in n:
		if n[k] > m:
			m = n[k]
			bb = k
	return bb

# 9 Dec: Mayil Matchbox - the next most common colour after `not_col`
func top2(not_col: int) -> int:
	var n = {}
	for r in R:
		for c in C:
			var e = b[r][c]
			if e != null and e.k < 6 and e.k >= 0 and e.k != not_col:
				n[e.k] = n.get(e.k, 0) + 1
	var bb = -1
	var m = -1
	for k in n:
		if n[k] > m:
			m = n[k]
			bb = k
	return bb

func slide(r: int, c: int, tr: int, tc: int, done: Callable) -> void:
	if r == tr and c == tc:
		done.call()
		return
	swap(r, c, tr, tc, func(_a, _b): done.call())

func go(r: int, c: int, k: int, dr: int, dc: int) -> void:
	var e = b[r][c]
	if e != null:
		e.firing = true
	busy = true
	var t = next_of(r, c, dr, dc)
	var tr: int = t[0]
	var tc: int = t[1]
	var n = b[tr][tc]
	var tap = dr == 0 and dc == 0
	var col: int = n.k if (n != null and n.k < 6 and n.k >= 0 and not tap) else top()
	# 20 Nov: a Colour Matchbox dropped on a cracker (bar or meter) clears that cracker's colour, not the most common one
	if tap and e != null and e.has("drop_col"):
		col = int(e.drop_col)
		e.erase("drop_col")
	if k == 8 or k == 10 or k == 14 or k == 18 or k == 19 or k == 20:
		if e != null:
			e.shakeT = 0.15
			spark2(cx(c), cy(r), 10, ["#FFFFFF", "#FFD24A"], 160, 0.3)
		slide(r, c, tr, tc, func():
			if k == 8: fly_chakra(tr, tc)
			elif k == 10: bomb3(tr, tc)
			elif k == 18: seven(tr, tc)
			elif k == 19: snake(tr, tc)
			elif k == 20: bolt_box(tr, tc, col, top2(col))
			else: bolt_box(tr, tc, col))
		return
	slide(r, c, tr, tc, func():
		if k == 6:
			d_rocket(tr, tc, -1, 0, 6)
			d_rocket(tr, tc, 1, 0, 6)
			at(0.2, func(): snd("blast", {"v": 0.7, "rate": 1.05}))
		elif k == 15 or k == 16:
			d_rocket(tr, tc, 0, 1, 15)
			d_rocket(tr, tc, 0, -1, 16)
			at(0.2, func(): snd("blast", {"v": 0.7, "rate": 1.05}))
		elif k == 11:
			# 17 Dec: near the top there is no room above, so it throws down
			var up := -1 if tr >= 3 or tr >= R - 1 - tr else 1
			sparkler_fork(tr, tc, up if tap else dr, 0 if tap else dc)
		elif k == 7:
			d_pot(tr, tc, dr, dc)
		elif k == 9:
			skyshot(tr, tc, col, dr, dc)
		elif k == 12:
			wala(tr, tc, dr, dc)
		elif k == 13:
			d_rail(tr, tc, 0 if tap else dr, 1 if tap else dc)
		else:
			var f = at2(tr, tc)
			if f != null:
				f.firing = false
				f.k = col
				hit(tr, tc, {"d": 0.0, "pw": 1.2}))

# fx.js B.dRocket: lights, waits 0.14 s, then flies along the line at 640 px/s
func d_rocket(r: int, c: int, dr: int, dc: int, i: int) -> void:
	var e = b[r][c]
	if e != null:
		e.shakeT = 0.12
	var st = {"x": cx(c), "y": cy(r)}
	var rot = PI if dr > 0 else 0.0
	at(0.14, func():
		b[r][c] = null
		pop(st.x, st.y, "#FF2FA8", 1.3)
		ring(st.x, st.y, "#FFB800", 90, 9)
		var sp = 640.0
		obj(func(t, dt):
			st.x += dc * sp * dt
			st.y += dr * sp * dt
			spr(i, st.x, st.y, U * 1.55, rot)
			for kk in 4:
				fx.append({"k": "spark", "x": st.x - dc * 24 + rnd(-7, 7), "y": st.y - dr * 24 + rnd(-7, 7), "vx": -dc * rnd(60, 260) + rnd(-60, 60), "vy": -dr * rnd(60, 260) + rnd(-60, 60), "col": Color("#FF7A1A" if kk % 2 else "#FFD24A"), "a": 0.0, "l": rnd(0.2, 0.42)})
			puff(st.x - dc * 34, st.y - dr * 34, "#F3F1FF", rnd(9, 17))
			var rr = roundi((st.y - OY - U / 2.0) / U)
			var cc = roundi((st.x - OX - U / 2.0) / U)
			if rr >= 0 and rr < R and cc >= 0 and cc < C and b[rr][cc] != null and not b[rr][cc].get("dead", false):
				hit(rr, cc, {"d": 0.0, "dx": dc * 220.0, "dy": dr * 220.0})
			return st.x > -70 and st.x < 460 and st.y > -70 and st.y < H + 70, 1.0))
	finish(1.2)

# specials2.js Bomb: short fuse, then a 3x3 boom
func bomb3(r: int, c: int) -> void:
	var x = cx(c)
	var y = cy(r)
	var u = float(U)
	var e = b[r][c]
	if e != null:
		e.shakeT = 0.4
	snd("paper", {"v": 0.5, "rate": 0.6})
	obj(func(t, dt):
		if t < 0.32:
			for i in 2:
				fx.append({"k": "spark", "x": x + rnd(-3, 3), "y": y - u * 0.5, "vx": rnd(-70, 70), "vy": rnd(-160, -50), "col": Color("#FFF2B0" if i else "#FF8A1A"), "a": 0.0, "l": 0.22})
		return t < 0.34, 0.36)
	at(0.34, func():
		b[r][c] = null
		buzz.emit(41, 0.8)
		snd("atom", {"v": 0.95})
		pop(x, y, "#FF8A1A", 1.6)
		ring(x, y, "#FFFFFF", u * 3.6, 10)
		ring(x, y, "#FFB43A", u * 2.8, 7)
		flash = maxf(flash, 0.3)
		for a in range(-1, 2):
			for bb in range(-1, 2):
				var rr = r + a
				var cc = c + bb
				if rr >= 0 and rr < R and cc >= 0 and cc < C and (a != 0 or bb != 0):
					hit(rr, cc, {"d": 0.02 + 0.02 * (absi(a) + absi(bb)), "pw": 1.3, "src": Vector2(x, y)}))
	finish(0.95)

# ---- goal-first cell lists (fx.js gpick, combos cCells, specials2 cellsList)
func is_goal_cell(r: int, c: int) -> bool:
	var e = at2(r, c)
	if e == null or e.get("dead", false) or e.get("diya", false):
		return false
	if e.has("ob"):
		return not e.ob.get("dying", false) and e.ob.t != "hole" and e.ob.t != "basket" and e.ob.t != "shut"
	# 18 Nov: gold floor under a cracker is a goal tile too (the Chakra must always land on a goal)
	if fl.has("%d,%d" % [r, c]):
		return true
	return e.k >= 0 and e.k < 6 and goal.get(str(e.k), 0) > 0

func gpick(L: Array) -> Array:
	var g = func(p):
		var e = b[p[0]][p[1]]
		return 0 if (e != null and (e.has("ob") or fl.has("%d,%d" % [p[0], p[1]]) or goal.get(str(e.k), 0) > 0)) else 1
	var A: Array = []
	var Bb: Array = []
	for p in L:
		if g.call(p) == 0: A.append(p)
		else: Bb.append(p)
	A.shuffle()
	Bb.shuffle()
	return A + Bb

func cells_list(ex: Dictionary, goal_only: bool = false) -> Array:
	var L: Array = []
	for r in R:
		for c in C:
			if ex.has("%d,%d" % [r, c]):
				continue
			var e = at2(r, c)
			if e == null or e.get("dead", false) or e.get("diya", false) or e.k >= 6:
				continue
			if goal_only and not is_goal_cell(r, c):
				continue
			L.append([r, c])
	return L

func c_cells(excl: Array) -> Array:
	var L: Array = []
	for a in R:
		for bb in C:
			var e = at2(a, bb)
			if e == null or e.get("dead", false):
				continue
			var skip = false
			for p in excl:
				if p[0] == a and p[1] == bb:
					skip = true
			if not skip:
				L.append([a, bb])
	return gpick(L)

static func _dist(a: Array, bb: Array) -> float:
	return Vector2(a[0] - bb[0], a[1] - bb[1]).length()

static func _cr(a: float, bb: float, c3: float, d: float, t: float) -> float:
	var t2 = t * t
	var t3 = t2 * t
	return 0.5 * ((2 * bb) + (-a + c3) * t + (2 * a - 5 * bb + 4 * c3 - d) * t2 + (-a + 3 * bb - 3 * c3 + d) * t3)

static func _path_at(P: Array, q: float) -> Vector2:
	var n = P.size() - 1
	var f = q * n
	var k = mini(int(floor(f)), n - 1)
	var t = f - k
	var a: Vector2 = P[maxi(k - 1, 0)]
	var bb: Vector2 = P[k]
	var c3: Vector2 = P[k + 1]
	var d: Vector2 = P[mini(k + 2, n)]
	return Vector2(_cr(a.x, bb.x, c3.x, d.x, t), _cr(a.y, bb.y, c3.y, d.y, t))

func _ellipse(c: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts = PackedVector2Array()
	for i in 20:
		var a = i / 20.0 * TAU
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, col)

# specials2.js Ground Chakra: spins, clears its 2x2, flies around the board, dives on the nearest goal tile
func fly_chakra(r: int, c: int) -> void:
	daily_ev.emit("fire_chakra", 1)
	var u = float(U)
	var x0 = cx(c)
	var y0 = cy(r)
	var rr = mini(r, R - 2)
	var c2 = mini(c, C - 2)
	var ex = {}
	snd("swoosh", {"v": 0.4, "rate": 1.1})
	snd("sparkler", {"off": 0.3, "v": 0.35, "rate": 0.85, "cut": 0.6})
	b[r][c] = null
	for p in [[rr, c2], [rr, c2 + 1], [rr + 1, c2], [rr + 1, c2 + 1]]:
		ex["%d,%d" % [p[0], p[1]]] = 1
	var g = cells_list(ex, true)
	g.sort_custom(func(a, bb): return _dist(a, [r, c]) < _dist(bb, [r, c]))
	var tg = g[0] if not g.is_empty() else null
	if tg == null:
		var g2 = cells_list(ex)
		g2.sort_custom(func(a, bb): return _dist(a, [r, c]) < _dist(bb, [r, c]))
		tg = g2[0] if not g2.is_empty() else null
	var S1 = 0.55
	var L = 1.45
	var bx0 = cx(1)
	var bx1 = cx(C - 2)
	var by0 = cy(1)
	var by1 = cy(R - 2)
	var x1 = cx(tg[1]) if tg != null else x0
	var y1 = cy(tg[0]) if tg != null else y0
	var P = [Vector2(x0, y0), Vector2(x0, y0 - u * 0.9), Vector2(rnd(bx0, bx1), rnd(by0, by1)), Vector2(rnd(bx0, bx1), rnd(by0, by1)), Vector2(x1, y1 - u * 1.3), Vector2(x1, y1)]
	var st = {"rot": 0.0, "hit": false, "sw": false}
	obj(func(t, dt):
		var x: float
		var y: float
		var sc: float
		if t < S1:
			var sp = minf(t / S1, 1.0)
			st.rot += (4.0 + sp * 26.0) * dt
			x = x0
			y = y0
			sc = 1.0 + sp * 0.15
			if t > S1 - 0.05 and not st.hit:
				st.hit = true
				snd("lakshmi", {"v": 0.5, "rate": 1.2, "cut": 0.4})
				ring(cx(c2) + u / 2, cy(rr) + u / 2, "#FF2FA8", u * 1.8, 7)
				for p in [[rr, c2], [rr, c2 + 1], [rr + 1, c2], [rr + 1, c2 + 1]]:
					if p[0] != r or p[1] != c:
						hit(p[0], p[1], {"d": rnd(0, 0.04), "pw": 1.15})
		else:
			var f = minf((t - S1) / L, 1.0)
			if not st.sw:
				st.sw = true
				snd("swoosh", {"v": 0.45, "rate": 0.85})
				snd("sparkler", {"v": 0.35, "rate": 0.8, "cut": 1.3, "off": 0.3})
			var q = f / 0.85 * 0.8 if f < 0.85 else 0.8 + (f - 0.85) / 0.15 * 0.2
			var p = _path_at(P, minf(q, 1.0))
			var lift = f / 0.12 if f < 0.12 else (1.0 - (f - 0.85) / 0.15 if f > 0.85 else 1.0)
			x = p.x
			y = p.y
			sc = 1.15 + 0.45 * lift
			st.rot += (22.0 + 8.0 * lift) * dt
			_ellipse(Vector2(x, y + u * 0.9 * lift), u * 0.42 * sc, u * 0.16 * sc, Color(40 / 255.0, 10 / 255.0, 70 / 255.0, 0.22 * lift))
			if f >= 1.0:
				if tg != null:
					ring(x1, y1, "#FFD24A", u * 2.2, 8)
					ring(x1, y1, "#FF2FA8", u * 1.6, 6)
					pop(x1, y1, "#FF2FA8", 1.4)
					snd("blast", {"v": 0.75, "rate": 1.1})
					buzz.emit(13, 0.6)   # 7 Dec: felt when the chakra lands on its target
					hit(tg[0], tg[1], {"d": 0.0, "pw": 1.4})
					# landing on gold always breaks the gold under it (18 Nov)
					var tk := "%d,%d" % [tg[0], tg[1]]
					if fl.has(tk):
						var tr0: int = tg[0]
						var tc0: int = tg[1]
						at(0.08, func(): hit_fl(tr0, tc0))
				return false
		spr(8, x, y, u * 1.05 * sc, st.rot)
		for k in 3:
			var a: float = st.rot + k * 2.09
			fx.append({"k": "spark", "x": x + cos(a) * u * 0.45 * sc, "y": y + sin(a) * u * 0.45 * sc, "vx": -sin(a) * rnd(90, 220), "vy": cos(a) * rnd(90, 220), "col": Color("#FF2FA8" if k == 1 else "#FFC62B"), "a": 0.0, "l": rnd(0.2, 0.35)})
		return true, S1 + L + 0.1)
	finish(S1 + L + 0.45)

# ---- fx26.js colourful lightning
func _jag(x0: float, y0: float, x1: float, y1: float) -> PackedVector2Array:
	var u = float(U)
	var P = PackedVector2Array([Vector2(x0, y0)])
	var d = maxf(Vector2(x1 - x0, y1 - y0).length(), 1.0)
	var n = maxi(3, roundi(d / (u * 0.8)))
	for i in range(1, n):
		var f = float(i) / n
		var o = rnd(-1, 1) * u * 0.18
		P.append(Vector2(x0 + (x1 - x0) * f - (y1 - y0) / d * o, y0 + (y1 - y0) * f + (x1 - x0) / d * o))
	P.append(Vector2(x1, y1))
	return P

static func _hsla(h: float, s_: float, l: float, a: float) -> Color:
	var c = Color.from_hsv(0, 0, 0)
	# hsl -> rgb
	var hh = fmod(h, 360.0) / 360.0
	var q = l * (1 + s_) if l < 0.5 else l + s_ - l * s_
	var p = 2 * l - q
	var f = func(t: float) -> float:
		if t < 0: t += 1
		if t > 1: t -= 1
		if t < 1.0 / 6: return p + (q - p) * 6 * t
		if t < 0.5: return q
		if t < 2.0 / 3: return p + (q - p) * (2.0 / 3 - t) * 6
		return p
	c = Color(f.call(hh + 1.0 / 3), f.call(hh), f.call(hh - 1.0 / 3), a)
	return c

func beams(x0: float, y0: float, L: Array, life: float) -> void:
	var u = float(U)
	obj(func(t, dt):
		var f = t / life
		var a = f / 0.12 if f < 0.12 else ((1 - f) / 0.28 if f > 0.72 else 1.0)
		a = maxf(a, 0.0)
		for bm in L:
			if clock < bm.t:
				continue
			if not bm.has("j") or clock - bm.j > 0.05:
				bm.j = clock
				bm.P = _jag(x0, y0, bm.x1, bm.y1)
			var h: float = fmod(bm.h + clock * 160.0, 360.0)
			var P: PackedVector2Array = bm.P
			draw_polyline(P, _hsla(h, 1, 0.5, 0.35 * a), u * 0.3, true)
			draw_polyline(P, _hsla(h, 1, 0.58, 0.95 * a), u * 0.15, true)
			draw_polyline(P, Color(1, 1, 1, a), u * 0.04, true)
			var pp = fmod((clock - bm.t) * 2.2, 1.0)
			draw_circle(Vector2(x0 + (bm.x1 - x0) * pp, y0 + (bm.y1 - y0) * pp), u * 0.09, _hsla(fmod(h + 60, 360), 1, 0.85, a))
		var R0 = u * (0.5 + 0.08 * sin(clock * 50.0))
		for k in 6:
			var an = clock * 6.0 + k * 1.047
			draw_circle(Vector2(x0 + cos(an) * R0 * 0.7, y0 + sin(an) * R0 * 0.7), R0 * 0.35, _hsla(fmod(k * 60 + clock * 200, 360), 1, 0.65, 0.6 * a))
		draw_circle(Vector2(x0, y0), R0 * 0.55, Color(1, 1, 1, 0.95 * a))
		return t < life, life + 0.02)

func strike(r: int, c: int, cells: Array, t0: float, step: float, on_hit: Callable, hold: float = 0.45) -> void:
	var x0 = cx(c)
	var y0 = cy(r)
	var L: Array = []
	var u = float(U)
	for i in cells.size():
		var p = cells[i]
		var h = float((i * 47) % 360)
		var x1 = cx(p[1])
		var y1 = cy(p[0])
		L.append({"t": clock + t0 + i * step, "h": h, "x1": x1, "y1": y1})
		at(t0 + i * step, func():
			var col = _hsla(h, 1, 0.7, 1)
			ring(x1, y1, col.to_html(), u * 0.8, 4)
			spark2(x1, y1, 10, ["#FFFFFF", col.to_html()], 150)
			on_hit.call(p))
	at(t0, func():
		snd("sparkler", {"off": 0.3, "v": 0.5, "rate": 1.15, "cut": maxf(0.5, cells.size() * step + 0.3)})
		snd("matchbox", {"v": 0.35, "cut": maxf(0.5, cells.size() * step + 0.3)}))
	beams(x0, y0, L, t0 + cells.size() * step + hold)

func _near(L: Array, r: int, c: int) -> Array:
	L.sort_custom(func(a, bb): return _dist(a, [r, c]) < _dist(bb, [r, c]))
	return L

# fx26.js Colour Matchbox
func bolt_box(r: int, c: int, col: int, col2: int = -1) -> void:
	if col2 >= 0:
		mayil_run(r, c, col, col2)
		return
	buzz.emit(17, 0.6)   # 7 Dec: ripple of ticks ending in a strong click
	var u = float(U)
	var e = b[r][c]
	var x0 = cx(c)
	var y0 = cy(r)
	if e != null:
		e.shakeT = 99.0
	snd("swoosh", {"v": 0.45, "rate": 2.2, "cut": 0.25})
	var L: Array = []
	for a in R:
		for bb in C:
			var f = at2(a, bb)
			if f != null and not f.get("dead", false) and not f.has("ob") and (f.k == col or (col2 >= 0 and f.k == col2)) and not (a == r and bb == c):
				L.append([a, bb])
	_near(L, r, c)
	var step = 0.07 if col2 < 0 else 0.045   # Mayil: twice the crackers, same total time feel
	var T0 = 0.3 + L.size() * step + 0.45
	strike(r, c, L, 0.3, step, func(p):
		var g = at2(p[0], p[1])
		if g != null:
			g.shakeT = 99.0
			g.safe = clock + 5.0, 0.5)
	at(T0, func():
		var bx = cx((C - 1) / 2.0)
		var by = cy((R - 1) / 2.0)
		snd("atom", {"v": 0.95})
		snd("blast", {"v": 0.55, "rate": 1.1})
		ring(bx, by, "#FFFFFF", u * C * 1.1, 12)
		ring(bx, by, "#BFE3FF", u * C * 0.8, 8)
		flash = maxf(flash, 0.45)
		if col2 >= 0:   # Mayil: a second gold + peacock-teal shockwave and a stronger shake
			ring(bx, by, "#FFD24A", u * C * 1.35, 14)
			ring(bx, by, "#19C3B0", u * C * 0.95, 10)
			flash = maxf(flash, 0.6)
		for i in L.size():
			var p = L[i]
			var g = at2(p[0], p[1])
			if g != null:
				g.shakeT = 0.0
				g.safe = 0.0
			hit(p[0], p[1], {"d": i * 0.01, "pw": 1.3})
		# 1 Dec: like a match, each removed cracker also hits the obstacles next to it (crates, steel crates,
		# glass cabinets, pots, diyas ... once each); the gold floor under it breaks in smash() as before
		var seen := {}
		for p in L + [[r, c]]:
			for dv in [[1, 0], [-1, 0], [0, 1], [0, -1]]:
				var a: int = p[0] + dv[0]
				var bb: int = p[1] + dv[1]
				var id := "%d,%d" % [a, bb]
				if seen.has(id):
					continue
				seen[id] = 1
				var f = at2(a, bb)
				if f != null and f.has("ob"):
					var pp := [a, bb]
					at(0.04, func():
						var g = at2(pp[0], pp[1])
						if g != null and g.has("ob"):
							hit_ob(g, pp, false))
		var m = b[r][c]
		if m != null:
			m.shakeT = 0.0
			b[r][c] = null
			pop(x0, y0, "#FFD24A", 1.4))
	finish(T0 + 0.5)


# ================================================================== 9 Dec: AREA 5 ITEMS
# Turn end (once per move, after every cascade is done): smoke spreads if none was cleared, baskets drop jasmine,
# conveyor rows slide one step, shutters open / close every 2 moves. Returns true if something started moving
# (on_done runs again by itself when the board settles).
func _turn_end() -> bool:
	a5_turn += 1
	var started := false
	if _smoke_spread():
		started = true
	if lv.ob.has("basket") and a5_turn % 2 == 0:
		if _basket_drop(1):
			started = true
	if not lv.get("conv", []).is_empty():
		if _conv_shift():
			started = true
	if not shut_cells.is_empty():
		shut_turn += 1
		if shut_turn % 2 == 0:
			_shut_toggle()
			started = true
	smoke_cut = false
	return started

# ---- smoke: if no smoke was cleared this move, it spreads to one cracker next to it
func _smoke_spread() -> bool:
	if smoke_cut or goal.get("smoke", 0) <= 0:
		return false
	var cand: Array = []
	var n := 0
	for r in R:
		for c in C:
			var e = at2(r, c)
			if e == null or not e.has("ob") or e.ob.t != "smoke" or e.ob.get("dying", false):
				continue
			n += 1
			for d in [[1, 0], [-1, 0], [0, 1], [0, -1]]:
				var f = at2(r + d[0], c + d[1])
				if f != null and not f.has("ob") and f.k >= 0 and f.k < 6 and rest(f) and not _is_shut_cell(r + d[0], c + d[1]):
					cand.append([r + d[0], c + d[1], r, c])
	if n == 0 or n >= 24 or cand.is_empty():
		return false
	var p: Array = cand[randi() % cand.size()]
	var e = b[p[0]][p[1]]
	e.ob = {"t": "smoke", "hp": 1, "sq": 1.0, "fl": 0.0}
	var x0 := cx(p[3])
	var y0 := cy(p[2])
	var x1 := cx(p[1])
	var y1 := cy(p[0])
	snd("swoosh", {"v": 0.35, "rate": 0.6})
	for i in 5:
		var t: float = (i + 1) / 5.0
		at(i * 0.05, func(): puff(lerpf(x0, x1, t), lerpf(y0, y1, t), "#B8B6C8", rnd(10, 16)))
	obj(func(t, dt):
		return t < 0.35, 0.4)
	sync()
	return true

# ---- jasmine basket: drops jasmine onto crackers near it (below first), until the level's total is made
func _basket_drop(n: int) -> bool:
	var need: int = int(lv.goal.get("jas", 0)) - jas_made
	if need <= 0:
		return false
	var did := false
	var baskets: Array = []
	for r in R:
		for c in C:
			var e = at2(r, c)
			if e != null and e.has("ob") and e.ob.t == "basket":
				baskets.append([r, c])
	if baskets.is_empty():
		return false
	for q in mini(n, need):
		var bk: Array = baskets[q % baskets.size()]
		var cand: Array = []
		for dr in range(-2, 4):
			for dc in range(-2, 3):
				var r: int = bk[0] + dr
				var c: int = bk[1] + dc
				var e = at2(r, c)
				if e == null or e.has("ob") or e.k < 0 or e.k >= 6 or not rest(e) or _is_shut_cell(r, c):
					continue
				cand.append([absi(dr - 1) + absi(dc) + randf() * 1.5, r, c])
		if cand.is_empty():
			continue
		cand.sort()
		var tr: int = cand[0][1]
		var tc: int = cand[0][2]
		var tgt = b[tr][tc]
		tgt.ob = {"t": "jas", "hp": 1, "sq": 0.0, "fl": 0.0, "dying": true}   # hidden until the flower lands
		jas_made += 1
		did = true
		var x0 := cx(bk[1])
		var y0 := cy(bk[0])
		var x1 := cx(tc)
		var y1 := cy(tr)
		var dl: float = q * 0.15
		obj(func(t, dt):
			var f := clampf((t - dl) / 0.45, 0.0, 1.0)
			if f <= 0.0:
				return true
			var x := lerpf(x0, x1, f)
			var y := lerpf(y0, y1, f) - sin(f * PI) * U * 1.2
			var sz: float = U * (0.7 + 0.3 * f) * 1.3
			draw_texture_rect(brk.TX.jas_1, Rect2(x - sz / 2, y - sz / 2, sz, sz), false)
			if f >= 1.0:
				if tgt.has("ob") and tgt.ob.t == "jas":
					tgt.ob.erase("dying")
					tgt.ob.sq = 1.0
				spark2(x1, y1, 10, ["#FFFFFF", "#F4FFF6", "#7CCB6E"], 160)
				snd("ob_jas_drop", {"v": 0.55})   # 10 Dec: a gentle plop as the flower lands
				return false
			return true, dl + 0.5)
	return did

# ---- conveyor: each conveyor row slides one step to the right (the last cracker comes round to the start)
func _conv_shift() -> bool:
	var moved_any := false
	for r in lv.get("conv", []):
		var cols: Array = []
		for c in C:
			var e = at2(r, c)
			if e != null and not hole(r, c) and not (e.has("ob") and FIX.has(e.ob.t)):
				cols.append(c)
		if cols.size() < 2:
			continue
		var vals: Array = []
		for c in cols:
			vals.append(b[r][c])
		var last = vals.pop_back()
		vals.push_front(last)
		for i in cols.size():
			b[r][cols[i]] = vals[i]
			var e = vals[i]
			var prev_c: int = cols[(i - 1 + cols.size()) % cols.size()]
			e.sx = float(prev_c - cols[i]) if i > 0 else -1.0
			e.sx0 = e.sx
			e.conv = true
		moved_any = true
	if not moved_any:
		return false
	snd("swoosh", {"v": 0.35, "rate": 0.9})
	obj(func(t, dt):
		var f := minf(t / 0.28, 1.0)
		var ease := f * f * (3.0 - 2.0 * f)
		for r in lv.get("conv", []):
			for c in C:
				var e = at2(r, c)
				if e != null and e.get("conv", false):
					if f >= 1.0:
						e.sx = 0.0
						e.erase("conv")
						e.erase("sx0")
					else:
						e.sx = e.sx0 * (1.0 - ease)
		return f < 1.0, 0.3)
	return true

func _draw_belts(u: float) -> void:
	var rows: Array = lv.get("conv", [])
	if rows.is_empty():
		return
	_anim = true
	for r in rows:
		var y: float = OY + r * u
		var x0 := OX
		var w := u * C
		fill_rr(x0 - 4, y + 1, w + 8, u - 2, 10, Color("#2B2A33"))
		stroke_rr(x0 - 4, y + 1, w + 8, u - 2, 10, Color("#8E8AA0"), 2.0)
		var off := fmod(clock * u * 0.6, u * 0.5)
		var i := -1
		while true:
			var ax: float = x0 + i * u * 0.5 + off
			if ax > x0 + w:
				break
			if ax > x0 - 2:
				var cyy := y + u / 2
				draw_polyline(PackedVector2Array([Vector2(ax - 5, cyy - 8), Vector2(ax + 3, cyy), Vector2(ax - 5, cyy + 8)]), Color(1, 0.85, 0.35, 0.35), 3.0, true)
			i += 1

# ---- shop shutter: open 2 moves, closed 2 moves. Closed = the cell is locked (can't move, match or be hit).
func _is_shut_cell(r: int, c: int) -> bool:
	for p in shut_cells:
		if p[0] == r and p[1] == c:
			return true
	return false

func _shut_toggle() -> void:
	shut_closed = not shut_closed
	snd("ob_crate_hit", {"v": 0.7, "rate": 0.7})
	snd("swoosh", {"v": 0.4, "rate": 0.6 if shut_closed else 0.9})
	buzz.emit(13, 0.4)
	for p in shut_cells:
		var e = at2(p[0], p[1])
		if e == null:
			continue
		if shut_closed:
			if not e.has("ob") and not e.get("dead", false):
				e.ob = {"t": "shut", "hp": 999, "sq": 0.0, "fl": 0.0}
		elif e.has("ob") and e.ob.t == "shut":
			e.erase("ob")
	var from := shut_anim
	var to := 1.0 if shut_closed else 0.0
	obj(func(t, dt):
		var f := minf(t / 0.3, 1.0)
		shut_anim = lerpf(from, to, f * f * (3.0 - 2.0 * f))
		return f < 1.0, 0.32)

func _draw_shutters(u: float) -> void:
	if shut_cells.is_empty() or brk == null:
		return
	for p in shut_cells:
		var x: float = OX + p[1] * u
		var y: float = OY + p[0] * u
		if shut_anim > 0.01:
			var hgt := u * shut_anim
			draw_texture_rect_region(brk.TX.shut_c, Rect2(x - 1, y - 1, u + 2, hgt + 2), Rect2(0, 312 * (1.0 - shut_anim), 312, 312 * shut_anim))
		draw_texture_rect(brk.TX.shut_o, Rect2(x - 2, y - u * 0.12, u + 4, u + 4), false)

# ---- kuthu vilakku: the lit lamp blazes and sends fire along its row and column
func _fire_cross(r: int, c: int) -> void:
	buzz.emit(41, 0.8)
	snd("rocket", {"v": 0.7, "rate": 0.9})
	snd("blast", {"v": 0.5})
	flash = maxf(flash, 0.3)
	var x0 := cx(c)
	var y0 := cy(r)
	ring(x0, y0, "#FFC850", U * 2.5, 9)
	for d in [[0, 1], [0, -1], [1, 0], [-1, 0]]:
		var st := {"x": x0, "y": y0, "hit": {}}
		var dr: int = d[0]
		var dc: int = d[1]
		obj(func(t, dt):
			st.x += dc * 620.0 * dt
			st.y += dr * 620.0 * dt
			draw_circle(Vector2(st.x, st.y), U * 0.42, Color(1.0, 0.55, 0.1, 0.45))
			draw_circle(Vector2(st.x, st.y), U * 0.28, Color(1.0, 0.8, 0.3, 0.9))
			draw_circle(Vector2(st.x, st.y), U * 0.14, Color(1, 1, 0.9, 1))
			for kk in 3:
				fx.append({"k": "spark", "x": st.x - dc * 18 + rnd(-6, 6), "y": st.y - dr * 18 + rnd(-6, 6), "vx": -dc * rnd(40, 200) + rnd(-50, 50), "vy": -dr * rnd(40, 200) + rnd(-50, 50), "col": Color("#FF7A1A" if kk % 2 else "#FFD24A"), "a": 0.0, "l": rnd(0.2, 0.4)})
			var rr = roundi((st.y - OY - U / 2.0) / U)
			var cc = roundi((st.x - OX - U / 2.0) / U)
			var key := "%d,%d" % [rr, cc]
			if rr >= 0 and rr < R and cc >= 0 and cc < C and not st.hit.has(key) and not (rr == r and cc == c):
				st.hit[key] = 1
				if b[rr][cc] != null and not b[rr][cc].get("dead", false):
					hit(rr, cc, {"d": 0.0, "dx": dc * 220.0, "dy": dr * 220.0})
			return st.x > -70 and st.x < 460 and st.y > -70 and st.y < H + 70, 1.0)

# ---- 10 Dec: kuthu vilakku drawn at tile size (the art fills its width) + LIVE flames on the lit wicks:
# each flame flickers and sways on its own, a warm glow pulses round it, a newly lit wick pops up big, embers rise.
const LAMP_WICKS := [Vector2(31.2, 81.4), Vector2(67.8, 74.8), Vector2(156.0, 72.1), Vector2(244.2, 74.8), Vector2(280.8, 81.4)]
const LAMP_ORDER := [2, 1, 3, 0, 4]   # middle wick first, then outwards

func _draw_lamp(o: Dictionary, cx0: float, cy0: float, s: float) -> void:
	var S := s * 0.88   # 10 Dec: a little smaller so the base stays inside its own tile
	var x0 := cx0 - S / 2
	var y0 := cy0 - S / 2 - s * 0.02
	var lit: int = clampi(5 - int(o.hp), 0, 5)
	draw_texture_rect(brk.TX.lamp_0, Rect2(x0, y0, S, S), false)
	if not o.has("lt"):
		o.lt = [-9.0, -9.0, -9.0, -9.0, -9.0]
	for n in lit:
		var i: int = LAMP_ORDER[n]
		if o.lt[i] < -5.0:
			o.lt[i] = clock
		var p: Vector2 = Vector2(x0, y0) + LAMP_WICKS[i] / 312.0 * S
		var age: float = clock - o.lt[i]
		var pop := 1.0 + maxf(0.0, 0.8 * (1.0 - age / 0.3))       # a new flame pops up big, then settles
		var fl := 1.0 + 0.16 * sin(clock * 13.0 + i * 2.1) + 0.08 * sin(clock * 29.0 + i * 5.3)
		var h := S * 0.24 * fl * pop
		var w := S * 0.07 * (1.0 + 0.1 * sin(clock * 17.0 + i)) * pop
		var sway := sin(clock * 6.0 + i * 1.7) * S * 0.014
		var tip := p + Vector2(sway, -h)
		# glow
		var gr := S * 0.15 * (1.0 + 0.15 * sin(clock * 9.0 + i * 3.0)) * pop
		draw_circle(p + Vector2(0, -h * 0.35), gr * 1.6, Color(1.0, 0.62, 0.18, 0.13))
		draw_circle(p + Vector2(0, -h * 0.35), gr, Color(1.0, 0.75, 0.3, 0.22))
		# outer flame (orange), inner (yellow), core (white)
		for layer in 3:
			var k: float = [1.0, 0.68, 0.38][layer]
			var col: Color = [Color(1.0, 0.45, 0.08, 0.95), Color(1.0, 0.8, 0.25, 0.97), Color(1.0, 0.98, 0.85, 1.0)][layer]
			var base := p + Vector2(0, -h * 0.02 * layer)
			var pts := PackedVector2Array()
			var tp := base + (tip - base) * (0.55 + 0.45 * k)
			for j in 13:
				var a := PI * j / 12.0
				pts.append(base + Vector2(cos(a) * w * k, sin(a) * w * k * 0.6))
			pts.append(base + Vector2(-w * k, 0) + (tp - base) * 0.45 + Vector2(sway * 0.3, 0))
			pts.append(tp)
			pts.append(base + Vector2(w * k, 0) + (tp - base) * 0.45 + Vector2(sway * 0.3, 0))
			draw_colored_polygon(pts, col)
		# now and then an ember drifts up
		if randf() < 0.025:
			fx.append({"k": "spark", "x": tip.x, "y": tip.y, "vx": rnd(-15, 15), "vy": rnd(-90, -50), "col": Color("#FFB040"), "a": 0.0, "l": rnd(0.4, 0.7)})
	if lit > 0:
		_anim = true

# ---- temple elephant (2x2): every hit = one banana fed; fed 4 times -> it sprays water along both its columns
func _eleph_hit(BB: Dictionary, p: Array, blast_: bool) -> void:
	if BB.n <= 0 or BB.safe > clock:
		return
	BB.safe = clock + 0.28
	BB.sq = 1.0
	BB.n -= 1
	add_score(60)
	var ex: float = OX + (BB.c + 1) * U
	var ey: float = OY + (BB.r + 1.25) * U
	var sx := cx(p[1])
	var sy := cy(p[0])
	snd("pop", {"v": 0.6, "rate": 0.8})
	buzz.emit(13, 0.4)
	obj(func(t, dt):
		var f := minf(t / 0.35, 1.0)
		var x := lerpf(sx, ex, f)
		var y := lerpf(sy, ey, f) - sin(f * PI) * U * 0.8
		var sz: float = U * (1.0 - 0.4 * f)
		draw_set_transform(Vector2(x, y), f * 4.0, Vector2.ONE)
		draw_texture_rect(brk.TX.banana, Rect2(-sz / 2, -sz / 2, sz, sz), false)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if f >= 1.0:
			spark2(ex, ey, 10, ["#FFE45A", "#FFFFFF", "#7CCB6E"], 150)
			return false
		return true, 0.4)
	if BB.n <= 0:
		at(0.45, func(): _eleph_spray(BB))

func _eleph_spray(BB: Dictionary) -> void:
	buzz.emit(41, 1.0)
	snd("bk_rise", {"v": 0.8, "rate": 1.3})
	snd("ob_splash1", {"v": 1.0})
	snd("ob_splash2", {"v": 0.8})
	flash = maxf(flash, 0.25)
	var ex: float = OX + (BB.c + 1) * U
	var ey: float = OY + (BB.r + 1) * U
	ring(ex, ey, "#7FD8FF", U * 3.0, 10)
	if goal.get(BB.gk, 0) > 0:
		goal[BB.gk] -= 1
		fly.emit(BB.gk, ex, ey)
		goal_changed.emit(goal)
	# water jets along both columns, up and down
	for cc in [BB.c, BB.c + 1]:
		for dr in [1, -1]:
			var st := {"y": ey, "hit": {}}
			var x := cx(cc)
			var col: int = cc
			var dir: int = dr
			obj(func(t, dt):
				st.y += dir * 700.0 * dt
				draw_rect(Rect2(x - U * 0.22, minf(ey, st.y), U * 0.44, absf(st.y - ey)), Color(0.55, 0.85, 1.0, 0.35 * maxf(0.0, 1.0 - t * 1.2)))
				draw_circle(Vector2(x, st.y), U * 0.3, Color(0.75, 0.93, 1.0, 0.85))
				for kk in 2:
					fx.append({"k": "spark", "x": x + rnd(-8, 8), "y": st.y, "vx": rnd(-120, 120), "vy": rnd(-150, 40), "col": Color("#BFEAFF" if kk else "#FFFFFF"), "a": 0.0, "l": rnd(0.25, 0.45)})
				var rr = roundi((st.y - OY - U / 2.0) / U)
				var key := str(rr)
				if rr >= 0 and rr < R and not st.hit.has(key) and (rr < BB.r or rr >= BB.r + 2):
					st.hit[key] = 1
					if b[rr][col] != null and not b[rr][col].get("dead", false):
						hit(rr, col, {"d": 0.0, "dy": dir * 220.0})
				return st.y > -70 and st.y < H + 70, 1.2)
	# the elephant walks off (its cells open)
	BB.gone = clock
	at(0.5, func():
		for r in range(BB.r, BB.r + BB.h):
			for c in range(BB.c, BB.c + BB.w):
				var e = at2(r, c)
				if e != null and e.has("ob") and e.ob.t == "big":
					b[r][c] = null
		burst(ex, ey, ["#BFEAFF", "#FFFFFF", "#FFD24A"], 24, 300)
		sync())

func _draw_eleph(BB: Dictionary, x: float, y: float, s: float) -> void:
	if brk == null:
		return
	var u := float(U)
	var k: float = 1.0 + BB.sq * 0.05
	BB.sq = maxf(0.0, BB.sq - 0.06)
	if BB.sq > 0.0:
		_anim = true
	var al := 1.0
	if BB.has("gone"):
		al = clampf(1.0 - (clock - BB.gone) / 0.5, 0.0, 1.0)
		_anim = true
	var cxx := x + u
	var cyy := y + u
	var S := u * 2.25 * k
	draw_texture_rect(brk.TX["eleph_%d" % clampi(BB.n, 0, 4)], Rect2(cxx - S / 2, cyy - S / 2 - u * 0.05, S, S), false, Color(1, 1, 1, al))
	# 4 banana pips: bright = still hungry for it, faded = eaten
	for i in 4:
		var bx := cxx - u * 0.66 + i * u * 0.44
		var by := cyy + u * 0.88
		var a2 := (1.0 if i < BB.n else 0.25) * al
		draw_texture_rect(brk.TX.banana, Rect2(bx - u * 0.2, by - u * 0.2, u * 0.4, u * 0.4), false, Color(1, 1, 1, a2))

# ================================================================== 9 Dec: MAYIL MATCHBOX (legendary, level 101)
# Same approved Colour Matchbox lightning, but: a peacock tail fans open behind the box, then TWO waves of bolts
# (teal-blue on the first colour, gold on the second), "MAYIL!" + the big blast, then 5 feathers fall on obstacles
# (goal obstacles first).
const MAYIL_A := Color("#2A6BFF")   # peacock blue (from the icon)
const MAYIL_B := Color("#10B07C")   # peacock green (from the icon)

func _feather(x: float, y: float, ang: float, ln: float, w: float, al: float) -> void:
	# 9 Dec v4: full vane (dark green base -> teal tip) + fine strands on the edges + big rich eye with a gold rim
	var d := Vector2(cos(ang), sin(ang))
	var n := Vector2(-d.y, d.x)
	var o := Vector2(x, y)
	var vane := PackedVector2Array()
	var cols := PackedColorArray()
	var K := 14
	var edge: Array = []
	for i in K + 1:
		var t := 0.2 + 0.8 * i / float(K)
		var ww := sin((t - 0.2) / 0.8 * PI) * w * (0.55 + 0.45 * t)
		edge.append([o + d * ln * t, ww, t])
	for q in edge:
		vane.append(q[0] + n * q[1])
		cols.append(Color("#145E3C", al).lerp(Color("#1FA6A0", al), q[2]))
	for i in range(edge.size() - 1, -1, -1):
		var q = edge[i]
		vane.append(q[0] - n * q[1])
		cols.append(Color("#145E3C", al).lerp(Color("#1FA6A0", al), q[2]))
	draw_polygon(vane, cols)
	# lighter inner vane
	var inner := PackedVector2Array()
	for q in edge:
		inner.append(q[0] + n * q[1] * 0.55)
	for i in range(edge.size() - 1, -1, -1):
		inner.append(edge[i][0] - n * edge[i][1] * 0.55)
	draw_colored_polygon(inner, Color("#2FC27A", al * 0.55))
	# fine strands sticking out of the edges
	for q in edge:
		var p: Vector2 = q[0]
		var ww: float = q[1]
		var c := Color("#3BD08A", al * 0.75).lerp(Color("#5FE0D0", al * 0.75), q[2])
		draw_line(p + n * ww * 0.8, p + n * (ww + w * 0.22) - d * w * 0.25, c, maxf(1.0, w * 0.05), true)
		draw_line(p - n * ww * 0.8, p - n * (ww + w * 0.22) - d * w * 0.25, c, maxf(1.0, w * 0.05), true)
	draw_line(o, o + d * ln, Color("#F0CF78", al), maxf(1.2, w * 0.09), true)
	var e := o + d * ln * 0.8
	draw_circle(e, w * 0.66, Color("#E8B83F", al))        # gold rim
	draw_circle(e, w * 0.58, Color("#2B9C5C", al))
	draw_circle(e, w * 0.46, Color("#C99A2E", al))
	draw_circle(e, w * 0.36, Color("#17A3C4", al))
	draw_circle(e, w * 0.24, Color("#1A3FA8", al))
	draw_circle(e, w * 0.12, Color("#0A1238", al))
	draw_circle(e + Vector2(-w * 0.09, -w * 0.09), w * 0.06, Color(1, 1, 1, al * 0.8))

func _mayil_bolts(x0: float, y0: float, cells: Array, t0: float, step: float, c: Color, on_hit: Callable) -> void:
	var u = float(U)
	var L: Array = []
	for i in cells.size():
		var p = cells[i]
		var x1 = cx(p[1])
		var y1 = cy(p[0])
		L.append({"t": clock + t0 + i * step, "x1": x1, "y1": y1})
		at(t0 + i * step, func():
			ring(x1, y1, c.to_html(), u * 0.85, 4)
			spark2(x1, y1, 10, ["#FFFFFF", c.to_html()], 150)
			on_hit.call(p))
	var life = t0 + cells.size() * step + 0.45
	obj(func(t, dt):
		var f = t / life
		var a = 1.0 if f < 0.75 else maxf(0.0, (1.0 - f) / 0.25)
		for bm in L:
			if clock < bm.t:
				continue
			if not bm.has("j") or clock - bm.j > 0.05:
				bm.j = clock
				bm.P = _jag(x0, y0, bm.x1, bm.y1)
			var P: PackedVector2Array = bm.P
			draw_polyline(P, Color(c, 0.35 * a), u * 0.32, true)
			draw_polyline(P, Color(c, 0.95 * a), u * 0.16, true)
			draw_polyline(P, Color(1, 1, 1, a), u * 0.05, true)
			var pp = fmod((clock - bm.t) * 2.2, 1.0)
			draw_circle(Vector2(x0 + (bm.x1 - x0) * pp, y0 + (bm.y1 - y0) * pp), u * 0.1, Color(1, 1, 1, a))
		return t < life, life + 0.02)

func mayil_run(r: int, c: int, col: int, col2: int) -> void:
	buzz.emit(17, 0.8)
	var u = float(U)
	var x0 = cx(c)
	var y0 = cy(r)
	var e = b[r][c]
	if e != null:
		e.shakeT = 99.0
	var A: Array = []
	var Bc: Array = []
	for a in R:
		for bb in C:
			var f = at2(a, bb)
			if f == null or f.get("dead", false) or f.has("ob") or (a == r and bb == c):
				continue
			if f.k == col:
				A.append([a, bb])
			elif f.k == col2:
				Bc.append([a, bb])
	_near(A, r, c)
	_near(Bc, r, c)
	# 1) the peacock tail opens behind the box (0 - 0.55 s), stays while the bolts fly, then folds away
	snd("swoosh", {"v": 0.6, "rate": 0.8})
	snd("story_rise", {"v": 0.55})
	var step := 0.05
	var tB := 0.6 + A.size() * step + 0.2
	var T0 := tB + Bc.size() * step + 0.45
	var NF := 11
	var tEnd: float = tB + 0.2
	obj(func(t, dt):
		var g := minf(t / 0.45, 1.0)
		g = 1.0 - pow(1.0 - g, 3.0)
		var fold := clampf((t - tEnd) / 0.35, 0.0, 1.0)
		var al := 1.0 - fold
		var ln: float = u * 2.2 * g * (1.0 - 0.4 * fold)
		var rise: float = u * 0.25 * (1.0 - g)          # the tail rises up a little as it opens
		draw_circle(Vector2(x0, y0), ln * 0.8, Color(1.0, 0.86, 0.45, 0.14 * al * g))
		for i in NF:
			var f := (i + 0.5) / NF
			var ang := PI * 1.08 + PI * 0.84 * f + 0.025 * sin(clock * 5.0 + i)
			var sh: float = clampf(1.0 - absf(f - fmod(t * 1.4, 1.5)) * 4.0, 0.0, 1.0)
			_feather(x0, y0 + rise, ang, ln * (0.9 + 0.1 * sin(f * PI)), u * 0.3 * g, al * (0.88 + 0.12 * sh))
		return t < tEnd + 0.37, tEnd + 0.4)
	# 2) two waves of bolts: teal-blue on the first colour, gold on the second
	var hold := func(p):
		var g = at2(p[0], p[1])
		if g != null:
			g.shakeT = 99.0
			g.safe = clock + 5.0
	at(0.6, func():
		snd("matchbox", {"v": 0.4, "cut": maxf(0.5, (A.size() + Bc.size()) * step + 0.6)})
		snd("sparkler", {"off": 0.3, "v": 0.5, "rate": 1.15, "cut": maxf(0.5, (A.size() + Bc.size()) * step + 0.6)}))
	_mayil_bolts(x0, y0, A, 0.6, step, MAYIL_A, hold)
	_mayil_bolts(x0, y0, Bc, tB, step, MAYIL_B, hold)
	# 3) MAYIL! + the big blast (same as the matchbox, bigger)
	var L: Array = A + Bc
	at(T0, func():
		say.emit("MAYIL!")
		buzz.emit(41, 1.0)
		var bx = cx((C - 1) / 2.0)
		var by = cy((R - 1) / 2.0)
		snd("atom", {"v": 1.0})
		snd("blast", {"v": 0.6, "rate": 1.0})
		snd("fanfare", {"v": 0.45})
		ring(bx, by, "#FFFFFF", u * C * 1.1, 12)
		ring(bx, by, "#2A6BFF", u * C * 1.35, 14)
		ring(bx, by, "#10B07C", u * C * 0.9, 10)
		flash = maxf(flash, 0.6)
		for i in L.size():
			var p = L[i]
			var g = at2(p[0], p[1])
			if g != null:
				g.shakeT = 0.0
				g.safe = 0.0
			hit(p[0], p[1], {"d": i * 0.008, "pw": 1.35})
		var seen := {}
		for p in L + [[r, c]]:
			for dv in [[1, 0], [-1, 0], [0, 1], [0, -1]]:
				var a: int = p[0] + dv[0]
				var bb: int = p[1] + dv[1]
				var id := "%d,%d" % [a, bb]
				if seen.has(id):
					continue
				seen[id] = 1
				var f = at2(a, bb)
				if f != null and f.has("ob"):
					var pp := [a, bb]
					at(0.04, func():
						var g2 = at2(pp[0], pp[1])
						if g2 != null and g2.has("ob"):
							hit_ob(g2, pp, false))
		var m = b[r][c]
		if m != null:
			m.shakeT = 0.0
			b[r][c] = null
			pop(x0, y0, "#FFD24A", 1.6)
		spark2(x0, y0, 26, ["#2A6BFF", "#10B07C", "#5FE0D0", "#FFFFFF"], 420, 0.8))
	# 4) feather finale (v2: after the blast settles, big, slow glide with a glowing trail, flash on hit)
	at(T0 + 0.75, func():
		snd("swoosh", {"v": 0.5, "rate": 0.7})
		var obs: Array = []
		for a in R:
			for bb in C:
				var f = at2(a, bb)
				if f != null and f.has("ob"):
					var pri := 0 if goal.has(String(f.ob.t)) else 1
					obs.append([pri, randf(), a, bb])
		obs.sort()
		for i in mini(5, obs.size()):
			var a: int = obs[i][2]
			var bb: int = obs[i][3]
			var tx = cx(bb)
			var ty = cy(a)
			var sx = tx + rnd(-u * 1.2, u * 1.2)
			var sy = cy(0) - u * 1.5
			var dl := i * 0.16
			var dur := 0.85
			var trail: Array = []
			obj(func(t, dt):
				var q := clampf((t - dl) / dur, 0.0, 1.0)
				if q <= 0.0:
					return true
				var e2 := 1.0 - pow(1.0 - q, 2.0)
				var px = lerpf(sx, tx, e2) + sin(q * 8.0) * u * 0.45 * (1.0 - q)
				var py = lerpf(sy, ty, e2)
				trail.append(Vector2(px, py))
				if trail.size() > 10:
					trail.pop_front()
				for k in trail.size():
					var ta := float(k) / trail.size()
					draw_circle(trail[k], u * 0.12 * ta, Color(0.35, 0.95, 0.85, 0.45 * ta))
				var fa := 1.0 - maxf(0.0, (q - 0.9) / 0.1)
				draw_circle(Vector2(px, py), u * 0.45, Color(0.4, 1.0, 0.85, 0.18 * fa))
				_feather(px, py - u * 0.9, PI * 0.5 + sin(q * 6.0) * 0.35, u * 1.6, u * 0.3, fa)
				return q < 1.0, dl + dur + 0.05)
			at(dl + dur, func():
				var g = at2(a, bb)
				ring(tx, ty, "#10B07C", u * 1.1, 6)
				ring(tx, ty, "#2A6BFF", u * 0.7, 4)
				spark2(tx, ty, 16, ["#2A6BFF", "#10B07C", "#FFFFFF"], 220)
				snd("pop", {"v": 0.5, "rate": 1.2})
				buzz.emit(13, 0.5)
				if g != null and g.has("ob"):
					hit_ob(g, [a, bb], false)))
	finish(T0 + 2.2)

# ================================================================== combos (combos.js combo + fx26.js comboRun)
const KIND := {6: "rocket", 15: "rocket", 16: "rocket", 7: "pot", 8: "chakra", 9: "sky", 10: "bomb", 14: "matchbox"}

func combo(r1: int, c1: int, r2: int, c2: int) -> void:
	at(0.12, func(): buzz.emit(41, 1.0))   # 7 Dec: the strongest feel (after the swap tick)
	daily_ev.emit("combo", 1)   # 10 Dec: the app remembers the player has made a combo (no more combo hand)
	var a = b[r1][c1]
	var bb = b[r2][c2]
	var u = float(U)
	var dx = c2 - c1
	var dy = r2 - r1
	spend()
	busy = true
	a.firing = true
	bb.firing = true
	a.top = true
	snd("swoosh", {"v": 0.5, "cut": 0.4})
	obj(func(t, dt):
		var f = minf(t / 0.2, 1.0)
		var e = f * f
		a.sx = dx * e
		a.sy = dy * e
		bb.shakeT = 0.05
		return f < 1.0, 0.22)
	at(0.22, func():
		a.sx = 0.0
		a.sy = 0.0
		a.top = false
		b[r1][c1] = null
		b[r2][c2] = null
		var x = cx(c2)
		var y = cy(r2)
		stop = 0.06
		flash = maxf(flash, 0.3)
		ring(x, y, "#FFFFFF", u * 1.5, 10)
		ring(x, y, "#FFC62B", u * 2.4, 7)
		burst(x, y, ["#FFD24A", "#FFFFFF", "#FF7A1A"], 26, 330)
		snd("thud", {"v": 1.0})
		var T = combo_run(a.k, bb.k, r2, c2)
		finish(T))

func _hits(L: Array, d: float, pw: float = 1.3, src = null) -> void:
	for p in L:
		if at2(p[0], p[1]) != null:
			var o := {"d": d + (p[2] if p.size() > 2 else 0.0), "pw": pw}
			if src != null:
				o["src"] = src
			hit(p[0], p[1], o)

func boom(r: int, c: int, rad: int, d: float = 0.0) -> void:
	var u = float(U)
	at(d, func():
		var x = cx(c)
		var y = cy(r)
		snd("atom", {"v": 0.95, "rate": 0.85 if rad > 1 else 1.0})
		ring(x, y, "#FFFFFF", u * (rad + 1) * 1.1, 8)
		ring(x, y, "#FFB43A", u * (rad + 0.6), 6)
		flash = maxf(flash, 0.3)
		var L: Array = []
		for a in range(-rad, rad + 1):
			for bb in range(-rad, rad + 1):
				L.append([r + a, c + bb, 0.04 * maxi(absi(a), absi(bb))])
		_hits(L, 0.0, 1.4, Vector2(x, y)))

func c_fly(r: int, c: int, d: String, o: Dictionary = {}) -> void:
	var DIR = {"U": [-1, 0], "D": [1, 0], "L": [0, -1], "R": [0, 1]}
	var u = float(U)
	var dr: int = DIR[d][0]
	var dc: int = DIR[d][1]
	var sp: float = o.get("sp", 720.0)
	var big: bool = o.get("big", 0) != 0
	var sz = u * (1.75 if big else 1.5)
	var img = 15 if d == "R" else (16 if d == "L" else 6)
	var rot = PI if d == "D" else 0.0
	var st = {"x": cx(c), "y": cy(r), "seen": {}}
	var x0 = cx(0)
	var y0 = cy(0)
	at(o.get("d", 0.0), func():
		ring(st.x, st.y, "#FFB800", u * 1.2, 6)
		obj(func(t, dt):
			st.x += dc * sp * dt
			st.y += dr * sp * dt
			var L = u * 2.4
			var w = u * (0.42 if big else 0.3)
			draw_polyline_colors(PackedVector2Array([Vector2(st.x - dc * L, st.y - dr * L), Vector2(st.x, st.y)]), PackedColorArray([Color(1, 170 / 255.0, 40 / 255.0, 0), Color(1, 214 / 255.0, 90 / 255.0, 0.55)]), w, true)
			spr(img, st.x, st.y, sz, rot)
			for k in 4:
				fx.append({"k": "spark", "x": st.x - dc * 24 + rnd(-7, 7), "y": st.y - dr * 24 + rnd(-7, 7), "vx": -dc * rnd(60, 260) + rnd(-60, 60), "vy": -dr * rnd(60, 260) + rnd(-60, 60), "col": Color("#FF7A1A" if k % 2 else "#FFD24A"), "a": 0.0, "l": rnd(0.2, 0.42)})
			puff(st.x - dc * 34, st.y - dr * 34, "#F3F1FF", rnd(9, 17))
			var rr = roundi((st.y - y0) / u)
			var cc = roundi((st.x - x0) / u)
			var key = "%d,%d" % [rr, cc]
			if not st.seen.has(key) and at2(rr, cc) != null:
				st.seen[key] = 1
				hit(rr, cc, {"d": 0.0, "dx": dc * 220.0, "dy": dr * 220.0, "pw": 1.25 if big else 1.0})
			return st.x > -80 and st.x < W + 80 and st.y > -80 and st.y < H + 80, 3.0))

func line_from(r: int, c: int) -> void:
	for d in ["U", "D", "L", "R"]:
		c_fly(r, c, d, {"big": 1})

func plus(r: int, c: int, d: float = 0.0) -> void:
	var L: Array = []
	var i = 0
	for q in [[0, 0], [1, 0], [-1, 0], [0, 1], [0, -1]]:
		L.append([r + q[0], c + q[1], 0.04 if i else 0.0])
		i += 1
	_hits(L, d, 1.2)

func goal_cells(n: int, r: int, c: int) -> Array:
	return c_cells([[r, c]]).slice(0, n)

# a Chakra flies to a goal tile carrying another special (or nothing), then lands
func ride(r: int, c: int, tr: int, tc: int, pay, dur: float, done: Callable) -> void:
	var u = float(U)
	var x0 = cx(c)
	var y0 = cy(r)
	var x1 = cx(tc)
	var y1 = cy(tr)
	var P = [Vector2(x0, y0), Vector2(x0, y0 - u), Vector2(cx(rnd(0, C - 1)), cy(rnd(0, R - 1))), Vector2(x1, y1 - u * 1.2), Vector2(x1, y1)]
	snd("swoosh", {"v": 0.45, "rate": 0.85})
	snd("sparkler", {"v": 0.3, "rate": 0.8, "cut": dur, "off": 0.3})
	var st = {"ang": 0.0}
	obj(func(t, dt):
		var f = minf(t / dur, 1.0)
		var p = _path_at(P, f)
		var lift = f / 0.12 if f < 0.12 else (1.0 - (f - 0.85) / 0.15 if f > 0.85 else 1.0)
		var sc = 1.0 + 0.4 * lift
		st.ang += 0.3 + 0.2 * lift
		_ellipse(Vector2(p.x, p.y + u * 0.85 * lift), u * 0.4 * sc, u * 0.15 * sc, Color(40 / 255.0, 10 / 255.0, 70 / 255.0, 0.2 * lift))
		if pay != null:
			spr(6 if (pay == 15 or pay == 16) else pay, p.x, p.y - u * 0.7 * sc, u * 0.75 * sc, 0.0)
		spr(8, p.x, p.y, u * 0.95 * sc, st.ang)
		fx.append({"k": "spark", "x": p.x + rnd(-8, 8), "y": p.y + rnd(-8, 8), "vx": rnd(-90, 90), "vy": rnd(-90, 90), "col": Color("#FFD24A" if randf() < 0.5 else "#FF5AA0"), "a": 0.0, "l": 0.3})
		if f >= 1.0:
			ring(x1, y1, "#FF5AA0", u * 1.2, 6)
			snd("blast", {"v": 0.6, "rate": 1.15})
			done.call(tr, tc)
			return false
		return true, dur + 0.05)

func convert_to(r: int, c: int, kind: String) -> float:
	var col = top()
	var L: Array = []
	for a in R:
		for bb in C:
			var e = at2(a, bb)
			if e != null and not e.get("dead", false) and not e.has("ob") and not e.get("diya", false) and e.k == col and rest(e):
				L.append([a, bb])
	_near(L, r, c)
	var step = 0.07
	strike(r, c, L, 0.2, step, func(p):
		var e = at2(p[0], p[1])
		if e == null or e.get("dead", false) or e.k >= 6:
			return
		e.k = [6, 15, 16][randi() % 3] if kind == "rocket" else (10 if kind == "bomb" else 8)
		e.safe = clock + 0.3
		e.shakeT = 0.2
		e.firing = true)
	var T0 = 0.2 + L.size() * step + 0.5
	var gap = 0.22 if kind == "chakra" else 0.16
	var goals: Array = goal_cells(L.size(), r, c) if kind == "chakra" else []
	for i in L.size():
		var p = L[i]
		at(T0 + i * gap, func():
			var e = at2(p[0], p[1])
			if e == null or e.get("dead", false) or e.k < 6:
				return
			e.firing = false
			b[p[0]][p[1]] = null
			pop(cx(p[1]), cy(p[0]), "#FFC62B", 1.0)
			if e.k == 6:
				snd("rocket", {"v": 0.5, "rate": rnd(0.95, 1.12)})
				c_fly(p[0], p[1], "U" if randf() < 0.5 else "D")
			elif e.k == 15 or e.k == 16:
				snd("rocket", {"v": 0.5, "rate": rnd(0.95, 1.12)})
				c_fly(p[0], p[1], "L" if randf() < 0.5 else "R")
			elif e.k == 10:
				boom(p[0], p[1], 1, 0.0)
			else:
				var tt = goals[i] if i < goals.size() else [p[0], p[1]]
				ride(p[0], p[1], tt[0], tt[1], null, 0.9, func(a, bb): plus(a, bb)))
	return T0 + L.size() * gap + 1.3

# lightning to every tile at once, the whole board lights up, then it all bursts
func finale2(r: int, c: int) -> float:
	var u = float(U)
	var L: Array = []
	for a in R:
		for bb in C:
			var e = at2(a, bb)
			if e != null and not e.get("dead", false) and not (a == r and bb == c):
				L.append([a, bb])
	snd("matchbox", {"v": 0.6, "cut": 0.5})
	flash = maxf(flash, 0.25)
	strike(r, c, L, 0.25, 0.0, func(p):
		var e = at2(p[0], p[1])
		if e != null and not e.has("ob"):
			e.shakeT = 99.0
			e.safe = clock + 3.0, 0.9)
	at(0.25, func():
		flash = maxf(flash, 0.35)
		snd("blast", {"off": 0.2, "v": 0.6, "rate": 1.3, "cut": 0.3}))
	at(1.2, func():
		var bx = cx((C - 1) / 2.0)
		var by = cy((R - 1) / 2.0)
		snd("finale", {"v": 0.9})
		snd("atom", {"v": 1.0, "rate": 0.85})
		flash = 0.7
		ring(bx, by, "#FFFFFF", u * C * 1.2, 12)
		ring(bx, by, "#BFE3FF", u * C * 0.9, 9)
		for p in L:
			var e = at2(p[0], p[1])
			if e != null:
				e.shakeT = 0.0
				e.safe = 0.0
			var d = Vector2(p[0] - r, p[1] - c).length() * 0.03
			if e != null and e.k >= 6 and not e.has("ob"):
				at(d, func():
					var f = at2(p[0], p[1])
					if is_same(f, e):
						b[p[0]][p[1]] = null
						pop(cx(p[1]), cy(p[0]), "#FFD24A", 1.0))
			else:
				hit(p[0], p[1], {"d": d, "pw": 1.4}))
	return 2.2

func combo_run(ka: int, kb: int, r: int, c: int) -> float:
	var A: String = KIND.get(ka, "")
	var Bk: String = KIND.get(kb, "")
	var ks = [A, Bk]
	ks.sort()
	var key = "%s|%s" % ks
	match key:
		"rocket|rocket":
			snd("rocket", {"rate": 0.95})
			snd("rocket", {"rate": 1.08, "v": 0.7, "at": 0.05})
			line_from(r, c)
			return 1.15
		"bomb|rocket":
			snd("rocket", {"rate": 0.92})
			snd("rocket", {"rate": 1.06, "v": 0.7, "at": 0.06})
			snd("atom", {"v": 0.6})
			for d in range(-1, 2):
				c_fly(r + d, c, "L", {"big": 1})
				c_fly(r + d, c, "R", {"big": 1})
				c_fly(r, c + d, "U", {"big": 1})
				c_fly(r, c + d, "D", {"big": 1})
			return 1.4
		"chakra|rocket":
			var t1 = goal_cells(1, r, c)
			var tt = t1[0] if not t1.is_empty() else [r, c]
			ride(r, c, tt[0], tt[1], ka if A == "rocket" else kb, 1.2, func(a, bb):
				snd("rocket")
				line_from(a, bb))
			return 2.4
		"bomb|bomb":
			boom(r, c, 2, 0.0)
			return 1.2
		"bomb|chakra":
			var t2 = goal_cells(1, r, c)
			var tt = t2[0] if not t2.is_empty() else [r, c]
			ride(r, c, tt[0], tt[1], 10, 1.2, func(a, bb): boom(a, bb, 1, 0.1))
			return 2.4
		"chakra|chakra":
			var gs = goal_cells(3, r, c)
			for i in gs.size():
				var t3 = gs[i]
				at(i * 0.18, func(): ride(r, c, t3[0], t3[1], null, 1.1, func(a, bb): plus(a, bb)))
			return 2.3
		"pot|rocket":
			var t1 := c_target(r, c)
			snd("flowerpot", {"cut": 0.9})
			c_carry(r, c, t1[0], t1[1], kb if A == "pot" else ka, 0.7)
			at(0.72, func():
				snd("rocket")
				line_from(t1[0], t1[1]))
			return 1.85
		"pot|pot":
			snd("flowerpot")
			snd("flowerpot", {"at": 0.55, "rate": 1.06, "v": 0.8})
			c_fountain(r, c, 1.7)
			for w in 3:
				at(0.35 + w * 0.42, func(): c_pot(r, c, 8, {"h": 150.0 - w * 20.0}))
			return 2.35
		"chakra|pot":
			var t2 := c_target(r, c)
			snd("flowerpot")
			c_fountain(r, c, 0.9)
			c_pot(r, c, 8, {"excl": [t2]})
			at(0.25, func(): c_carry(r, c, t2[0], t2[1], 8, 0.65))
			at(0.9, func():
				snd("chakra", {"cut": 0.9, "rate": 1.1})
				c_spin(t2[0], t2[1], 1, {"S": 0.28}))
			return 1.95
		"bomb|pot":
			snd("flowerpot")
			c_fountain(r, c, 0.6)
			c_pot(r, c, 6, {})
			boom(r, c, 1, 0.35)
			return 1.6
		"rocket|sky", "chakra|sky", "pot|sky", "bomb|sky":
			snd("skyshot", {"cut": 2.6})
			return c_convert_sky(r, c, kb if A == "sky" else ka)
		"sky|sky":
			snd("skyshot", {"cut": 2.6})
			skyshot(r, c, top(), 0, 0, false)
			at(0.5, func(): skyshot(r, c, top(), 0, 0, false))
			return 2.4
		"matchbox|rocket":
			return convert_to(r, c, "rocket")
		"bomb|matchbox":
			return convert_to(r, c, "bomb")
		"chakra|matchbox":
			return convert_to(r, c, "chakra")
		"matchbox|matchbox":
			return finale2(r, c)
	# not designed: both fire together as a cross and a 3x3 (combos.js)
	snd("rocket")
	line_from(r, c)
	boom(r, c, 1, 0.0)
	return 1.3

# ================================================================== gold floor carpet (fx26.js goldCarpet)
func _is_gold(r: int, c: int) -> bool:
	var f = fl.get("%d,%d" % [r, c])
	return f != null and f.t == "gold"

# static part (fill, lattice, diamonds, dots, edges) is drawn once by a child node and redrawn only when gold breaks;
# only the moving shine and the twinkles are drawn every frame
var gold_node: Node2D

func gold_changed() -> void:
	if gold_node == null:
		gold_node = CMGold.new()
		gold_node.g = self
		gold_node.show_behind_parent = true
		add_child(gold_node)
	gold_node.queue_redraw()

# segment of the line {p : n.p = d} inside the square [L, L+u] x [T, T+u]
static func _seg_in_cell(n: Vector2, d: float, L: float, T_: float, u: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var cs := [Vector2(L, T_), Vector2(L + u, T_), Vector2(L + u, T_ + u), Vector2(L, T_ + u)]
	for i in 4:
		var a: Vector2 = cs[i]
		var b: Vector2 = cs[(i + 1) % 4]
		var fa := n.dot(a) - d
		var fb := n.dot(b) - d
		if (fa <= 0 and fb > 0) or (fa > 0 and fb <= 0):
			pts.append(a.lerp(b, fa / (fa - fb)))
	return pts

func _gold_static(ci: CanvasItem, u: float) -> void:
	var g0 := Vector2(OX, OY)
	var gd := Vector2(u * C, u * R)
	var stops := [[0.0, Color("#FBD966")], [0.35, Color("#E9A72A")], [0.6, Color("#FFE48A")], [1.0, Color("#D18E1C")]]
	var line_col := Color(160 / 255.0, 95 / 255.0, 10 / 255.0, 0.35)
	var segs := PackedVector2Array()
	for r in R:
		for c in C:
			if not _is_gold(r, c):
				continue
			var L := OX + c * u
			var T_ := OY + r * u
			var q := PackedVector2Array([Vector2(L - 0.5, T_ - 0.5), Vector2(L + u + 0.5, T_ - 0.5), Vector2(L + u + 0.5, T_ + u + 0.5), Vector2(L - 0.5, T_ + u + 0.5)])
			var cols := PackedColorArray()
			for p in q:
				var k := clampf((p - g0).dot(gd) / gd.length_squared(), 0.0, 1.0)
				var col: Color = stops[-1][1]
				for i in range(1, stops.size()):
					if k <= stops[i][0]:
						col = (stops[i - 1][1] as Color).lerp(stops[i][1], (k - stops[i - 1][0]) / (stops[i][0] - stops[i - 1][0]))
						break
				cols.append(col)
			ci.draw_polygon(q, cols)
			# lattice: lines x - y = OX - OY + k u/2 and x + y = OX + OY + u R + k u/2
			for k in range(-R * 2, (C + R) * 2):
				var s1 := _seg_in_cell(Vector2(1, -1), OX - OY + k * u / 2.0, L, T_, u)
				if s1.size() == 2: segs.append_array(s1)
				var s2 := _seg_in_cell(Vector2(1, 1), OX + OY + u * R + k * u / 2.0, L, T_, u)
				if s2.size() == 2: segs.append_array(s2)
	if not segs.is_empty():
		ci.draw_multiline(segs, line_col, 1.0)
	var ec := Color("#FFF6CC")
	for r in R:
		for c in C:
			if not _is_gold(r, c):
				continue
			var L := OX + c * u
			var T_ := OY + r * u
			var mx := L + u / 2
			var my := T_ + u / 2
			var d := u * 0.22
			ci.draw_colored_polygon(PackedVector2Array([Vector2(mx, my - d), Vector2(mx + d, my), Vector2(mx, my + d), Vector2(mx - d, my)]), Color("#FFF1B8"))
			ci.draw_colored_polygon(PackedVector2Array([Vector2(mx, my - d * 0.5), Vector2(mx + d * 0.5, my), Vector2(mx, my + d * 0.5), Vector2(mx - d * 0.5, my)]), Color("#E39A1E"))
			for p in [Vector2(L, T_), Vector2(L + u, T_), Vector2(L, T_ + u), Vector2(L + u, T_ + u)]:
				ci.draw_circle(p, u * 0.05, Color(1, 250 / 255.0, 220 / 255.0, 0.9))
			var i2 := 2.5
			if not _is_gold(r - 1, c): ci.draw_line(Vector2(L, T_ + i2), Vector2(L + u, T_ + i2), ec, 1.8, true)
			if not _is_gold(r + 1, c): ci.draw_line(Vector2(L, T_ + u - i2), Vector2(L + u, T_ + u - i2), ec, 1.8, true)
			if not _is_gold(r, c - 1): ci.draw_line(Vector2(L + i2, T_), Vector2(L + i2, T_ + u), ec, 1.8, true)
			if not _is_gold(r, c + 1): ci.draw_line(Vector2(L + u - i2, T_), Vector2(L + u - i2, T_ + u), ec, 1.8, true)

func _gold_carpet(u: float) -> void:
	if gold_node == null:
		var any := false
		for k in fl:
			if fl[k].t == "gold":
				any = true
				break
		if not any:
			return
		gold_changed()
	var t := clock
	var sx := OX - u * 3 + fmod(t * 90.0, u * C + u * 8)
	var c0 := maxi(0, int(floor((sx - OX) / u)))
	var c1 := mini(C - 1, int(floor((sx + u * 2.4 - OX) / u)))
	for r in R:
		for c in C:
			if not _is_gold(r, c):
				continue
			var L := OX + c * u
			var T_ := OY + r * u
			if c >= c0 and c <= c1:
				var a0 := maxf(sx, L)
				var a1 := minf(sx + u * 2.4, L + u)
				if a1 > a0:
					var mid := sx + u * 1.2
					var xs := [a0]
					if mid > a0 and mid < a1:
						xs.append(mid)
					xs.append(a1)
					for i in range(xs.size() - 1):
						var x0: float = xs[i]
						var x1: float = xs[i + 1]
						var c_a := Color(1, 1, 245 / 255.0, 0.5 * (1.0 - absf((x0 - sx) / (u * 2.4) - 0.5) * 2.0))
						var c_b := Color(1, 1, 245 / 255.0, 0.5 * (1.0 - absf((x1 - sx) / (u * 2.4) - 0.5) * 2.0))
						draw_polygon(PackedVector2Array([Vector2(x0, T_), Vector2(x1, T_), Vector2(x1, T_ + u), Vector2(x0, T_ + u)]), PackedColorArray([c_a, c_b, c_b, c_a]))
			if (r * 7 + c * 3) % 5 == 0:
				var px := L + u * 0.78
				var py := T_ + u * 0.22
				var s2 := u * 0.13 * (0.6 + 0.4 * absf(sin(t * 3.0 + r + c)))
				draw_colored_polygon(PackedVector2Array([Vector2(px, py - s2), Vector2(px + s2 * 0.3, py - s2 * 0.3), Vector2(px + s2, py), Vector2(px + s2 * 0.3, py + s2 * 0.3), Vector2(px, py + s2), Vector2(px - s2 * 0.3, py + s2 * 0.3), Vector2(px - s2, py), Vector2(px - s2 * 0.3, py - s2 * 0.3)]), Color.WHITE)


# ================================================================== sweet-shop cabinet (cabinet.js)
const CR_R := [[22, 65, 56, 56], [79, 69, 56, 52], [136, 65, 56, 56], [22, 152, 56, 52], [79, 148, 56, 56], [136, 148, 56, 56]]
# cabinet kinds (cabinet.js): map letter -> art name; each 2x2 with 6 items, item rects per kind
const CAB_V := {"B": "bottles", "U": "cups", "Q": "kaapi"}
const CAB_R := {"": CR_R,
	"kaapi": [[23, 61, 54, 58], [80, 61, 54, 58], [137, 61, 54, 58], [23, 144, 54, 58], [80, 144, 54, 58], [137, 144, 54, 58]],
	"cups": [[23, 84, 54, 42], [80, 84, 54, 42], [137, 84, 54, 42], [23, 160, 54, 42], [80, 160, 54, 42], [137, 160, 54, 42]],
	"bottles": [[43.5, 96.9, 77.5, 33.0], [123.1, 98.7, 76.9, 30.8], [81.6, 74.5, 78.1, 36.0], [43.1, 166.6, 76.9, 30.1], [125.7, 166.2, 77.5, 32.3], [77.8, 145.0, 76.9, 31.6]]}
func _cab_tex(BB: Dictionary, part: String) -> Texture2D:
	var v: String = BB.get("v", "")
	if v == "bottles" and part == "base":
		var lvd: int = mini(7, (0 if BB.get("door", 0) else 1) + int(BB.get("hits", 0)))
		if lvd > 0:
			return IC["cab-bottles-base%d" % lvd]
	return IC["cab-%s" % part] if v == "" else IC["cab-%s-%s" % [v, part]]
const CR_K := [0, 1, 2, 1, 2, 0]
const CR_C := [["#FF9E2A", "#FFC25A", "#E07B12", "#FFE3A0"], ["#FF8A00", "#FFB43A", "#D85E00", "#FFD06A"], ["#F7F1E0", "#E8DFC6", "#FFFFFF", "#C9CCD8"]]
const CR_BODY := ["#D89050", "#B46A2C", "#8A4818"]
const CG := {"W": 240.0, "H": 240.0, "FX": 6.0, "FY": 22.0, "FW": 202.0, "FH": 210.0, "IX": 22.0, "IY": 38.0, "IW": 170.0, "IH": 166.0}

func _draw_cab(BB: Dictionary, x: float, y: float, s: float) -> void:
	var u := float(U)
	var Wd: float = BB.w * u - (u - s)
	var Hd: float = BB.h * u - (u - s)
	var k: float = 1.0 + BB.sq * 0.035
	BB.sq = maxf(0.0, BB.sq - 0.06)
	var dw := Wd * 1.06
	var dh := dw * CG.H / CG.W
	if dh > Hd * 1.08:
		dh = Hd * 1.08
		dw = dh * CG.W / CG.H
	var sc := dw / CG.W
	var ox := -dw / 2.0
	var oy := -dh / 2.0 - 2.0
	BB.geo = {"cx": x + Wd / 2, "cy": y + Hd / 2, "ox": ox, "oy": oy, "sc": sc}
	var tr := Transform2D(0.0, Vector2(x + Wd / 2, y + Hd / 2 + Hd * 0.45)) * Transform2D(sin(BB.sq * 22.0) * BB.sq * 0.035, Vector2.ZERO) * Transform2D(0.0, Vector2(k, k), 0.0, Vector2.ZERO) * Transform2D(0.0, Vector2(0, -Hd * 0.45))
	draw_set_transform_matrix(tr)
	draw_texture_rect(_cab_tex(BB, "base"), Rect2(ox, oy, dw, dh), false)
	var isb: bool = BB.get("v", "") == "bottles"
	for L in ([] if isb else BB.cracks):
		var p1 := PackedVector2Array()
		var p2 := PackedVector2Array()
		for q in L:
			p1.append(Vector2(ox + (q.x + 0.8) * sc, oy + (q.y + 0.8) * sc))
			p2.append(Vector2(ox + q.x * sc, oy + q.y * sc))
		draw_polyline(p1, Color(1, 236 / 255.0, 200 / 255.0, 0.55), 2 * sc, true)
		draw_polyline(p2, Color(50 / 255.0, 18 / 255.0, 2 / 255.0, 0.85), 1.4 * sc, true)
	var it: Texture2D = _cab_tex(BB, "items")
	var RR: Array = CAB_R.get(BB.get("v", ""), CR_R)
	if isb:
		# each bottle is its own picture (they overlap); a bottle about to burst swells for 0.12 s
		for j in RR.size():
			var bul: float = float(BB.get("bul", {}).get(j, -9.0))
			var age := clock - bul
			if BB.done.has(j) and not (age >= 0.0 and age < 0.12):
				continue
			var tx: Texture2D = IC["cab-bottles-b%d" % j]
			if age >= 0.0 and age < 0.12:
				var q := age / 0.12
				var r0: Array = RR[j]
				var cxp: float = ox + (r0[0] + r0[2] / 2.0) * sc
				var cyp: float = oy + (r0[1] + r0[3] / 2.0) * sc
				var kx := 1.0 + 0.2 * q
				var ky := 1.0 + 0.3 * q
				draw_texture_rect(tx, Rect2(cxp + (ox - cxp) * kx, cyp + (oy - cyp) * ky, dw * kx, dh * ky), false)
			else:
				draw_texture_rect(tx, Rect2(ox, oy, dw, dh), false)
	for j in (0 if isb else RR.size()):
		if BB.done.has(j):
			continue
		var r: Array = RR[j]
		var ex := 0.06
		var src := Rect2(r[0] - r[2] * ex, r[1] - r[3] * ex, r[2] * (1 + 2 * ex), r[3] * (1 + 2 * ex)).intersection(Rect2(0, 0, 240, 240))
		draw_texture_rect_region(it, Rect2(ox + src.position.x * sc, oy + src.position.y * sc, src.size.x * sc, src.size.y * sc), Rect2(src.position * it.get_width() / 240.0, src.size * it.get_width() / 240.0))
	if BB.door:
		draw_texture_rect(_cab_tex(BB, "door"), Rect2(ox, oy, dw, dh), false)
		# 18 Nov: a subtle painted picture of what is inside, on each closed door (no numbers)
		var pv: String = BB.get("v", "")
		var pt: Texture2D = null if pv == "bottles" else PAINT.get(pv)
		if pt != null:
			var ps := dw * (0.3 if pv == "kaapi" else 0.24)
			var pc := Color(1, 0.96, 0.88, 0.34)
			var spots: Array = [[0.5, 0.5]] if pv == "kaapi" else [[0.285, 0.47], [0.715, 0.47]]
			for q in spots:
				draw_texture_rect(pt, Rect2(ox + dw * q[0] - ps / 2, oy + dh * q[1] - ps / 2, ps, ps), false, pc)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _p2s(BB: Dictionary, px: float, py: float) -> Vector2:
	var g: Dictionary = BB.geo
	return Vector2(g.cx + g.ox + px * g.sc, g.cy + g.oy + py * g.sc)

# a polygon (image px) of a 240 x 240 picture as a flying piece
func _crop(tex: Texture2D, P: Array, sc: float) -> Dictionary:
	var a := Vector2(1e9, 1e9)
	var A := Vector2(-1e9, -1e9)
	for p in P:
		a = Vector2(minf(a.x, p.x), minf(a.y, p.y))
		A = Vector2(maxf(A.x, p.x), maxf(A.y, p.y))
	var c := (a + A) / 2.0
	var pts := PackedVector2Array()
	var uvs := PackedVector2Array()
	for p in P:
		pts.append((p - c) * sc)
		uvs.append(p / 240.0)
	return {"tex": tex, "pts": pts, "uvs": uvs, "cx": c.x, "cy": c.y, "h": (A.y - a.y) * sc}

static func _rectp(x: float, y: float, w: float, h: float) -> Array:
	return [Vector2(x, y), Vector2(x + w, y), Vector2(x + w, y + h), Vector2(x, y + h)]

func _cab_crack(BB: Dictionary) -> void:
	var g := CG
	var side := randi() % 4
	var px: float
	var py: float
	if side == 0:
		px = rnd(g.FX + 10, g.FX + g.FW - 10); py = rnd(g.FY + 3, g.IY - 4)
	elif side == 1:
		px = rnd(g.FX + 2, g.IX - 3); py = rnd(g.IY, g.IY + g.IH)
	elif side == 2:
		px = rnd(g.IX + g.IW + 3, g.FX + g.FW - 2); py = rnd(g.IY, g.IY + g.IH)
	else:
		px = rnd(g.FX + 10, g.FX + g.FW - 10); py = rnd(g.IY + g.IH + 2, g.FY + g.FH - 4)
	var a := rnd(0, 6.28)
	var pts := [Vector2(px, py)]
	for i in 5:
		a += rnd(-0.8, 0.8)
		px += cos(a) * rnd(4, 8)
		py += sin(a) * rnd(3, 6)
		pts.append(Vector2(px, py))
	BB.cracks.append(pts)

func hit_big(BB: Dictionary, blast_: bool) -> void:
	if not BB.has("geo") or BB.n <= 0 or BB.safe > clock:
		return
	BB.safe = clock + (0.3 if blast_ else 0.25)
	BB.sq = 1.0
	var n := 2 if blast_ else 1
	if BB.door:
		BB.door = 0
		n -= 1
		_break_cover(BB)
		_cab_crack(BB)
		_cab_crack(BB)
	var i := 0
	while i < n and BB.n > 0:
		_break_plate(BB, i * 0.1)
		BB.n -= 1
		BB.hits += 1
		add_score(60)
		_cab_crack(BB)
		if BB.hits % 2:
			_cab_crack(BB)
		i += 1
	if BB.n <= 0:
		at(0.3, func(): _cab_down(BB))

func _break_cover(BB: Dictionary) -> void:
	var g: Dictionary = BB.geo
	var sc: float = g.sc
	var isb: bool = BB.get("v", "") == "bottles"
	if isb:
		snd("ob_bangle", {"v": 1.0})       # 4 Dec: the glass front shatters
		snd("ob_crate_hit", {"v": 0.5})
	else:
		snd("thud", {"v": 0.8, "rate": 1.2})
		snd("tick", {"v": 0.7, "rate": 1.6})
	var x0: float = CAB_IN[0] if isb else CG.IX - 3
	var y0: float = CAB_IN[1] if isb else CG.IY - 3
	var cw: float = CAB_IN[2] if isb else CG.IW + 6
	var ch: float = CAB_IN[3] if isb else CG.IH + 6
	var door: Texture2D = IC["cab-door"]
	var pieces := [] if isb else [[_rectp(x0, y0, cw / 2, ch), {"dir": -1, "big": 1}], [_rectp(x0 + cw / 2, y0, cw / 2, ch), {"dir": 1, "big": 1}]]
	for i in 14:
		var gx := x0 + 9 + rnd(0, cw - 40)
		var gy := y0 + 9 + rnd(0, ch - 40)
		var sz := rnd(24, 40)
		pieces.append([[Vector2(gx, gy), Vector2(gx + sz * rnd(0.7, 1.1), gy + rnd(-4, 6)), Vector2(gx + rnd(0, sz * 0.6), gy + sz * rnd(0.9, 1.4))], {"dir": -1 if gx < x0 + cw / 2 else 1, "shard": 1}])
	for pc in pieces:
		var c := _crop(door, pc[0], sc)
		var o: Dictionary = pc[1]
		var q := _p2s(BB, c.cx, c.cy)
		if o.has("big"):
			fly3d.fly(c, q.x, q.y, {"s0": 1.1, "vx": o.dir * rnd(140, 200), "vy": -rnd(380, 460), "vz": 1.5, "zmax": 1.3, "wy": o.dir * rnd(5, 7), "wx": rnd(-2, 2), "vr": o.dir * rnd(1.5, 3)})
		else:
			fly3d.fly(c, q.x, q.y, {"s0": 1.4, "vx": o.dir * rnd(40, 260), "vy": -rnd(260, 520), "vz": rnd(1.2, 2), "zmax": rnd(1, 1.8), "wx": rnd(-9, 9), "wy": rnd(-9, 9), "vr": rnd(-6, 6), "g": 1500.0})
	fly3d.impact(g.cx, g.cy, 70, true)
	fly3d.spray(g.cx, g.cy, CR_BODY, 16, "s", {"s0": 8.0, "s1": 16.0})
	fly3d.spray(g.cx, g.cy, ["#DDF3FF", "#FFFFFF", "#BFE3F7"], 16, "c", {"s0": 3.0, "s1": 6.0, "v0": 200.0, "v1": 480.0})
	deb.bits(g.cx, g.cy, 16, CR_BODY + ["#DDF3FF", "#FFFFFF", "#BFE3F7"], 5, 1.1, {"shape": "tri"})

func _break_plate(BB: Dictionary, d: float) -> void:
	var left: Array = []
	var RR: Array = CAB_R.get(BB.get("v", ""), CR_R)
	for j in RR.size():
		if not BB.done.has(j):
			left.append(j)
	if left.is_empty():
		return
	var j: int = left[randi() % left.size()]
	var r: Array = RR[j]
	var kind: int = CR_K[j]
	BB.done[j] = 1
	if BB.get("v", "") == "bottles":
		_pop_bottle(BB, j, r, d)
		return
	at(d, func():
		if not BB.has("geo"):
			return
		var g: Dictionary = BB.geo
		var sc: float = g.sc
		var c := _p2s(BB, r[0] + r[2] / 2.0, r[1] + r[3] / 2.0)
		var side := -1.0 if c.x < g.cx else 1.0
		var it: Texture2D = _cab_tex(BB, "items")
		# 4 x 4 jagged pieces of the sweets
		var sx: float = r[0] + 4
		var sw: float = r[2] - 8
		var sy: float = r[1]
		var sh: float = r[3] - 16
		for a in 4:
			for bb in 4:
				var x0 := sx + sw * a / 4.0
				var y0 := sy + sh * bb / 4.0
				var w := sw / 4.0
				var h := sh / 4.0
				var P: Array = []
				for q in 6:
					var t := q / 6.0 * 6.283 + rnd(0, 0.5)
					P.append(Vector2(x0 + w / 2 + cos(t) * w * rnd(0.45, 0.75), y0 + h / 2 + sin(t) * h * rnd(0.45, 0.75)))
				var cp := _crop(it, P, sc)
				var qq := _p2s(BB, cp.cx, cp.cy)
				fly3d.fly(cp, qq.x, qq.y, {"s0": 2.1, "vx": (a - 1.5) * rnd(80, 170) + side * rnd(10, 60) + rnd(-30, 30), "vy": -rnd(260, 430) + (bb - 1.5) * 50,
					"vz": rnd(0.7, 1.3), "zmax": rnd(0.6, 1.1), "wx": rnd(-8, 8), "wy": rnd(-8, 8), "vr": rnd(-6, 6), "g": 1150.0})
		var pl := _crop(it, _rectp(r[0] - 2, r[1] + r[3] - 17, r[2] + 4, 20), sc)
		var q2 := _p2s(BB, pl.cx, pl.cy)
		fly3d.fly(pl, q2.x, q2.y, {"s0": 1.6, "vx": side * rnd(60, 140), "vy": -rnd(220, 320), "vz": 1.0, "zmax": 0.9, "wx": side * rnd(5, 8), "vr": side * rnd(1, 2.5), "g": 1600.0})
		fly3d.impact(c.x, c.y, 34, false)
		snd("pop", {"v": 0.7, "rate": 0.85 + BB.hits * 0.03})
		snd("paper", {"v": 0.5, "rate": 1.2})
		var SC: Array = CR_C[kind]
		fly3d.spray(c.x, c.y, SC, 24, "c", {"s0": 5.0, "s1": 11.0, "v0": 80.0, "v1": 300.0, "g": 1000.0})
		fly3d.spray(c.x, c.y, SC, 8, "c", {"s0": 9.0, "s1": 14.0, "v0": 60.0, "v1": 200.0, "g": 1100.0})
		fly3d.spray(c.x, c.y, ["#FFFFFF", "#FFF4C8"], 8, "c", {"s0": 3.0, "s1": 5.0, "v0": 150.0, "v1": 380.0})
		fly3d.spray(c.x, c.y, CR_BODY, 6, "s", {"s0": 7.0, "s1": 12.0, "v0": 120.0, "v1": 300.0})
		deb.bits(c.x, c.y, 16, SC, 4, 1.3, {"shape": "tri"})
		if goal.get(BB.gk, 0) > 0:
			goal[BB.gk] -= 1
			goal_changed.emit(goal))

const CAB_IN := [25.5, 61.7, 189.0, 141.3]   # 4 Dec: glass front of the soda cabinet (240 space)

# 4 Dec: one grape bottle bursts - it swells (drawn in _draw_cab), then glass bits, a pre-made grape splash
# flipbook, a few wood splinters from the new damage, and the wet splash sound
func _pop_bottle(BB: Dictionary, j: int, r: Array, d: float) -> void:
	if not BB.has("bul"):
		BB.bul = {}
	BB.bul[j] = clock + d
	at(d + 0.12, func():
		if not BB.has("geo"):
			return
		var g: Dictionary = BB.geo
		var sc: float = g.sc
		var c := _p2s(BB, r[0] + r[2] / 2.0, r[1] + r[3] / 2.0)
		var tx: Texture2D = IC["cab-bottles-b%d" % j]
		for q in 7:
			var px: float = r[0] + rnd(0.1, 0.9) * r[2]
			var py: float = r[1] + rnd(0.1, 0.9) * r[3]
			var z: float = rnd(5, 11)
			var P := [Vector2(px - z, py - z * 0.5), Vector2(px + z, py - z * 0.3), Vector2(px + z * 0.2, py + z * 0.8)]
			var cp := _crop(tx, P, sc)
			var qq := _p2s(BB, cp.cx, cp.cy)
			fly3d.fly(cp, qq.x, qq.y, {"s0": 1.6, "vx": rnd(-260, 260), "vy": -rnd(220, 480), "vz": rnd(0.8, 1.3), "zmax": rnd(0.7, 1.1), "wx": rnd(-8, 8), "wy": rnd(-8, 8), "vr": rnd(-6, 6), "g": 1300.0})
		_grape_splash(c.x, c.y, 1.6)
		var e0 := Vector2(g.cx + rnd(-0.45, 0.45) * U * 2.0, g.cy - U * 0.95)
		deb.bits(e0.x, e0.y, 8, CR_BODY, 5, 1.2, {"shape": "tri"})
		BB.sq = 1.0
		var v := randi() % 3
		snd("ob_splash%d" % v, {"v": 0.95})
		snd("ob_crate_hit", {"v": 0.45})
		flash = maxf(flash, 0.06)
		if goal.get(BB.gk, 0) > 0:
			goal[BB.gk] -= 1
			goal_changed.emit(goal))

func _grape_splash(x: float, y: float, k: float) -> void:
	var tex: Texture2D = IC["grape%d" % (randi() % 3)]
	var sz: float = U * 4.7 * k
	var flip := 1.0 if randf() < 0.5 else -1.0
	var rot := rnd(-0.5, 0.5)
	fx.append({"k": "obj", "a": 0.0, "l": 0.6, "fn": func(a: float, _dt: float):
		var f := int(a * 30.0)
		if f >= 18:
			return false
		draw_set_transform(Vector2(x, y), rot, Vector2(flip, 1.0))
		draw_texture_rect_region(tex, Rect2(-sz / 2, -sz / 2, sz, sz), Rect2((f % 6) * 260, (f / 6) * 260, 260, 260))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return true})

func _cab_down(BB: Dictionary) -> void:
	var g: Dictionary = BB.geo
	var sc: float = g.sc
	var isb: bool = BB.get("v", "") == "bottles"
	if isb:
		_grape_splash(g.cx, g.cy, 2.0)
		snd("ob_crate", {"v": 1.0})
		snd("bk_thud", {"v": 0.8})
	for r in range(BB.r, BB.r + BB.h):
		for c in range(BB.c, BB.c + BB.w):
			if at2(r, c) != null:
				b[r][c] = null
	var cols: int = BB.w * 2
	var rws: int = BB.h * 2
	for i in cols:
		for j in rws:
			var x0: float = (240.0 * i / cols) if isb else CG.FX + CG.FW * i / cols
			var y0: float = (240.0 * j / rws) if isb else CG.FY - 16 + (CG.FH + 16) * j / rws
			var w: float = (240.0 / cols) if isb else CG.FW / cols + (16.0 if i == cols - 1 else 0.0)
			var h: float = (240.0 / rws) if isb else (CG.FH + 16) / rws
			var P := [Vector2(x0 + rnd(-3, 3), y0 + rnd(-3, 3)), Vector2(x0 + w + rnd(-3, 3), y0 + rnd(-3, 3)), Vector2(x0 + w + rnd(-3, 3), y0 + h + rnd(-3, 3)), Vector2(x0 + rnd(-3, 3), y0 + h + rnd(-3, 3))]
			var pc := _crop(_cab_tex(BB, "base") if isb else IC["cab-base"], P, sc)
			var q := _p2s(BB, pc.cx, pc.cy)
			var dx := i - (cols - 1) / 2.0
			var dy := j - (rws - 1) / 2.0
			fly3d.fly(pc, q.x, q.y, {"s0": 1.1, "vx": dx * rnd(110, 200) + rnd(-40, 40), "vy": -rnd(360, 560) + dy * 60, "vz": rnd(1.2, 1.7), "zmax": rnd(1.1, 1.6), "wx": rnd(-6, 6), "wy": rnd(-6, 6), "vr": rnd(-4, 4)})
	fly3d.impact(g.cx, g.cy, 110, true)
	fly3d.dim = 0.6
	fly3d.spray(g.cx, g.cy, CR_BODY, 28, "s", {"s0": 10.0, "s1": 22.0, "v0": 180.0, "v1": 520.0})
	deb.bits(g.cx, g.cy, 24, CR_BODY, 6, 1.5, {"shape": "tri"})
	flash = maxf(flash, 0.35)
	burst(g.cx, g.cy, ["#FFD24A", "#FFFFFF", "#FF7A1A"], 30, 340)
	snd("thud", {"v": 1.0, "rate": 0.8})
	snd("blast", {"v": 0.35})

class CMGold extends Node2D:
	var g: CMGame
	func _draw() -> void:
		g._gold_static(self, float(g.U))


# ================================================================== bar boosters, more moves, hints (fx.js, b26.js, specials2.js, combos.js)
func more(n: int) -> void:
	moves += n
	over = false
	busy = false
	hl = null
	moves_changed.emit(moves)

func specials() -> Array:
	var a: Array = []
	for r in R:
		for c in C:
			var e = b[r][c]
			if e != null and e.k >= 6:
				a.append({"k": e.k, "r": r, "c": c})
	return a

func cell_at(p: Vector2) -> Array:
	return [int(floor((p.y - OY) / U)), int(floor((p.x - OX) / U))]

const KID := {"rocket": 6, "flowerpot": 7, "chakra": 8, "skyshot": 9, "atom": 10, "bomb": 10, "sparkler": 11, "wala": 12, "rail": 13, "matchbox": 14, "hammer": 17, "seven": 18, "snake": 19}

func place(k: String, r: int, c: int) -> bool:
	var e = at2(r, c)
	if k == "hammer":
		if e == null or e.get("diya", false) or busy or over or moves <= 0:
			return false
		spend()
		hammer2(r, c)
		return true
	if e == null or e.has("ob") or e.get("diya", false) or busy or over or moves <= 0 or not KID.has(k):
		return false
	if e.k >= 0 and e.k < 6:
		e.drop_col = e.k
	e.k = KID[k]
	use(r, c, 0, 0)
	return true

# cracker meter reward: put the special on the tile and fire it
func meter_pop(k: String, r: int, c: int) -> bool:
	var e = at2(r, c)
	if e == null or e.has("ob") or e.get("dead", false) or e.get("diya", false) or not KID.has(k):
		return false
	if e.k >= 0 and e.k < 6:
		e.drop_col = e.k
	e.k = KID[k]
	e.safe = 0.0
	get_tree().create_timer(0.06).timeout.connect(func():
		if is_same(at2(r, c), e):
			use(r, c, 0, 0))
	return true

# b26.js Lakshmi Vedi hammer: drops in, then clears a plus
func hammer2(r: int, c: int) -> void:
	var u = float(U)
	var x = cx(c)
	var y = cy(r)
	snd("swoosh", {"v": 0.5, "rate": 1.3})
	var e = at2(r, c)
	if e != null:
		e.firing = true
	obj(func(t, dt):
		var f = minf(t / 0.24, 1.0)
		spr(17, x, y - (1 - f * f) * u * 3.2, u * 1.25, (1 - f) * -0.7)
		if f >= 1.0:
			if e != null:
				e.firing = false
			snd("thud", {"v": 1.0, "rate": 0.6})
			snd("lakshmi", {"v": 1.0, "rate": 0.88, "at": 0.02})
			snd("atom", {"v": 0.45, "rate": 1.3, "cut": 0.35})
			pop(x, y, "#FFD24A", 1.4)
			ring(x, y, "#FFFFFF", u * 1.8, 8)
			ring(x, y, "#FFD24A", u * 2.4, 6)
			flash = maxf(flash, 0.3)
			var i = 0
			for d in [[0, 0], [1, 0], [-1, 0], [0, 1], [0, -1]]:
				var rr: int = r + d[0]
				var cc: int = c + d[1]
				if at2(rr, cc) != null:
					hit(rr, cc, {"d": 0.05 if i else 0.0, "pw": 1.3})
				i += 1
			return false
		return true, 0.3)

# 17 Dec: the Sparkler (bar and swap): it burns, throws 5 glowing sparks, each lands on a cracker and it blasts there
func sparkler_fork(orr: int, oc: int, dr: int, dc: int) -> void:
	spk_land(orr, oc, dr, dc)

func spk_cells(orr: int, oc: int, dr: int, dc: int) -> Array:
	var sx = 1 if dr != 0 else 0
	var sy = 1 if dc != 0 else 0
	var L: Array = []
	for q in [[1, 0], [2, 0], [3, 0], [3, -1], [3, 1]]:
		var p = [orr + dr * q[0] + sy * q[1], oc + dc * q[0] + sx * q[1], q[0]]
		if p[0] >= 0 and p[0] < R and p[1] >= 0 and p[1] < C:
			L.append(p)
	return L

func spk_dim(amt: float, hold: float) -> void:
	obj(func(t, dt):
		dim = amt * minf(t / 0.12, 1.0) * (1.0 - clampf((t - hold) / 0.25, 0.0, 1.0))
		if t >= hold + 0.25:
			dim = 0.0
			return false
		return true, hold + 0.3)
	at(hold + 0.3, func(): dim = 0.0)

func spk_star_fx(tex: Texture2D, x: float, y: float, sz: float, l: float) -> void:
	obj(func(t, dt):
		var q: float = minf(t / l, 1.0)
		var s: float = sz * (0.6 + 0.4 * sqrt(q))
		draw_texture_rect(tex, Rect2(x - s / 2, y - s / 2, s, s), false, Color(1, 1, 1, 1.0 - q))
		return q < 1.0, l + 0.02)

# 16 Dec E: the sparkler burns, throws 5 glowing sparks; each lands on a cracker, lights it, and it blasts in its own tile
func spk_land(orr: int, oc: int, dr: int, dc: int) -> void:
	var u = float(U)
	var x = cx(oc)
	var y = cy(orr)
	var fw := Vector2(dc, dr)
	var sd := Vector2(-dr, dc)
	var L := spk_cells(orr, oc, dr, dc)
	# near ones first, the middle of the far row last
	L.sort_custom(func(a, b2): return _spk_ord(a, orr, oc) < _spk_ord(b2, orr, oc))
	var glow: Texture2D = load("res://art/fx/flash_gold.png")
	var me = b[orr][oc]
	if me != null:
		me.firing = true
		me.hide = true
	# nothing falls into the path until the last blast: the crackers above wait
	var held: Array = []
	for p in L:
		for r in range(0, p[0]):
			var e0 = at2(r, p[1])
			if e0 != null and not e0.has("ob") and e0.k >= 0 and e0.k < 6 and not e0.get("firing", false):
				e0.firing = true
				held.append(e0)
	var TB := 0.6                       # burns and grows
	var GAP := 0.17                     # between two thrown sparks
	var FLY := 0.36                     # in the air
	var LIT := 0.22                     # lies on the cracker, burning
	var TE: float = TB + maxi(0, L.size() - 1) * GAP + FLY + LIT   # the last blast
	var off: float = TB + L.size() * GAP
	spk_dim(0.32, TE + 0.1)
	snd("sparkler", {"v": 0.9})
	snd("sparkler", {"v": 0.8, "at": 0.8, "rate": 1.1})
	pop(x, y, "#FFC62B", 1.3)
	obj(func(t, dt):
		var g: float = minf(t / TB, 1.0)
		var out: float = clampf((t - off) / 0.22, 0.0, 1.0)
		# a small kick back at every throw
		var kk: float = 0.0
		if t >= TB and t < off:
			kk = 1.0 - fmod(t - TB, GAP) / GAP
		var sz: float = u * (1.35 + 0.65 * g * (2.0 - g)) * (1.0 + 0.1 * kk)
		var mid := Vector2(x, y) - fw * 5.0 * kk
		var tipc: Vector2 = mid + fw * sz * 0.3
		var gs: float = sz * (1.0 + 0.12 * sin(t * 50.0))
		draw_texture_rect(glow, Rect2(tipc - Vector2(gs, gs) / 2, Vector2(gs, gs)), false, Color(1, 1, 1, (0.5 + 0.5 * g) * (1.0 - out)))
		spr(11, mid.x, mid.y, sz, atan2(dc, -dr) + sin(t * 75.0) * 0.05 * g, 1.0, 1.0 - out)
		if out <= 0.0:
			for k in (2 if lite else 5):
				var a = atan2(dr, dc) + rnd(-1.1, 1.1)
				var v = rnd(90, 230)
				var tp: Vector2 = mid + fw * sz * 0.3 + sd * sz * 0.2 * (k % 3 - 1)
				fx.append({"k": "spark", "x": tp.x, "y": tp.y, "vx": cos(a) * v, "vy": sin(a) * v, "col": Color(["#FFFFFF", "#FFD24A", "#FF9A2A"][randi() % 3]), "a": 0.0, "l": rnd(0.18, 0.36), "g": 300.0, "w": 2.0})
		return out < 1.0, off + 0.25)
	for i in L.size():
		var p: Array = L[i]
		var last: bool = i == L.size() - 1
		var to := Vector2(cx(p[1]), cy(p[0]))
		var t0: float = TB + i * GAP
		at(t0, func():
			snd("swoosh", {"v": 0.4, "rate": 1.5})
			_spk_throw(glow, Vector2(x, y) + fw * u * 0.55, to, FLY, (1.0 if i % 2 == 0 else -1.0)))
		# it lands: the cracker jumps and glows, sparks splash up from the tile
		at(t0 + FLY, func():
			snd("sparkler", {"v": 0.5, "rate": 1.6, "cut": 0.16, "off": 0.3})
			var e = at2(p[0], p[1])
			if e != null and not e.has("ob"):
				e.shakeT = LIT + 0.05
			obj(func(t, dt):
				var q: float = minf(t / LIT, 1.0)
				var s: float = u * (0.9 + 0.7 * q)
				draw_texture_rect(glow, Rect2(to.x - s, to.y - s, s * 2, s * 2), false, Color(1, 1, 1, 0.95))
				draw_circle(to, u * (0.1 + 0.06 * sin(t * 90.0)), Color(1, 1, 0.92))
				return q < 1.0, LIT + 0.02)
			for k in (5 if lite else 12):
				var a := rnd(-PI * 0.92, -PI * 0.08)
				var v := rnd(70, 210)
				fx.append({"k": "spark", "x": to.x, "y": to.y, "vx": cos(a) * v, "vy": sin(a) * v, "col": Color("#FFF2B0" if k % 2 else "#FFB02A"), "a": 0.0, "l": rnd(0.2, 0.38), "g": 700.0, "w": 2.0}))
		# and it blasts, in its own tile
		at(t0 + FLY + LIT, func():
			if last:
				for e1 in held:
					e1.firing = false
				snd("atom", {"v": 1.0})
				snd("blast", {"v": 0.6, "at": 0.02})
				buzz.emit(41, 1.0)
				flash = maxf(flash, 0.3)
				ring(to.x, to.y, "#FFFFFF", u * 2.6, 11)
				for r in range(p[0] - 2, p[0] + 3):
					for c in range(p[1] - 2, p[1] + 3):
						var e = at2(r, c)
						if e != null and not e.get("dead", false) and not e.get("firing", false):
							e.shakeT = 0.3
			else:
				snd("lakshmi", {"v": 1.0, "rate": 0.95 + i * 0.06})
				snd("atom", {"v": 0.35, "rate": 1.35, "cut": 0.35})
				buzz.emit(13, 0.6)
			ring(to.x, to.y, "#FFB43A", u * (2.0 if last else 1.3), 8)
			spk_star_fx(glow, to.x, to.y, u * (4.6 if last else 3.2), 0.28)
			hit(p[0], p[1], {"d": 0.0, "pw": 1.6 if last else 1.35, "src": to}))
	if L.is_empty():
		at(TB, func(): pop(x, y, "#FFC62B", 1.6))
	at(TE + 0.08, func(): if is_same(b[orr][oc], me): b[orr][oc] = null)
	finish(TE + 0.5)

func _spk_ord(p: Array, orr: int, oc: int) -> int:
	if p[2] < 3:
		return p[2]
	return 5 if (p[0] == orr or p[1] == oc) else (3 if p[0] + p[1] < orr + oc - 3 else 4)

# a glowing spark thrown in an arc: it rises off the board (bigger, with a soft shadow on the tiles), then comes down
func _spk_throw(glow: Texture2D, from: Vector2, to: Vector2, fly: float, side: float) -> void:
	var u = float(U)
	var tr: Array = []
	var d := (to - from)
	var nrm: Vector2 = Vector2(-d.y, d.x).normalized() * side * u * 0.55
	obj(func(t, dt):
		var q: float = minf(t / fly, 1.0)
		var h: float = 4.0 * q * (1.0 - q)
		var gp: Vector2 = from.lerp(to, q) + nrm * h
		var ap: Vector2 = gp - Vector2(0, h * u * 0.75)
		draw_circle(gp + Vector2(0, 4), u * 0.16, Color(0.1, 0.05, 0.2, 0.3 * h))
		tr.append(ap)
		if tr.size() > 12:
			tr.pop_front()
		for i in range(1, tr.size()):
			var f: float = float(i) / tr.size()
			draw_line(tr[i - 1], tr[i], Color(1.0, 0.55, 0.1, 0.45 * f), 20.0 * f, true)
			draw_line(tr[i - 1], tr[i], Color(1.0, 0.82, 0.3, 0.95 * f), 9.0 * f, true)
		var s: float = u * (0.95 + 0.45 * h)
		draw_texture_rect(glow, Rect2(ap.x - s, ap.y - s, s * 2, s * 2), false)
		draw_circle(ap, u * (0.15 + 0.07 * h), Color(1, 1, 0.94))
		if not lite:
			fx.append({"k": "spark", "x": ap.x, "y": ap.y, "vx": rnd(-60, 60), "vy": rnd(-40, 60), "col": Color("#FFD24A"), "a": 0.0, "l": rnd(0.18, 0.32), "g": 300.0, "w": 1.8})
		return q < 1.0, fly + 0.02)

# combos.js cSpin: a chakra spins up and blasts a square around it
func c_spin(r: int, c: int, rad: int, o: Dictionary = {}) -> float:
	var u = float(U)
	var x = cx(c)
	var y = cy(r)
	var S: float = o.get("S", 0.42)
	var grow: float = o.get("grow", 0.0)
	var st = {"rot": 0.0, "blown": false}
	at(o.get("d", 0.0), func():
		obj(func(q, dt):
			var spin = minf(q / S, 1.0)
			st.rot += (2 + spin * 34) * dt
			var sz = u * (1.05 + spin * (0.35 + grow))
			var z = spin * 10
			var al = maxf(0.0, 1 - (q - S) / 0.18) if q > S else 1.0
			spr(8, x, y - z, sz, st.rot, 1.0, al)
			if q < S:
				for k in 3:
					var a: float = st.rot + k * 2.09
					fx.append({"k": "spark", "x": x + cos(a) * sz * 0.45, "y": y - z + sin(a) * sz * 0.45, "vx": -sin(a) * rnd(120, 300), "vy": cos(a) * rnd(120, 300), "col": Color("#FF2FA8" if k == 1 else "#FFC62B"), "a": 0.0, "l": rnd(0.2, 0.4)})
			if q >= S and not st.blown:
				st.blown = true
				ring(x, y, "#FF2FA8", u * (rad + 1) * 1.2, 9)
				if rad >= 2:
					flash = maxf(flash, 0.45)
					stop = 0.05
					spark(x, y, 50, ["#FF2FA8", "#FFC62B", "#FFFFFF"], 560)
				for a2 in range(-rad, rad + 1):
					for b2 in range(-rad, rad + 1):
						var dd = maxi(absi(a2), absi(b2))
						hit(r + a2, c + b2, {"d": dd * 0.06 + rnd(0, 0.03), "pw": 1.15 + rad * 0.12, "dx": b2 * 70.0, "dy": a2 * 70.0})
			return q < S + 0.2, S + 0.25))
	return S

# combos.js cFire: the end sweep fires a special where it stands, without a move
func c_fire(r: int, c: int, e: Dictionary) -> void:
	var k: int = e.k
	b[r][c] = null
	e.queued = false
	pop(cx(c), cy(r), "#FFC62B", 1.0)
	if k == 6:
		snd("rocket", {"v": 0.5, "rate": rnd(0.95, 1.12)})
		c_fly(r, c, "U")
	elif k == 15:
		snd("rocket", {"v": 0.5, "rate": rnd(0.95, 1.12)})
		c_fly(r, c, "R")
	elif k == 16:
		snd("rocket", {"v": 0.5, "rate": rnd(0.95, 1.12)})
		c_fly(r, c, "L")
	elif k == 8:
		snd("chakra", {"v": 0.55, "cut": 0.8, "rate": rnd(1, 1.15)})
		c_spin(r, c, 1, {"S": 0.22})
	elif k == 7:
		snd("flowerpot", {"v": 0.5, "cut": 0.8})
		c_fountain(r, c, 0.4)
		c_pot(r, c, 5, {})

# fx.js hintMove / showHint
# 23 Nov: hint_move(true) = player hint: a plain 3-in-a-row first (squares and special-makers only if none)
func hint_move(plain: bool = false):
	for r in R:
		for c in C:
			var e = b[r][c]
			if e != null and e.k >= 6:
				return {"r": r, "c": c, "tap": 1}
	if lv.get("combo") != null and moves == lv.moves:
		var cb = lv.combo
		var e2 = at2(cb.r, cb.c)
		if e2 != null and e2.k >= 6:
			return cb
	if teach != null:
		return {"r": teach[0], "c": teach[1], "dr": teach[2], "dc": teach[3]}
	var spm = [] if plain else spmoves()
	if not spm.is_empty():
		var z = spm[randi() % spm.size()]
		return {"r": z.r, "c": z.c, "dr": z.dr, "dc": z.dc}
	if plain:
		var pl = _plain_move()
		if pl != null:
			return pl
		spm = spmoves()
		if not spm.is_empty():
			var z2 = spm[randi() % spm.size()]
			return {"r": z2.r, "c": z2.c, "dr": z2.dr, "dc": z2.dc}
	var best = null
	var bs = 0
	for r in R:
		for c in C:
			for d in [[0, 1], [1, 0]]:
				var e = at2(r, c)
				var f = at2(r + d[0], c + d[1])
				if e == null or f == null or stuck(e) or stuck(f):
					continue
				var t: int = e.k
				e.k = f.k
				f.k = t
				var sc = 0
				for q in find():
					sc += q.cells.size() * (2 if goal.get(str(q.k), 0) > 0 else 1)
					for p in q.cells:
						for z in [[1, 0], [-1, 0], [0, 1], [0, -1]]:
							var y = at2(p[0] + z[0], p[1] + z[1])
							if y != null and y.has("ob"):
								sc += 3
							if fl.has("%d,%d" % [p[0] + z[0], p[1] + z[1]]):
								sc += 2
				f.k = e.k
				e.k = t
				if sc > bs:
					bs = sc
					best = {"r": r, "c": c, "dr": d[0], "dc": d[1]}
	return best

# 10 Dec: two specials side by side (for the one-time combo hand); null if none
func special_pair():
	for r in R:
		for c in C:
			var e = at2(r, c)
			if e == null or stuck(e) or e.k < 6:
				continue
			for d in [[0, 1], [1, 0]]:
				var f = at2(r + d[0], c + d[1])
				if f != null and not stuck(f) and f.k >= 6:
					return {"r": r, "c": c, "dr": d[0], "dc": d[1]}
	return null

# a swap that makes only a plain line of 3 (no square, no special)
func _plain_move():
	var out: Array = []
	for r in R:
		for c in C:
			for d in [[0, 1], [1, 0]]:
				var e = at2(r, c)
				var f = at2(r + d[0], c + d[1])
				if e == null or f == null or stuck(e) or stuck(f) or e.k < 0 or f.k < 0 or e.k >= 6 or f.k >= 6 or e.k == f.k:
					continue
				var t: int = e.k
				e.k = f.k
				f.k = t
				var ms := find()
				var ok := not ms.is_empty()
				for m in ms:
					if m.sq or m.h >= 4 or m.v >= 4 or (m.h >= 3 and m.v >= 3):
						ok = false
				f.k = e.k
				e.k = t
				if ok:
					out.append({"r": r, "c": c, "dr": d[0], "dc": d[1]})
	return null if out.is_empty() else out[randi() % out.size()]

# every tile of the match the swap makes (the 2 swapped tiles included)
func match_cells(h: Dictionary) -> Array:
	var e = at2(h.r, h.c)
	var f = at2(h.r + h.dr, h.c + h.dc)
	var out: Array = [[h.r, h.c], [h.r + h.dr, h.c + h.dc]]
	if e == null or f == null:
		return out
	var t: int = e.k
	e.k = f.k
	f.k = t
	for m in find():
		var mine := false
		for p in m.cells:
			if (p[0] == h.r and p[1] == h.c) or (p[0] == h.r + h.dr and p[1] == h.c + h.dc):
				mine = true
		if mine:
			for p in m.cells:
				if not ((p[0] == h.r and p[1] == h.c) or (p[0] == h.r + h.dr and p[1] == h.c + h.dc)):
					out.append(p)
	f.k = e.k
	e.k = t
	return out

func show_hint() -> void:
	if hl != null or busy or over:
		return
	var h = hint_move(true)
	if h == null:
		return
	if h.has("tap"):
		hl = [[h.r, h.c]]
		return
	if at2(h.r, h.c) == null or at2(h.r + h.dr, h.c + h.dc) == null:
		return
	hl = match_cells(h)

func _draw_hl(u: float) -> void:
	if hl == null:
		return
	var q = 0.5 + 0.5 * sin(clock * 7)
	for p in hl:
		var x = OX + p[1] * u + 2 - q * 2
		var y = OY + p[0] * u + 2 - q * 2
		var w = u - 4 + q * 4
		stroke_rr(x - 2, y - 2, w + 4, w + 4, 13, Color(1, 46 / 255.0, 126 / 255.0, 0.35), 3 + 3 * q + 6)
		stroke_rr(x, y, w, w, 11, Color.WHITE, 3 + 3 * q)

# ================================================================== 18 Nov: the specials that only did a plain swap in Godot
# (ports of the web game: fx.js dPot / skyshot / wala / dRail, fx26.js seven, specials2.js snake, combos.js pot + sky)
func _star_pts(x: float, y: float, r: float) -> PackedVector2Array:
	var P := PackedVector2Array()
	for i in 10:
		var a := -1.57 + i * 0.628
		var q := r * 0.45 if i % 2 else r
		P.append(Vector2(x + cos(a) * q, y + sin(a) * q))
	return P

func c_star(x: float, y: float, col: Color, sz: float) -> void:
	draw_colored_polygon(_star_pts(x, y, sz), col)
	draw_colored_polygon(_star_pts(x, y, sz * 0.45), Color.WHITE)

# Flowerpot: a fountain of sparks, then 7 fireballs arc onto tiles ahead (goal tiles first)
func d_pot(r: int, c: int, dr: int, dc: int) -> void:
	snd("flowerpot", {"v": 0.9})
	var x := cx(c)
	var y := cy(r)
	var u := float(U)
	var e = b[r][c]
	if e != null:
		e.shakeT = 0.2
	var A: Array = []
	for a in R:
		for bb in C:
			if (a != r or bb != c) and (a - r) * dr + (bb - c) * dc >= 0 and at2(a, bb) != null:
				A.append([a, bb])
	A = gpick(A)
	var T7: Array = A.slice(0, 7)
	obj(func(t, dt):
		if t < 1.2:
			for i in 6:
				fx.append({"k": "spark", "x": x + rnd(-5, 5), "y": y - u * 0.42, "vx": rnd(-85, 85) + dc * 170, "vy": rnd(-640, -340) + dr * 170, "col": Color("#FFC62B" if i % 3 else "#FFFFFF"), "a": 0.0, "l": rnd(0.5, 0.85), "g": 900.0})
		return t < 1.25, 1.3)
	for i in T7.size():
		var q: Array = T7[i]
		var tx := cx(q[1])
		var ty := cy(q[0])
		at(0.5 + i * 0.1, func(): _fireball_arc(x, y - u * 0.5, tx, ty, 120.0, q))
	at(1.45, func(): hit(r, c, {"d": 0.0, "pw": 1.2}))
	finish(1.75)

func _fireball_arc(sx: float, sy: float, tx: float, ty: float, h: float, q: Array) -> void:
	obj(func(t, dt):
		var k := minf(t / 0.42, 1.0)
		var hh := sin(k * PI)
		var px := sx + (tx - sx) * k
		var py := sy + (ty - sy) * k - hh * h
		var rad := 8.0 + hh * 10.0
		draw_circle(Vector2(px, py), rad, Color("#FFB800"))
		draw_circle(Vector2(px, py), rad * 0.5, Color.WHITE)
		fx.append({"k": "spark", "x": px, "y": py, "vx": rnd(-40, 40), "vy": rnd(-20, 60), "col": Color("#FFD24A"), "a": 0.0, "l": 0.3})
		if k >= 1.0:
			hit(q[0], q[1], {"d": 0.0, "pw": 1.2})
			return false
		return true, 0.5)

# Sky Shot (25 Nov, clearer): the tube recoils, the shell climbs with a short spark trail but STAYS over the board,
# bursts ~2 rows from the top (gold flash + ring); for a split second a small ring marks each of the 12 target tiles
# (goal tiles gold), then 12 stars with short gold trails fall onto them one after another (~0.6 s), each pops its
# tile with a small spark. Only ready-made pictures move (art/fx: rings, star with its trail, flash), like the tiles.
var SKYFX := {}
func _skyfx() -> void:
	if SKYFX.is_empty():
		SKYFX = {"rg": load("res://art/fx/ring_gold.png"), "rw": load("res://art/fx/ring_white.png"),
			"st": load("res://art/fx/star_trail.png"), "fl": load("res://art/fx/flash_gold.png")}

func skyshot(r: int, c: int, col: int, dr: int, dc: int, own := true) -> void:
	if own:
		snd("skyshot", {"v": 0.85, "cut": 2.6})
	_skyfx()
	var x := cx(c)
	var y := cy(r)
	var u := float(U)
	var by := OY + u * 2.0
	var e = b[r][c] if own else null
	if e != null:
		e.shakeT = 0.35
	# recoil: the tube's own shake pulse (shakeT) before the shell leaves
	at(0.22, func():
		if own:
			b[r][c] = null
		ring(x, y, "#FFFFFF", 60, 6)
		obj(func(t, dt):
			var k := minf(t / 0.42, 1.0)
			var ee := 1.0 - (1.0 - k) * (1.0 - k)
			var py := y + (by - y) * ee
			spr(9, x, py, u * (1.1 - 0.35 * ee))
			if int(t * 60.0) % 2 == 0:
				fx.append({"k": "spark", "x": x + rnd(-4, 4), "y": py + u * 0.4, "vx": rnd(-30, 30), "vy": rnd(60, 160), "col": Color("#FFD24A"), "a": 0.0, "l": 0.22})
			return k < 1.0, 0.44))
	at(0.66, func():
		var cc0: String = COL[col] if col >= 0 and col < 6 else "#FFC62B"
		ring(x, by, "#FFD24A", 120, 8)
		burst(x, by, ["#FFD24A", "#FFFFFF", cc0], 24, 260)
		flash = maxf(flash, 0.18)
		obj(func(t, dt):
			var k := minf(t / 0.35, 1.0)
			var sz := u * (1.2 + 2.6 * k)
			draw_texture_rect(SKYFX.fl, Rect2(x - sz / 2, by - sz / 2, sz, sz), false, Color(1, 1, 1, 1.0 - k))
			return k < 1.0, 0.36)
		var L: Array = []
		for rr in R:
			for cc in C:
				var q = at2(rr, cc)
				if q != null and not q.get("dead", false) and (rr != r or cc != c) and ((dr == 0 and dc == 0) or (rr - r) * dr + (cc - c) * dc >= 0):
					L.append([rr, cc])
		L = gpick(L).slice(0, 12)
		var gold := {}
		for p in L:
			var q = b[p[0]][p[1]]
			if q != null and (q.has("ob") or fl.has("%d,%d" % [p[0], p[1]]) or goal.get(str(q.k), 0) > 0):
				gold[str(p)] = 1
		# the 12 target rings, shown together for a moment, each fades when its star lands
		var land := 0.14 + 11 * 0.05 + 0.3
		obj(func(t, dt):
			var a := minf(1.0, t / 0.12)
			for n in L.size():
				var p: Array = L[n]
				var tl := 0.14 + n * 0.05 + 0.3
				if t > tl:
					continue
				var pulse := 1.0 + 0.08 * sin(t * 18.0 + n)
				var sz := u * 0.92 * pulse
				var tex: Texture2D = SKYFX.rg if gold.has(str(p)) else SKYFX.rw
				draw_texture_rect(tex, Rect2(cx(p[1]) - sz / 2, cy(p[0]) - sz / 2, sz, sz), false, Color(1, 1, 1, a))
			return t < land, land + 0.05)
		for n in L.size():
			var p: Array = L[n]
			var tx := cx(p[1])
			var ty := cy(p[0])
			var sx := x + rnd(-u * 0.6, u * 0.6)
			at(0.14 + n * 0.05, func():
				obj(func(t, dt):
					var k := minf(t / 0.3, 1.0)
					var px := sx + (tx - sx) * k
					var py := by + (ty - by) * k * k
					var ang := atan2(tx - sx, (ty - by) * 2.0 * k + 0.001)
					var sw := u * 0.5
					var sh := sw * 2.5
					draw_set_transform(Vector2(px, py), -ang, Vector2.ONE)
					draw_texture_rect(SKYFX.st, Rect2(-sw / 2, -sh * 0.8, sw, sh), false)
					draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
					if k >= 1.0:
						spark(tx, ty, 4, ["#FFD24A", "#FFFFFF"], 150)
						if n % 3 == 0:
							snd("pop", {"v": 0.4, "rate": rnd(1.0, 1.3)})
						hit(p[0], p[1], {"d": 0.0, "pw": 1.1})
						return false
					return true, 0.32))
		finish(0.14 + L.size() * 0.05 + 0.75))

# 1000-Wala: a chain of 15 pops hopping from tile to tile
# 1000-Wala (23 Nov, new look): a red cracker string is laid along a path through 15 tiles, then a fast chain of
# ~28 bangs runs down it (flash, sparks, smoke puff, a small shake on the tile it passes), with the crackle, ~1.7 s.
# Same 15 tiles as before, so levels play the same.
func wala(r: int, c: int, dr: int, dc: int) -> void:
	var x := cx(c)
	var y := cy(r)
	var e = b[r][c]
	if e != null:
		e.shakeT = 0.2
	var L: Array = []
	for a in R:
		for bb in C:
			if not (a == r and bb == c) and ((dr == 0 and dc == 0) or (a - r) * dr + (bb - c) * dc >= 0) and at2(a, bb) != null:
				L.append([a, bb])
	L.shuffle()
	L = L.slice(0, 15)
	# order the tiles into a path: always the nearest next tile
	var path: Array = []
	var cr := [r, c]
	while not L.is_empty():
		var bi := 0
		var bd := 1e9
		for n in L.size():
			var d: float = absf(L[n][0] - cr[0]) + absf(L[n][1] - cr[1])
			if d < bd:
				bd = d
				bi = n
		cr = L[bi]
		path.append(cr)
		L.remove_at(bi)
	var pts: Array = [Vector2(x, y)]
	for p in path:
		pts.append(Vector2(cx(p[1]), cy(p[0])))
	var seg: Array = [0.0]
	for n in range(1, pts.size()):
		seg.append(seg[n - 1] + (pts[n] as Vector2).distance_to(pts[n - 1]))
	var tot: float = maxf(1.0, seg[seg.size() - 1])
	var at_d := func(d: float) -> Vector2:
		for n in range(1, pts.size()):
			if d <= seg[n]:
				var k: float = (d - seg[n - 1]) / maxf(1.0, seg[n] - seg[n - 1])
				return (pts[n - 1] as Vector2).lerp(pts[n], k)
		return pts[pts.size() - 1]
	var LAY := 0.4
	var RUN := 1.3
	var st := {"burnt": 0.0}
	at(0.18, func():
		b[r][c] = null
		ring(x, y, "#E8123C", 70, 7)
		snd("wala", {"v": 0.8}))
	# 27 Nov: no string line any more - a small red cracker (the board's own red piece picture) appears on each
	# tile of the path as it is laid; each one is gone once the bangs pass it
	var WSZ := U * 0.5
	obj(func(t, dt):
		var lay: float = clampf((t - 0.18) / LAY, 0.0, 1.0) * tot
		var burn: float = st.burnt
		for n in range(1, pts.size()):
			var dn: float = seg[n]
			if dn <= burn or dn > lay:
				continue
			var pp: Vector2 = pts[n]
			var tilt := 0.35 if n % 2 else -0.35
			draw_set_transform(pp, tilt, Vector2.ONE)
			draw_texture_rect(T[0], Rect2(-WSZ / 2, -WSZ / 2, WSZ, WSZ), false)
		draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
		return t < 0.18 + LAY + RUN + 0.1, 0.18 + LAY + RUN + 0.2)
	# the chain of bangs
	var NB := 28
	var hit_at: Array = []
	for p in range(1, pts.size()):
		hit_at.append(seg[p])
	var hi := {"n": 0}
	for q in NB:
		var dd: float = tot * (q + 1) / NB
		at(0.18 + LAY + RUN * (q + 1) / NB, func():
			st.burnt = dd
			var pp: Vector2 = at_d.call(dd)
			pop(pp.x + rnd(-5, 5), pp.y + rnd(-5, 5), "#FF4B6E", 0.45)
			spark(pp.x, pp.y, 5, "#FFD24A", 260.0, 80.0)
			puff(pp.x, pp.y - 4, "#E9E2D8", 9.0)
			flash = maxf(flash, 0.06)
			if q % 4 == 0:
				snd("z_crackle", {"v": 0.35, "rate": rnd(0.9, 1.2)})
			# the tiles the bangs have reached
			while int(hi.n) < hit_at.size() and float(hit_at[int(hi.n)]) <= dd + 0.5:
				var p: Array = path[int(hi.n)]
				var t0 = at2(p[0], p[1])
				if t0 != null:
					t0.shakeT = 0.15
				hit(p[0], p[1], {"d": 0.0})
				hi.n = int(hi.n) + 1)
	finish(0.18 + LAY + RUN + 0.6)

# Rail Cracker: races along its row (or column), turns at the end and comes back on the next one
func d_rail(r: int, c: int, dr: int, dc: int) -> void:
	snd("rail", {"v": 0.9})
	var e = b[r][c]
	if e != null:
		e.shakeT = 0.16
	var sd := (1 if r < R - 1 else -1) if dc != 0 else (1 if c < C - 1 else -1)
	var pr := sd if dc != 0 else 0
	var pc := sd if dr != 0 else 0
	var er := R - 1 if dr > 0 else (0 if dr < 0 else r)
	var ec := C - 1 if dc > 0 else (0 if dc < 0 else c)
	var fr := 0 if dr > 0 else (R - 1 if dr < 0 else r + pr)
	var fc := 0 if dc > 0 else (C - 1 if dc < 0 else c + pc)
	var PT: Array = []
	for q in [[r, c], [er, ec], [er + pr, ec + pc], [fr, fc]]:
		PT.append(Vector2(cx(q[1]), cy(q[0])))
	var Ls: Array = []
	var tot := 0.0
	for n in 3:
		var d: float = absf(PT[n + 1].x - PT[n].x) + absf(PT[n + 1].y - PT[n].y)
		Ls.append(d)
		tot += d
	var sp := 520.0
	var dur := tot / sp
	var rot := 1.5708 if dr != 0 else 0.0
	var u := float(U)
	at(0.18, func():
		b[r][c] = null
		obj(func(t, dt):
			var w := minf(t * sp, tot - 0.01)
			var n := 0
			while w > Ls[n] and n < 2:
				w -= Ls[n]
				n += 1
			var k: float = w / Ls[n] if Ls[n] > 0 else 1.0
			var p: Vector2 = PT[n].lerp(PT[n + 1], k)
			var vx := signf(PT[n + 1].x - PT[n].x)
			var vy := signf(PT[n + 1].y - PT[n].y)
			spr(13, p.x, p.y - 6, u * 1.3, rot)
			for kk in 4:
				fx.append({"k": "spark", "x": p.x - vx * 30, "y": p.y - vy * 30, "vx": -vx * rnd(120, 380) + rnd(-60, 60), "vy": -vy * rnd(120, 380) + rnd(-60, 60), "col": Color("#FFC62B" if kk % 2 else "#E8123C"), "a": 0.0, "l": 0.3})
			puff(p.x - vx * 36, p.y - vy * 36, "#FFFFFF", rnd(6, 11))
			var rr := roundi((p.y - OY - u / 2) / u)
			var cc := roundi((p.x - OX - u / 2) / u)
			if rr >= 0 and rr < R and cc >= 0 and cc < C and b[rr][cc] != null and not b[rr][cc].get("dead", false):
				hit(rr, cc, {"d": 0.0, "dx": vx * 190.0, "dy": vy * 190.0})
			return t < dur + 0.02, dur + 0.05))
	finish(dur + 0.8)

# Seven Shot: 7 shots go up, then 7 comets come down, 3 on goal tiles, each clears a plus
func seven(r: int, c: int) -> void:
	var u := float(U)
	var x := cx(c)
	var y := cy(r)
	var e = b[r][c]
	if e != null:
		e.firing = true
	snd("swoosh", {"v": 0.3, "rate": 1.5})
	obj(func(t, dt):
		var q := minf(t / 1.6, 1.0)
		spr(18, x + (sin(t * 60.0) * 1.5 if q < 0.9 else 0.0), y, u * 1.25 * (1.0 + sin(t * 40.0) * 0.03 * (1.0 - q)))
		return t < 1.6, 1.62)
	var cols := ["#FFD24A", "#7CF0FF", "#FF6BD6"]
	# 25 Nov: the shells stay INSIDE the board: they rise to the top rows, hang there with a spark (you can see all
	# 7 waiting), then fall from there onto their targets (was: off the top of the screen and back)
	var top_y := OY + u * 0.7
	var hang: Array = []
	for i in 7:
		hang.append(Vector2(clampf(x + rnd(-u * 2.6, u * 2.6), OX + u * 0.5, OX + C * u - u * 0.5), top_y + rnd(-u * 0.25, u * 0.35)))
	for i in 7:
		var col := Color(cols[i % 3])
		var hp: Vector2 = hang[i]
		var t_up := 0.15 + i * 0.1
		var t_down := 1.15 + i * 0.13
		at(t_up, func():
			snd("rocket", {"off": 0.05, "v": 0.35, "rate": 1.3 + i * 0.04, "cut": 0.25})
			puff(x, y - u * 0.55, "#FFFFFF", 8)
			obj(func(t, dt):
				var f := minf(t / 0.4, 1.0)
				var e3 := 1.0 - (1.0 - f) * (1.0 - f)
				var px: float = x + (hp.x - x) * e3
				var py: float = (y - u * 0.55) + (hp.y - (y - u * 0.55)) * e3
				if f < 1.0:
					fx.append({"k": "spark", "x": px, "y": py, "vx": rnd(-20, 20), "vy": rnd(30, 80), "col": col if i % 2 else Color.WHITE, "a": 0.0, "l": 0.3})
				var pulse := 1.0 + (0.25 * sin(t * 30.0) if f >= 1.0 else 0.0)
				draw_circle(Vector2(px, py), u * 0.3 * pulse, Color(col, 0.35))
				draw_circle(Vector2(px, py), u * 0.14, col)
				return t < t_down - t_up, t_down - t_up + 0.02))
	var all: Array = c_cells([[r, c]])
	var goals: Array = all.slice(0, 3)
	var rest: Array = []
	for q in all:
		if q in goals:
			continue
		if rest.size() < 4:
			var ok := true
			for z in goals + rest:
				if Vector2(z[0] - q[0], z[1] - q[1]).length() <= 2.2:
					ok = false
					break
			if ok:
				rest.append(q)
	var T7: Array = goals + rest
	T7.shuffle()
	for i in T7.size():
		var p: Array = T7[i]
		var hp2: Vector2 = hang[i % 7]
		at(1.15 + i * 0.13, func():
			var x1 := cx(p[1])
			var y1 := cy(p[0])
			var x0 := hp2.x
			var colr := Color("#FFE58A") if p in goals else Color("#9FE8FF")
			snd("swoosh", {"v": 0.25, "rate": 1.2})
			obj(func(t, dt):
				var f := minf(t / 0.55, 1.0)
				var e2 := f * f
				var px := x0 + (x1 - x0) * e2
				var py := hp2.y + (y1 - hp2.y) * e2
				var tl := minf(u * 2.4, py - hp2.y + u * 0.2)
				draw_polyline_colors(PackedVector2Array([Vector2(px - (x1 - x0) * 0.3 * tl / (u * 2.4), py - tl), Vector2(px, py)]), PackedColorArray([Color(1, 0.94, 0.7, 0), colr]), u * 0.3, true)
				draw_circle(Vector2(px, py), u * 0.45, Color(colr, 0.45))
				draw_circle(Vector2(px, py), u * 0.25, Color.WHITE)
				if f >= 1.0:
					ring(x1, y1, colr.to_html(), u * 1.4, 6)
					spark2(x1, y1, 16, [colr.to_html(), "#FFFFFF", "#FFD24A"], 220)
					snd("lakshmi", {"v": 0.65, "rate": 1.05 + randf() * 0.2, "cut": 0.45})
					for d in [[0, 0], [1, 0], [-1, 0], [0, 1], [0, -1]]:
						var rr: int = p[0] + d[0]
						var c3: int = p[1] + d[1]
						if at2(rr, c3) != null:
							hit(rr, c3, {"d": 0.04 if (d[0] != 0 or d[1] != 0) else 0.0, "pw": 1.2})
					return false
				return true, 0.6))
	at(1.6, func():
		var m = b[r][c]
		if m != null and is_same(m, e):
			b[r][c] = null
			pop(x, y, "#FFD24A", 1.2))
	finish(1.15 + T7.size() * 0.13 + 0.8)

# Snake Tablet: the ash snake grows and coils around the drop tile, eating 10 tiles
func snake(r: int, c: int) -> void:
	var u := float(U)
	var path: Array = [[r, c]]
	var cr := r
	var cc := c
	var D := [[0, 1], [1, 0], [0, -1], [-1, 0]]
	var di := 0
	var ln := 1
	var guard := 0
	snd("paper", {"v": 0.5, "rate": 0.7})
	while path.size() < 11 and guard < 60:
		guard += 1
		for rep in 2:
			if path.size() >= 11:
				break
			for k in ln:
				if path.size() >= 11:
					break
				cr += D[di][0]
				cc += D[di][1]
				if cr >= 0 and cr < R and cc >= 0 and cc < C:
					path.append([cr, cc])
			di = (di + 1) % 4
		ln += 1
	var spd := 6.0
	var dur := (path.size() - 1) / spd
	var pts: Array = []
	for p in path:
		pts.append(Vector2(cx(p[1]), cy(p[0])))
	b[r][c] = null
	for i in range(1, path.size()):
		var p: Array = path[i]
		at(0.15 + i / spd, func():
			hit(p[0], p[1], {"d": 0.0, "pw": 0.9})
			snd("lakshmi", {"v": 0.35, "rate": 1.3 + randf() * 0.2, "cut": 0.35}))
	obj(func(t, dt):
		var tt: float = t - 0.15
		if tt < 0:
			spr(19, pts[0].x, pts[0].y, u, 0.0)
			return true
		var head := minf(tt * spd, pts.size() - 1)
		var fade := minf((tt - dur) / 0.55, 1.0) if tt > dur else 0.0
		var P := PackedVector2Array()
		var i := 0.0
		while i <= head:
			var a := int(floor(i))
			var bb := mini(a + 1, pts.size() - 1)
			var q := i - a
			var wob := sin(i * 6.28) * u * 0.06
			var d: Vector2 = pts[bb] - pts[a]
			var L := maxf(d.length(), 1.0)
			P.append(pts[a] + d * q + Vector2(-d.y, d.x) / L * wob)
			i += 0.08
		if P.size() > 1:
			var al := 1.0 - fade
			draw_polyline(P, Color(0.106, 0.09, 0.125, al), u * 0.36, true)
			draw_polyline(P, Color(0.227, 0.204, 0.251, al), u * 0.26, true)
			draw_polyline(P, Color(0.43, 0.4, 0.46, al), u * 0.08, true)
			var hp: Vector2 = P[P.size() - 1]
			draw_circle(hp, u * 0.22, Color(0.106, 0.09, 0.125, al))
			draw_circle(hp, u * 0.08, Color(1, 0.54, 0.1, al))
			if randf() < 0.4:
				var z: Vector2 = P[randi() % P.size()]
				fx.append({"k": "spark", "x": z.x, "y": z.y, "vx": rnd(-20, 20), "vy": rnd(-60, -20), "col": Color("#8A8494"), "a": 0.0, "l": 0.5})
		return tt < dur + 0.55, 0.15 + dur + 0.6)
	finish(0.15 + dur + 0.75)

# ---- combos with the Flowerpot and the Sky Shot (combos.js)
func c_fountain(r: int, c: int, dur: float) -> void:
	var u := float(U)
	var x := cx(c)
	var y := cy(r)
	obj(func(t, dt):
		var sh := rnd(-1.5, 1.5) if t < dur else 0.0
		var al := maxf(0.0, 1.0 - (t - dur) / 0.2) if t > dur else 1.0
		spr(7, x + sh, y, u * 1.15, 0.0, 1.0, al)
		if t < dur:
			for i in 6:
				fx.append({"k": "spark", "x": x + rnd(-5, 5), "y": y - u * 0.42, "vx": rnd(-85, 85), "vy": rnd(-640, -340), "col": Color("#FFC62B" if i % 3 else "#FFFFFF"), "a": 0.0, "l": rnd(0.5, 0.85), "g": 900.0})
		return t < dur + 0.2, dur + 0.25)

func c_pot(r: int, c: int, n: int, o: Dictionary = {}) -> float:
	var u := float(U)
	var x := cx(c)
	var y := cy(r)
	var ex: Array = [[r, c]] + o.get("excl", [])
	var T: Array = c_cells(ex).slice(0, n)
	var h: float = o.get("h", 140.0)
	for i in T.size():
		var q: Array = T[i]
		var tx := cx(q[1])
		var ty := cy(q[0])
		at(i * 0.07, func(): _fireball_arc(x, y - u * 0.5, tx, ty, h, q))
	return T.size() * 0.07 + 0.45

func c_target(r: int, c: int) -> Array:
	for p in c_cells([[r, c]]):
		if absi(p[0] - r) + absi(p[1] - c) >= 3:
			return p
	return [r, c]

func c_carry(r: int, c: int, tr: int, tc: int, k2: int, dur: float) -> void:
	var u := float(U)
	var x0 := cx(c)
	var y0 := cy(r)
	var x1 := cx(tc)
	var y1 := cy(tr)
	var img2 := 6 if (k2 == 15 or k2 == 16) else k2
	obj(func(t, dt):
		var k := minf(t / dur, 1.0)
		var e := 2 * k * k if k < 0.5 else 1 - 2 * (1 - k) * (1 - k)
		var x := x0 + (x1 - x0) * e
		var y := y0 + (y1 - y0) * e - sin(e * PI) * u * 2.2
		var sc := 1.0 + sin(k * PI) * 0.35
		for kk in 3:
			fx.append({"k": "spark", "x": x + rnd(-6, 6), "y": y + u * 0.35, "vx": rnd(-50, 50), "vy": rnd(60, 200), "col": Color("#FFC62B" if kk else "#FFFFFF"), "a": 0.0, "l": rnd(0.25, 0.4)})
		spr(img2, x + u * 0.32 * sc, y - u * 0.1, u * 0.95 * sc, 0.35)
		spr(7, x - u * 0.12 * sc, y, u * 1.2 * sc)
		if k >= 1.0:
			ring(x1, y1, "#FFFFFF", u * 1.6, 8)
			return false
		return true, dur + 0.05)

func c_convert_sky(r: int, c: int, k2: int) -> float:
	var u := float(U)
	var x := cx(c)
	var y := cy(r)
	var by := -10.0
	var kind: String = KIND.get(k2, "")
	var L: Array = []
	for p in c_cells([[r, c]]):
		var e = at2(p[0], p[1])
		if e != null and e.k >= 0 and e.k < 6 and not e.has("ob"):
			L.append(p)
	L = L.slice(0, 12)
	obj(func(t, dt):
		var k := minf(t / 0.4, 1.0)
		var ee := k * k
		var py := y + (by - y) * ee
		spr(9, x, py, u * (1.4 - 0.5 * ee))
		puff(x + rnd(-5, 5), py + 22, "#FFFFFF", rnd(7, 13))
		return k < 1.0, 0.42)
	at(0.42, func():
		burst(x, 40, ["#FFD24A", "#FFFFFF", "#FF5FB2"], 30, 300)
		flash = maxf(flash, 0.25))
	for i in L.size():
		var p: Array = L[i]
		var tx := cx(p[1])
		var ty := cy(p[0])
		var sx := x + rnd(-60, 60)
		at(0.5 + i * 0.06, func():
			obj(func(t, dt):
				var k := minf(t / 0.34, 1.0)
				var px := sx + (tx - sx) * k
				var py := by + (ty - by) * k * k
				c_star(px, py, Color("#FFC62B"), 12.0)
				fx.append({"k": "spark", "x": px, "y": py, "vx": rnd(-20, 20), "vy": -rnd(20, 70), "col": Color("#FFD24A"), "a": 0.0, "l": 0.22})
				if k >= 1.0:
					var e = at2(p[0], p[1])
					if e != null and not e.get("dead", false) and e.k < 6:
						e.k = [6, 15, 16][randi() % 3] if kind == "rocket" else k2
						e.safe = clock + 0.2
						e.shakeT = 0.2
						ring(tx, ty, "#FFC62B", u * 1.1, 6)
						spark(tx, ty, 10, ["#FFD24A", "#FFFFFF"], 180)
						snd("pop", {"v": 0.4, "rate": 1.3 + i * 0.04})
					return false
				return true, 0.36))
	var t0 := 0.5 + L.size() * 0.06 + 0.55
	var gap := 0.22 if kind == "chakra" else 0.16
	var n := 0
	for p in L:
		at(t0 + n * gap, func():
			var e = at2(p[0], p[1])
			if e == null or e.get("dead", false) or e.k < 6:
				return
			c_fire(p[0], p[1], e))
		n += 1
	return t0 + n * gap + (0.7 if gap > 0.2 else 1.05)


# ================================================================== 25 Nov: bring down (potli bag / pambaram) and portals
# A toy piece is not matchable or breakable (diya flag: hits and boosters pass it), falls when the cells below clear,
# and can be swapped. At the bottom cell of its column the bag wiggles / the pambaram spins, then it flies to its
# goal icon (the app's fly), nothing is drawn below the board. More drop in from the top until the goal is done.
var toy_spawn := 0
var toy_kind := ""
var TOY := {}
var _portal_in := {}     # right-board column -> [r_out, c_out, r_in]
var _portal_out := {}    # "r,c" of left-board bottom cells that feed a portal (not an exit for toys)

func _make_toy(e: Dictionary, t: String) -> void:
	if TOY.is_empty():
		TOY = {"bag": load("res://art/toy/bag.png"), "top": load("res://art/toy/top.png")}
	e.k = -5 if t == "bag" else -6
	e.toy = t
	e.diya = true

func _toys_on_board() -> int:
	var n := 0
	for r in R:
		for c in C:
			var e = b[r][c]
			if e != null and e.has("toy") and not e.get("gone", false):
				n += 1
	return n

func setup_portals() -> void:
	_portal_in = {}
	_portal_out = {}
	for p in lv.get("portal", []):
		_portal_in[int(p[3])] = [int(p[0]), int(p[1]), int(p[2])]
		_portal_out["%d,%d" % [p[0], p[1]]] = 1

# the glowing portal mouths: below the left-board cell and above the right-board cell (in the empty space between
# the boards), plain sprites made once per level
func _portal_sprites(holder: Node2D) -> void:
	var P: Array = lv.get("portal", [])
	if P.is_empty():
		return
	var pt: Texture2D = load("res://art/toy/portal.png")
	var u := float(U)
	for p in P:
		for q in [[OX + p[1] * u, OY + (p[0] + 1) * u + u * 0.02, false], [OX + p[3] * u, OY + p[2] * u - u * 0.42, true]]:
			var sp := Sprite2D.new()
			sp.texture = pt
			sp.centered = false
			sp.position = Vector2(q[0] - 2, q[1])
			sp.scale = Vector2((u + 4) / 160.0, u * 0.4 / 64.0)
			sp.flip_v = q[2]
			holder.add_child(sp)

func _exit_row(c: int) -> int:
	for r in range(R - 1, -1, -1):
		if not hole(r, c):
			return -1 if _portal_out.has("%d,%d" % [r, c]) else r
	return -1

func toy_exit() -> bool:
	if ended:
		return false
	var any := false
	for c in C:
		var r := _exit_row(c)
		if r < 0:
			continue
		var e = b[r][c]
		if e == null or not e.has("toy") or e.get("firing", false) or not rest(e):
			continue
		any = true
		e.firing = true
		e.ex = clock
		busy = true
		_anim = true
		if sfx:
			sfx.play("ob_soda" if e.toy == "bag" else "swoosh", 0.55, 1.4 if e.toy == "top" else 0.9)
		var kk: String = e.toy
		at(0.5, func():
			if not is_same(b[r][c], e):
				return
			e.gone = true
			b[r][c] = null
			ring(cx(c), cy(r), "#FFD24A", U * 0.7, 5)
			if goal.get(kk, 0) > 0:
				goal[kk] -= 1
				fly.emit(kk, cx(c), cy(r))
				goal_changed.emit(goal)
			dirty = true)
	return any

func _draw_toy(e: Dictionary, px: float, py: float, sz: float) -> void:
	var t: Texture2D = TOY.get(e.toy)
	if t == null:
		return
	var a := 0.0
	var sx := 1.0
	if e.has("ex"):
		_anim = true
		var q := clampf((clock - float(e.ex)) / 0.5, 0.0, 1.0)
		if e.toy == "bag":
			a = sin(q * TAU * 3.0) * 0.16 * (1.0 - q * 0.5)      # a little wiggle
		else:
			sx = 0.55 + 0.45 * absf(cos(q * TAU * 5.0))           # fast spin (the bands flash)
			a = sin(q * TAU * 2.0) * 0.06
	if a == 0.0 and sx == 1.0:
		draw_texture_rect(t, Rect2(px + 0.5, py + 0.5, sz - 1, sz - 1), false)
		return
	# pivot at the bottom middle of the tile (it stands on the floor)
	var piv := Vector2(px + sz / 2, py + sz * 0.97)
	draw_set_transform_matrix(Transform2D(a, piv) * Transform2D(0.0, Vector2(sx, 1.0), 0.0, Vector2.ZERO) * Transform2D(0.0, -Vector2(sz / 2, sz * 0.97)))
	draw_texture_rect(t, Rect2(0.5, 0.5, sz - 1, sz - 1), false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
