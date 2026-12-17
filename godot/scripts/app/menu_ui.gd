# 26 Nov: bottom menu (Areas, Trophies, Home raised, Lucky Wheel, Crackers) and its pages:
# Areas (area picture cards), Trophy Room (permanent trophies, bronze/silver/gold steps, Claim = coins),
# Lucky Wheel (free spin once a day, ad spin, timer, bulbs blink while spinning) and Profile.
# Only ready-made pictures (art/menu, tools/pic/menu_art.py) + labels; the wheel turns as one picture.
extends Control
class_name MenuUI

const TABS := ["areas", "trophy", "home", "wheel", "crackers"]
const NAMES := {"areas": "Areas", "trophy": "Trophies", "home": "Home", "wheel": "Lucky Wheel", "crackers": "Crackers"}
const BAR_Y := 742.0
var app
var nav: Control
var sel: TextureRect
var icons := {}
var tab_lbl: Label
var cur := "home"
var pages := {}
var page_root: Control
var nav_fill: ColorRect

# ---------------------------------------------------------------- trophies
# id, name, line, icon, stat key, three steps, coins per step
const TRO := [
	{"id": "rocket", "n": "Rocket Master", "t": "Make %d rockets", "ic": "art/crk/b6.webp", "k": "make_rocket", "g": [50, 200, 500], "c": [20, 40, 80]},
	{"id": "star", "n": "3-Star Hero", "t": "Win %d levels with 3 stars", "ic": "art/web/fe-star.png", "k": "star3", "g": [10, 30, 60], "c": [20, 40, 80]},
	{"id": "chakra", "n": "Chakra Spinner", "t": "Fire %d ground chakras", "ic": "art/crk/b8.webp", "k": "fire_chakra", "g": [20, 80, 200], "c": [20, 40, 80]},
	{"id": "break", "n": "Obstacle Breaker", "t": "Break %d obstacles", "ic": "art/crate.webp", "k": "break", "g": [200, 1000, 3000], "c": [20, 40, 80]},
	{"id": "win", "n": "Level Winner", "t": "Win %d levels", "ic": "art/web/fe-trophy.png", "k": "win", "g": [25, 60, 100], "c": [30, 60, 100]},
	{"id": "build", "n": "Builder", "t": "Finish Area %d", "ic": "art/ui-diya.webp", "k": "areas", "g": [1, 2, 3], "c": [40, 80, 150]},
	{"id": "match", "n": "Matchbox Maker", "t": "Make %d colour matchboxes", "ic": "art/crk/b14.webp", "k": "make_matchbox", "g": [10, 40, 100], "c": [20, 40, 80]},
	{"id": "bomb", "n": "Bomb Maker", "t": "Make %d bombs", "ic": "art/crk/b10.webp", "k": "make_atom", "g": [10, 40, 100], "c": [20, 40, 80]},
	{"id": "boost", "n": "Booster Fan", "t": "Use %d boosters", "ic": "art/crk/b17.webp", "k": "booster", "g": [10, 50, 150], "c": [20, 40, 80]},
	{"id": "coins", "n": "Coin Collector", "t": "Win %d coins in levels", "ic": "art/ui-coin.webp", "k": "coins_won", "g": [1000, 5000, 20000], "c": [20, 40, 80]},
	{"id": "spin", "n": "Lucky Spinner", "t": "Spin the Lucky Wheel %d times", "ic": "art/web/nav-wheel.png", "k": "spin", "g": [5, 20, 60], "c": [20, 40, 80]},
	{"id": "daily", "n": "Daily Player", "t": "Finish %d daily tasks", "ic": "art/web/ui-gift.webp", "k": "daily", "g": [10, 40, 100], "c": [20, 40, 80]},
]

static func np(src: String, pos: Vector2, sz: Vector2, m: int, parent: Control) -> NinePatchRect:
	var n := NinePatchRect.new()
	n.texture = load("res://" + src)
	n.patch_margin_left = m * 3
	n.patch_margin_right = m * 3
	n.patch_margin_top = m * 3
	n.patch_margin_bottom = m * 3
	n.position = pos
	n.size = sz * 3
	n.scale = Vector2(1.0 / 3, 1.0 / 3)
	n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(n)
	return n

func lbl(parent: Control, t: String, pos: Vector2, sz: Vector2, fs: int, col: Color, outline := 0, ocol := Color.BLACK, al := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := TopBar.label(fs, col, outline, ocol)
	l.text = t
	l.position = pos
	l.size = sz
	l.horizontal_alignment = al
	l.set_meta("box", sz)
	parent.add_child(l)
	return l

func button(parent: Control, kind: String, t: String, r: Rect2, fs := 18) -> Control:
	var b := Control.new()
	b.position = r.position
	b.size = r.size
	parent.add_child(b)
	np("art/menu/btn_%s.png" % kind, Vector2.ZERO, r.size, 20, b)
	var l := lbl(b, t, Vector2(0, -1), r.size, fs, Color.WHITE, 6, Color(0.1, 0.25, 0.05) if kind == "green" else (Color(0.45, 0.22, 0.02) if kind == "gold" else Color(0.2, 0.22, 0.3)))
	l.name = "t"
	return b

func build(a, parent: Control) -> void:
	app = a
	size = Vector2(390, 844)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	page_root = Control.new()
	page_root.size = size
	page_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(page_root)
	nav = Control.new()
	nav.position = Vector2(0, BAR_Y)
	nav.size = Vector2(390, 102)
	add_child(nav)
	# 27 Nov: tall phones - the bar's blue goes on down to the real screen bottom (no blank strip)
	var fill := ColorRect.new()
	fill.color = Color8(26, 60, 146)
	fill.position = Vector2(0, 100)
	fill.size = Vector2(390, 0)
	fill.mouse_filter = Control.MOUSE_FILTER_STOP
	nav.add_child(fill)
	nav_fill = fill
	var bar := TopBar.pic("art/menu/navbar.png", Vector2.ZERO, Vector2(390, 102), nav)
	bar.stretch_mode = TextureRect.STRETCH_SCALE
	bar.mouse_filter = Control.MOUSE_FILTER_STOP
	sel = TopBar.pic("art/menu/navsel.png", Vector2(0, -16), Vector2(76, 118), nav)
	sel.stretch_mode = TextureRect.STRETCH_SCALE
	for i in TABS.size():
		var k: String = TABS[i]
		var hit := Control.new()
		hit.position = Vector2(i * 78, -16)
		hit.size = Vector2(78, 118)
		nav.add_child(hit)
		icons[k] = TopBar.pic("art/menu/nav_%s.png" % k, Vector2(i * 78 + 9, 12), Vector2(60, 60), nav)
		app.tap(hit, func(): tab(k))
	tab_lbl = lbl(nav, "", Vector2(0, 74), Vector2(78, 20), 13, Color.WHITE, 5, Color(0.08, 0.16, 0.4))
	_select("home")

func fit_bottom(off: float) -> void:
	# 5 Dec: tall phones - the whole bar sits at the real screen bottom (no blue strip under it)
	if nav:
		nav.position.y = BAR_Y + off
	if nav_fill:
		nav_fill.size.y = 6.0

func _select(k: String) -> void:
	cur = k
	var i := TABS.find(k)
	sel.position.x = i * 78 + 1
	for kk in TABS:
		var j := TABS.find(kk)
		var ic: TextureRect = icons[kk]
		if kk == k:
			ic.position = Vector2(j * 78 + 3, -10)
			ic.size = Vector2(72, 72)
		else:
			ic.position = Vector2(j * 78 + 9, 12)
			ic.size = Vector2(60, 60)
	tab_lbl.text = NAMES[k]
	tab_lbl.position.x = i * 78
	var ls := tab_lbl.label_settings
	ls.font_size = 13
	while ls.font_size > 9 and ls.font.get_string_size(NAMES[k], HORIZONTAL_ALIGNMENT_LEFT, -1, ls.font_size).x > 72:
		ls.font_size -= 1

func tab(k: String) -> void:
	if app.street.busy or app.home_ui.TUT != 0:
		return
	app.sfx.play("ui_tab", 0.8)
	app.vib(15)
	if k == "crackers":
		open("bag")
		return
	open(k)

func open(k: String) -> void:
	if k == "profile":
		app.sfx.play("ui_tab", 0.45)
	_select("crackers" if k == "bag" else (k if k in TABS else "home"))
	for p in pages.values():
		p.visible = false
	if k != "set":
		app.del_sure = false
	if k == "home":
		return
	if not pages.has(k):
		pages[k] = _make_page(k)
	var pg: Control = pages[k]
	pg.visible = true
	call("_fill_" + k, pg)

func at_home() -> bool:
	# 17 Dec: Shop, Daily, Settings and Profile keep the Home tab lit, but Back must close them
	for p in pages.values():
		if p.visible:
			return false
	return cur == "home"

func _make_page(k: String) -> Control:
	var pg := Control.new()
	pg.size = Vector2(390, 844)
	pg.mouse_filter = Control.MOUSE_FILTER_STOP
	page_root.add_child(pg)
	var bg := TopBar.pic("art/menu/page_bg.webp", Vector2(-25, -54), Vector2(440, 953), pg)
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	TopBar.pic("art/menu/rib_%s.png" % k, Vector2(195 - 118, 18), Vector2(236, 48), pg)
	# back to Home (26 Nov)
	var bk := Control.new()
	bk.position = Vector2(12, 20)
	bk.size = Vector2(44, 44)
	pg.add_child(bk)
	TopBar.pic("art/menu/back.png", Vector2.ZERO, Vector2(44, 44), bk)
	app.tap(bk, func():
		app.sfx.play("ui_tab", 0.45)
		open("home"))
	var body := Control.new()
	body.name = "body"
	body.size = Vector2(390, 844)
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pg.add_child(body)
	return pg

func _scroll(pg: Control, top: float) -> VBoxContainer:
	var sc := SoftScroll.new()
	top += 18.0
	sc.position = Vector2(0, top)
	sc.size = Vector2(390, BAR_Y - 16 - top)
	pg.get_node("body").add_child(sc)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	vb.custom_minimum_size = Vector2(390, 0)
	sc.add_child(vb)
	# the list height is known once the rows are in
	(func():
		if is_instance_valid(vb):
			sc.set_height(vb.get_combined_minimum_size().y)).call_deferred()
	return vb

func _clear(pg: Control) -> Control:
	var body: Control = pg.get_node("body")
	for c in body.get_children():
		c.queue_free()
	return body

# ---------------------------------------------------------------- Areas
const AREA_N := ["Sivakasi Street", "GHILLI Crackers", "Busy Days at GHILLI", "GHILLI Delivery Hub", "MERSAL Crackers"]
func _fill_areas(pg: Control) -> void:
	_clear(pg)
	var vb := _scroll(pg, 78)
	var area: int = app.street.area
	for i in 5:
		var row := Control.new()
		row.custom_minimum_size = Vector2(390, 150)
		row.mouse_filter = Control.MOUSE_FILTER_PASS
		vb.add_child(row)
		TopBar.pic("art/menu/area_%d.webp" % (i + 1), Vector2(16, 0), Vector2(358, 150), row).stretch_mode = TextureRect.STRETCH_SCALE
		var n := i + 1
		if n < area:
			var b := button(row, "gold", "View", Rect2(262, 98, 96, 38), 18)
			b.mouse_filter = Control.MOUSE_FILTER_PASS
			app.tap(b, func(): _view_area(n))
		elif n == area:
			var done: int = mini(app.street.step, app.street.TASKS.size())
			var b := button(row, "green", "Builds %d/%d" % [done, app.street.TASKS.size()], Rect2(232, 98, 126, 38), 16)
			b.mouse_filter = Control.MOUSE_FILTER_PASS
			app.tap(b, func(): open("home"))
		else:
			var b := button(row, "grey", "Locked", Rect2(262, 98, 96, 38), 17)
			b.mouse_filter = Control.MOUSE_FILTER_PASS
	var pad := Control.new()
	pad.custom_minimum_size = Vector2(390, 16)
	vb.add_child(pad)

# a finished area: its picture, full screen; tap to close
func _view_area(n: int) -> void:
	var src: String = ["art/web/title_aft.webp", "art/story2/s1.jpg", "art/story3/s2.jpg", "art/story4/s1.jpg", "art/story5/s1.jpg"][n - 1]
	var v := Control.new()
	v.size = Vector2(390, 844)
	add_child(v)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.9)
	dim.position = Vector2(0, -400)
	dim.size = Vector2(390, 1644)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(dim)
	var p := TopBar.pic(src, Vector2(0, 0), Vector2(390, 844), v)
	p.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	lbl(v, "Area %d · %s" % [n, AREA_N[n - 1]], Vector2(0, 30), Vector2(390, 40), 24, Color.WHITE, 8, Color(0.1, 0.08, 0.2))
	lbl(v, "Tap to close", Vector2(0, 790), Vector2(390, 30), 16, Color(1, 1, 1, 0.85), 6, Color(0.1, 0.08, 0.2))
	# a few ready-made firework bursts (the title's pooled pictures)
	var fw := TitleScreen.SpriteFw.new()
	fw.size = Vector2(390, 844)
	fw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(fw)
	var tm := Timer.new()
	tm.wait_time = 0.8
	v.add_child(tm)
	tm.timeout.connect(func():
		var x := randf_range(60, 330)
		fw.rocket(x, randf_range(120, 300), 0.7, func(bx: float, by: float):
			app.sfx.play("pop", 0.25)
			fw.big(bx, by, ["gold", "red", "green", "willow", "blue"][randi() % 5], 150 + randf() * 80)))
	tm.start()
	app.tap(v, func(): v.queue_free())

# ---------------------------------------------------------------- Trophy Room
func stat(k: String) -> int:
	if k == "areas":
		return maxi(0, int(app.S.get("area", 1)) - 1)
	return int(app.S.get("stat", {}).get(k, 0))

func tro_got(id: String) -> int:
	return int(app.S.get("tro", {}).get(id, 0))

const TCOL := ["none", "bronze", "silver", "gold"]
func _fill_trophy(pg: Control) -> void:
	_clear(pg)
	var vb := _scroll(pg, 72)
	vb.add_child(_tro_summary())
	for T in TRO:
		vb.add_child(_tro_row(T))
	var pad := Control.new()
	pad.custom_minimum_size = Vector2(390, 12)
	vb.add_child(pad)

func _tro_summary() -> Control:
	var top := Control.new()
	top.name = "troTop"
	top.custom_minimum_size = Vector2(390, 108)
	np("art/menu/card.png", Vector2(16, 0), Vector2(358, 104), 20, top)
	lbl(top, "Your trophies", Vector2(16, 6), Vector2(358, 24), 16, Color8(20, 47, 96))
	var cnt := [0, 0, 0, 0]
	var steps := 0
	for T in TRO:
		var g := tro_got(T.id)
		cnt[g] += 1
		steps += g
	for i in 3:
		var col: int = 3 - i
		var x := 40 + i * 112
		TopBar.pic("art/menu/tro_%s.png" % TCOL[col], Vector2(x, 32), Vector2(40, 44), top)
		lbl(top, "x%d" % cnt[col], Vector2(x + 42, 36), Vector2(50, 36), 24, Color8(18, 43, 88), 0, Color.BLACK, HORIZONTAL_ALIGNMENT_LEFT)
	lbl(top, "%d of %d steps" % [steps, TRO.size() * 3], Vector2(16, 78), Vector2(358, 20), 14, Color8(140, 110, 70))
	return top

func _tro_row(T: Dictionary) -> Control:
	var row := Control.new()
	row.custom_minimum_size = Vector2(390, 88)
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	np("art/menu/card.png", Vector2(16, 0), Vector2(358, 88), 20, row)
	TopBar.pic("art/menu/circle.png", Vector2(28, 14), Vector2(60, 60), row)
	TopBar.pic(T.ic, Vector2(36, 22), Vector2(44, 44), row)
	var got := tro_got(T.id)
	var done := got >= 3
	var step := mini(got, 2)
	var goal: int = T.g[step]
	var v := mini(stat(T.k), goal)
	lbl(row, T.n, Vector2(100, 10), Vector2(180, 24), 18, Color8(16, 39, 80), 0, Color.BLACK, HORIZONTAL_ALIGNMENT_LEFT)
	lbl(row, T.t % goal, Vector2(100, 34), Vector2(190, 18), 13, Color8(130, 100, 70), 0, Color.BLACK, HORIZONTAL_ALIGNMENT_LEFT)
	np("art/menu/bar_back.png", Vector2(100, 58), Vector2(170, 16), 7, row)
	var fw := maxf(16.0, 170.0 * (1.0 if done else float(v) / goal))
	np("art/menu/bar_fill.png", Vector2(100, 58), Vector2(fw, 16), 7, row)
	lbl(row, "Complete" if done else "%d / %d" % [v, goal], Vector2(100, 57), Vector2(170, 18), 12, Color.WHITE, 4, Color(0.12, 0.24, 0.12))
	if done:
		TopBar.pic("art/menu/tro_gold.png", Vector2(302, 8), Vector2(42, 48), row)
		lbl(row, "Complete", Vector2(282, 60), Vector2(82, 18), 12, Color8(60, 140, 60))
	elif stat(T.k) >= goal:
		var b := button(row, "green", "Claim", Rect2(280, 22, 84, 44), 18)
		b.mouse_filter = Control.MOUSE_FILTER_PASS
		app.tap(b, func(): _claim(T, row, b))
		_pulse(b)
	else:
		TopBar.pic("art/menu/tro_%s.png" % TCOL[step + 1], Vector2(298, 6), Vector2(34, 40), row).modulate.a = 0.55
		TopBar.pic("art/ui-coin.webp", Vector2(296, 52), Vector2(20, 20), row)
		lbl(row, str(T.c[step]), Vector2(316, 52), Vector2(50, 20), 15, Color8(150, 100, 30), 0, Color.BLACK, HORIZONTAL_ALIGNMENT_LEFT)
	return row

func _pulse(b: Control) -> void:
	b.pivot_offset = b.size / 2
	var tw := b.create_tween().set_loops()
	tw.tween_property(b, "scale", Vector2(1.06, 1.06), 0.45)
	tw.tween_property(b, "scale", Vector2.ONE, 0.45)

# 7 Dec: native claim (no popup) - the trophy pops to its new colour right on the row, coins fly to a coin pill,
# "+N" floats up, coin sounds + a light buzz. Several claims in a row work (no waiting, no list reset).
var _tro_pill: Control = null
var _tro_pill_l: Label = null
var _tro_pill_t := 0
func _claim(T: Dictionary, row: Control = null, btn: Control = null) -> void:
	var g := tro_got(T.id)
	if g >= 3 or stat(T.k) < int(T.g[g]):
		return
	var tro: Dictionary = app.S.get("tro", {})
	tro[T.id] = g + 1
	app.S.tro = tro
	var c: int = T.c[g]
	var before := int(app.S.coins)
	app.S.coins = before + c
	app.save()
	app.home_ui.refresh_top()
	if row == null or btn == null or not is_instance_valid(row):
		_fill_trophy(pages.trophy)
		return
	btn.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tw0 := btn.create_tween()
	tw0.tween_property(btn, "scale", Vector2(0.6, 0.6), 0.12)
	tw0.parallel().tween_property(btn, "modulate:a", 0.0, 0.12)
	app.sfx.play("fanfare", 0.35)
	app.vib(12, 0.25)
	# the trophy pops in its new colour where the button was
	var tp := TopBar.pic("art/menu/tro_%s.png" % TCOL[g + 1], Vector2(300, 8), Vector2(42, 48), row)
	tp.pivot_offset = tp.size / 2
	tp.scale = Vector2(0.2, 0.2)
	var tw := tp.create_tween()
	tw.tween_property(tp, "scale", Vector2(1.35, 1.35), 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(tp, "scale", Vector2.ONE, 0.16)
	# "+N" floats up
	var pl := lbl(row, "+%d" % c, Vector2(270, 40), Vector2(110, 30), 22, Color8(255, 214, 74), 6, Color8(120, 60, 10))
	var tw2 := pl.create_tween()
	tw2.tween_property(pl, "position:y", -6.0, 0.7).set_ease(Tween.EASE_OUT)
	tw2.parallel().tween_property(pl, "modulate:a", 0.0, 0.7).set_delay(0.35)
	# coins fly to the coin pill at the top of the page, which counts up
	_tro_coin_pill(before)
	var src: Vector2 = app._stage_pos(btn)
	var dst: Vector2 = app._stage_pos(_tro_pill) + Vector2(-34, 0)
	var n := 6
	for i in n:
		var ii := i
		var im: TextureRect = app._img_node("art/ui-coin.webp", Vector2(30, 30))
		var sx := src.x + (randf() - 0.5) * 40
		var sy := src.y + (randf() - 0.5) * 20
		im.position = Vector2(sx - 15, sy - 15)
		app.fly_layer.add_child(im)
		var d := dst - Vector2(sx, sy)
		app.fly_go(im, [[0.0, Vector2.ZERO, 0.8, 0.0], [0.25, Vector2(0, -26), 1.2, 0.0], [1.0, d, 0.7, 0.0]], 0.55, ii * 0.06, "ease-in",
			func():
				if is_instance_valid(im):
					im.queue_free()
				app.sfx.coin(ii)
				_tro_pill_t = int(_tro_pill_t) + int(ceil(float(c) / n))
				if is_instance_valid(_tro_pill_l):
					_tro_pill_l.text = TopBar.short(mini(int(app.S.coins), _tro_pill_t))
				if ii == n - 1 and is_instance_valid(_tro_pill_l):
					_tro_pill_l.text = TopBar.short(int(app.S.coins))
					_tro_pill_hide())
	# swap the row for its new state (and the summary counts) without resetting the list
	var vb := row.get_parent()
	get_tree().create_timer(1.0).timeout.connect(func():
		if not is_instance_valid(row) or not is_instance_valid(vb):
			return
		var idx := row.get_index()
		var nr := _tro_row(T)
		vb.add_child(nr)
		vb.move_child(nr, idx)
		row.queue_free()
		var old_top := vb.get_node_or_null("troTop")
		if old_top:
			var ti := old_top.get_index()
			var nt := _tro_summary()
			vb.add_child(nt)
			vb.move_child(nt, ti)
			old_top.queue_free()
			nt.name = "troTop")

func _tro_coin_pill(from: int) -> void:
	var pg: Control = pages.trophy
	if not is_instance_valid(_tro_pill):
		_tro_pill = Control.new()
		_tro_pill.size = Vector2(118, 40)
		_tro_pill.position = Vector2(262, 80)
		_tro_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		np("art/menu/card.png", Vector2.ZERO, Vector2(118, 40), 16, _tro_pill)
		TopBar.pic("art/ui-coin.webp", Vector2(6, 6), Vector2(28, 28), _tro_pill)
		_tro_pill_l = lbl(_tro_pill, TopBar.short(from), Vector2(36, 4), Vector2(78, 32), 18, Color8(18, 43, 88), 0, Color.BLACK, HORIZONTAL_ALIGNMENT_LEFT)
		pg.add_child(_tro_pill)
		_tro_pill_t = from
	_tro_pill.set_meta("hide_at", Time.get_ticks_msec() + 1600)
	_tro_pill.modulate.a = 1.0

func _tro_pill_hide() -> void:
	get_tree().create_timer(1.7).timeout.connect(func():
		if not is_instance_valid(_tro_pill):
			return
		if Time.get_ticks_msec() < int(_tro_pill.get_meta("hide_at", 0)):
			return
		var t := _tro_pill.create_tween()
		t.tween_property(_tro_pill, "modulate:a", 0.0, 0.3)
		t.tween_callback(_tro_pill.queue_free))

# ---------------------------------------------------------------- Lucky Wheel
const PRIZES := [
	{"t": "100 coins", "k": "coins", "n": 100, "w": 24, "ic": "art/ui-coin.webp"},
	{"t": "Rocket", "k": "rocket", "n": 1, "w": 12, "ic": "art/crk/b6.webp"},
	{"t": "50 coins", "k": "coins", "n": 50, "w": 26, "ic": "art/ui-coin.webp"},
	{"t": "Hammer", "k": "hammer", "n": 1, "w": 8, "ic": "art/crk/b17.webp"},
	{"t": "+1 life", "k": "life", "n": 1, "w": 10, "ic": "art/web/fe-heart.png"},
	{"t": "200 coins", "k": "coins", "n": 200, "w": 12, "ic": "art/ui-coin.webp"},
	{"t": "Bomb", "k": "atom", "n": 1, "w": 6, "ic": "art/crk/b10.webp"},
	{"t": "500 coins chest", "k": "coins", "n": 500, "w": 2, "ic": "art/web/shop_chest.png"},
]
const AD_SPINS := 3
var wheel: Control
var lit: TextureRect
var spinning := false
var blink_t := 0.0
var w_free: Control
var w_ad: Control
var w_info: Label

func _fill_wheel(pg: Control) -> void:
	if wheel != null:
		_wheel_ui()
		return
	var body: Control = pg.get_node("body")
	lbl(body, "Spin every day for free prizes!", Vector2(0, 76), Vector2(390, 24), 16, Color(1, 0.94, 0.78), 6, Color(0.08, 0.16, 0.4))
	TopBar.pic("art/menu/wheel_glow.png", Vector2(195 - 200, 358 - 200), Vector2(400, 400), body).stretch_mode = TextureRect.STRETCH_SCALE
	wheel = Control.new()
	wheel.position = Vector2(195 - 165, 358 - 165)
	wheel.size = Vector2(330, 330)
	wheel.pivot_offset = Vector2(165, 165)
	wheel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(wheel)
	TopBar.pic("art/menu/wheel.png", Vector2.ZERO, Vector2(330, 330), wheel)
	lit = TopBar.pic("art/menu/wheel_lit.png", Vector2.ZERO, Vector2(330, 330), wheel)
	lit.visible = false
	TopBar.pic("art/menu/wheel_hub.png", Vector2(165 - 40, 165 - 40), Vector2(80, 80), body).position = Vector2(195 - 40, 358 - 40)
	TopBar.pic("art/menu/wheel_ptr.png", Vector2(195 - 22, 358 - 165 - 28), Vector2(44, 58), body)
	w_free = button(body, "green", "SPIN FREE", Rect2(70, 556, 250, 62), 28)
	w_ad = button(body, "gold", "Spin again", Rect2(90, 630, 210, 52), 20)
	var tag := AppFx.badge("AD", Color("#E8123C"), Vector2(36, 22), WebLayout.font("LilitaOne"), 14, 8, 2)
	tag.position = Vector2(12, 15)
	w_ad.add_child(tag)
	w_info = lbl(body, "", Vector2(0, 696), Vector2(390, 24), 15, Color(0.86, 0.9, 1), 5, Color(0.08, 0.16, 0.4))
	app.tap(w_free, func(): _spin(false))
	app.tap(w_ad, func():
		if spinning:
			return
		app.show_ad(func(ok: bool):
			if ok:
				_spin(true)))
	_wheel_ui()

func _wheel_ui() -> void:
	if wheel == null:
		return
	var free: bool = str(app.S.get("wheel_day", "")) != app.today()
	var ads_used := int(app.S.get("wheel_ads", {}).get(app.today(), 0))
	w_free.visible = free
	w_ad.visible = not free and ads_used < AD_SPINS
	var now := Time.get_datetime_dict_from_system()
	var left := 86400 - (int(now.hour) * 3600 + int(now.minute) * 60 + int(now.second))
	w_info.text = "Free spin ready!" if free else "Next free spin in %02d:%02d:%02d" % [left / 3600, (left / 60) % 60, left % 60]

func _pick() -> int:
	var tot := 0
	for p in PRIZES:
		tot += int(p.w)
	var r := randi() % tot
	for i in PRIZES.size():
		r -= int(PRIZES[i].w)
		if r < 0:
			return i
	return 0

func _spin(ad: bool) -> void:
	if spinning:
		return
	if not ad:
		if str(app.S.get("wheel_day", "")) == app.today():
			return
		app.S.wheel_day = app.today()
	else:
		var wa: Dictionary = app.S.get("wheel_ads", {})
		if not wa.has(app.today()):
			wa = {}
		wa[app.today()] = int(wa.get(app.today(), 0)) + 1
		app.S.wheel_ads = wa
	app._daily_ev("spin", 1)
	app.save()
	var i := _pick()
	spinning = true
	w_free.visible = false
	w_ad.visible = false
	w_info.text = "Good luck!"
	app.sfx.play("swoosh", 0.5)
	# prize i sits at i*45+22.5 degrees (clockwise from the top): turn it under the pointer, 5 full turns first
	var start := fmod(wheel.rotation_degrees, 360.0)
	wheel.rotation_degrees = start
	var target := 360.0 * 6 - (i * 45.0 + 22.5) + randf_range(-14, 14)
	var tw := wheel.create_tween()
	tw.tween_property(wheel, "rotation_degrees", target, 4.2).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	tw.finished.connect(func():
		spinning = false
		lit.visible = false
		_give(i)
		_wheel_ui())

func _give(i: int) -> void:
	var p: Dictionary = PRIZES[i]
	match p.k:
		"coins":
			app.S.coins = int(app.S.coins) + int(p.n)
		"life":
			app.add_life(int(p.n))
		_:
			app.add_inv(p.k, int(p.n))
	app.save()
	app.popup("You won!", [[p.ic, p.t, "From the Lucky Wheel"]])
	app.home_ui.refresh_top()

# ---------------------------------------------------------------- Profile
func _fill_profile(pg: Control) -> void:
	_fill_profile2(_clear(pg))

func refresh_profile() -> void:
	if pages.has("profile") and pages.profile.visible:
		_fill_profile(pages.profile)

# ---------------------------------------------------------------- every frame: only the blinking bulbs and the timer
var sec := 0.0
func _process(dt: float) -> void:
	if spinning:
		blink_t -= dt
		if blink_t <= 0:
			blink_t = 0.14
			lit.visible = not lit.visible
	sec -= dt
	if sec <= 0:
		sec = 1.0
		if cur == "wheel" and not spinning:
			_wheel_ui()


# ================================================================ 16 Dec: full-screen Shop, Daily, My Crackers, Settings, Profile
const INK := Color8(16, 39, 80)
const SOFT := Color8(130, 100, 70)

func _pt(src: String) -> String:
	return "art/crk/%s.webp" % src.substr(4) if src.begins_with("crk:") else src

func _page(pg: Control) -> VBoxContainer:
	# the same place in the list after a tap that refreshes the page
	var old := 0.0
	for c in pg.get_node("body").get_children():
		if c is SoftScroll and not c.is_queued_for_deletion() and c.content():
			old = c.content().position.y
	_clear(pg)
	var vb := _scroll(pg, 76)
	_keep_scroll.call_deferred(vb.get_instance_id(), old)
	return vb

func _keep_scroll(id: int, y: float) -> void:
	var vb = instance_from_id(id)
	if vb and not vb.is_queued_for_deletion():
		vb.position.y = y
		(vb.get_parent() as SoftScroll)._clamp()

func _line(vb: Control, h: float) -> Control:
	var r := Control.new()
	r.custom_minimum_size = Vector2(390, h)
	r.mouse_filter = Control.MOUSE_FILTER_PASS
	vb.add_child(r)
	return r

func _head(vb: Control, t: String) -> void:
	var dy := 26.0 if vb.get_child_count() == 0 else 0.0   # the first one stays below the gold curve
	lbl(_line(vb, 26 + dy), t, Vector2(20, dy), Vector2(350, 26), 19, Color(1, 0.96, 0.84), 6, Color8(14, 36, 84), HORIZONTAL_ALIGNMENT_LEFT)

func _fit(l: Label, lo := 10) -> Label:
	var f: Font = l.label_settings.font
	var bx: Vector2 = l.get_meta("box")
	while l.label_settings.font_size > lo and f.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.label_settings.font_size).x > bx.x:
		l.label_settings.font_size -= 1
	l.clip_text = true
	l.size = bx
	return l

func _wraps(l: Label) -> Label:
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	l.label_settings.line_spacing = 0
	l.clip_text = true
	l.size = l.get_meta("box")
	return l

func _coins(pg: Control) -> void:
	var o := pg.get_node_or_null("coins")
	if o:
		o.free()
	var c := Control.new()
	c.name = "coins"
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pg.add_child(c)
	var p := TopBar.pic("art/topbar/pill.png", Vector2(322, 27), Vector2(62, 30), c)
	p.stretch_mode = TextureRect.STRETCH_SCALE
	TopBar.pic("art/ui-coin.webp", Vector2(311, 28), Vector2(28, 28), c)
	_fit(lbl(c, TopBar.short(int(app.S.coins)), Vector2(340, 27), Vector2(39, 30), 15, Color8(28, 40, 92)), 8)

func _act(b: Control, on: bool, f: Callable) -> void:
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	app.tap(b, func():
		if not on:
			app.sfx.play("nope")
			return
		f.call())
	b.mouse_filter = Control.MOUSE_FILTER_PASS

func _price(parent: Control, num: String, on: bool, r: Rect2) -> Control:
	var b := button(parent, "green" if on else "grey", num, r, 18)
	var l: Label = b.get_node("t")
	l.position.x = 12
	TopBar.pic("art/ui-coin.webp", Vector2(r.size.x / 2 - 34, r.size.y / 2 - 12), Vector2(23, 23), b)
	return b

# ---------------- Shop: grid, two cards in a row
func _fill_shop(pg: Control) -> void:
	_coins(pg)
	var vb := _page(pg)
	var row: Control = null
	var n := 0
	# real-money coin packs (Google Play Billing; the price text comes from Google in the real build)
	var pay: CoinPay = app.coin_pay
	if pay.can("starter_pack"):
		_starter(vb, pay)
	var packs := []
	for p in [["1,000", "coins_1000", "", 0], ["2,800", "coins_2800", "Popular", 1], ["6,500", "coins_6500", "", 2], ["15,000", "coins_15000", "Best value", 3]]:
		if pay.can(p[1]):
			packs.append(p)
	if packs.size():
		_head(vb, "Coins")
	for j in packs.size():
		var i: int = packs[j][3]
		if j % 2 == 0:
			row = _line(vb, 160)
		var k := Control.new()
		k.position = Vector2(16 + (j % 2) * 184, 0)
		k.size = Vector2(174, 160)
		k.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(k)
		np("art/menu/card.png", Vector2.ZERO, Vector2(174, 160), 20, k)
		if i == 0:
			TopBar.pic("art/ui-coin.webp", Vector2(45, 22), Vector2(56, 56), k)
			TopBar.pic("art/ui-coin.webp", Vector2(73, 22), Vector2(56, 56), k)
		elif i == 1:
			TopBar.pic("art/web/ic-coinpile.png", Vector2(49, 14), Vector2(76, 76), k)
		elif i == 2:
			TopBar.pic("art/web/ic-coinpile.png", Vector2(22, 18), Vector2(68, 68), k)
			TopBar.pic("art/web/ic-coinpile.png", Vector2(84, 18), Vector2(68, 68), k)
			TopBar.pic("art/web/ic-coinpile.png", Vector2(50, 18), Vector2(74, 74), k)
		else:
			TopBar.pic("art/web/shop_chest.png", Vector2(50, 12), Vector2(72, 72), k)
		lbl(k, packs[j][0], Vector2(0, 88), Vector2(174, 26), 21, INK)
		if packs[j][2] != "":
			_frame(k, Rect2(96, -6, 84, 22), Color8(224, 60, 50), 11)
			lbl(k, packs[j][2], Vector2(96, -6), Vector2(84, 22), 12, Color.WHITE)
		var id: String = packs[j][1]
		_act(_fitb(button(k, "green", pay.price[id], Rect2(22, 116, 130, 36), 18)), true, func(): pay.buy(id))
	n = 0
	for it in app.page_rows("shop"):
		if it.has("head"):
			_head(vb, it.head)
			n = 0
			continue
		if n % 2 == 0:
			row = _line(vb, 184)
		var x := 16.0 + (n % 2) * 184.0
		n += 1
		var c := Control.new()
		c.position = Vector2(x, 0)
		c.size = Vector2(174, 184)
		c.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(c)
		np("art/menu/card.png", Vector2.ZERO, Vector2(174, 184), 20, c)
		TopBar.pic(_pt(it.img), Vector2(53, 10), Vector2(68, 68), c)
		_fit(lbl(c, it.t1, Vector2(10, 79), Vector2(154, 22), 17, INK), 12)
		_wraps(lbl(c, it.t2, Vector2(12, 101), Vector2(150, 34), 12, SOFT))
		var r := Rect2(22, 138, 130, 36)
		var b: Control = _price(c, it.btn, it.on, r) if it.coin else button(c, "gold" if it.on else "grey", it.btn, r, 17)
		_act(b, it.on, it.act)
	_line(vb, 14)

func _starter(vb: Control, pay: CoinPay) -> void:
	var st := _line(vb, 128)
	_frame(st, Rect2(13, -3, 364, 132), Color8(255, 196, 50), 20)
	np("art/menu/card.png", Vector2(16, 0), Vector2(358, 126), 20, st)
	TopBar.pic("art/web/shop_chest.png", Vector2(26, 14), Vector2(98, 98), st)
	lbl(st, "Starter pack", Vector2(134, 10), Vector2(150, 28), 22, INK, 0, Color.BLACK, HORIZONTAL_ALIGNMENT_LEFT)
	_frame(st, Rect2(284, 12, 78, 22), Color8(224, 60, 50), 11)
	lbl(st, "One time", Vector2(284, 12), Vector2(78, 22), 12, Color.WHITE)
	TopBar.pic("art/ui-coin.webp", Vector2(134, 42), Vector2(26, 26), st)
	lbl(st, "1,000", Vector2(162, 42), Vector2(52, 26), 17, INK, 0, Color.BLACK, HORIZONTAL_ALIGNMENT_LEFT)
	var bi := [6, 14, 8, 10]
	for i in 4:
		TopBar.pic("art/crk/b%d.webp" % bi[i], Vector2(214 + i * 37, 38), Vector2(33, 33), st)
	lbl(st, "+2 of each", Vector2(134, 78), Vector2(100, 32), 14, SOFT, 0, Color.BLACK, HORIZONTAL_ALIGNMENT_LEFT)
	_act(_fitb(button(st, "green", pay.price.starter_pack, Rect2(234, 76, 126, 38), 19)), true, func(): pay.buy("starter_pack"))

# a price button: long prices from other countries shrink to fit
func _fitb(b: Control) -> Control:
	var l: Label = b.get_node("t")
	l.set_meta("box", Vector2(b.size.x - 14, b.size.y))
	var f: Font = l.label_settings.font
	while l.label_settings.font_size > 10 and f.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.label_settings.font_size).x > b.size.x - 18:
		l.label_settings.font_size -= 1
	return b

# ---------------- Daily: the 7 days as a grid, then the tasks as a grid
func _fill_daily(pg: Control) -> void:
	_coins(pg)
	var vb := _page(pg)
	var S: Dictionary = app.S
	var d: Dictionary = S.get("daily", {"n": 0})
	var can: bool = app.daily_can()
	var n: int = (int(d.get("n", 0)) % 7) if can else posmod(int(d.get("n", 0)) - 1, 7)
	_head(vb, "7-day gifts")
	var g := _line(vb, 236)
	for i in 7:
		var rw = app.DAYS[i]
		var obj: bool = rw is Dictionary
		var got: bool = i < n or (not can and i == n)
		var now: bool = can and i == n
		var sz := Vector2(174 if i == 6 else 82, 112)
		var c := Control.new()
		c.position = Vector2(16 + (i % 4) * 92, (i / 4) * 122)
		c.size = sz
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		g.add_child(c)
		if now:
			_frame(c, Rect2(Vector2(-4, -4), sz + Vector2(8, 8)), Color8(255, 196, 50), 20)
		np("art/menu/card.png", Vector2.ZERO, sz, 20, c)
		lbl(c, "Today" if now else "Day %d" % (i + 1), Vector2(0, 7), Vector2(sz.x, 20), 15, Color8(214, 84, 20) if now else SOFT)
		TopBar.pic(_pt("crk:b%d" % app.IDX[rw.k]) if obj else "art/ui-coin.webp", Vector2(sz.x / 2 - 25, 28), Vector2(50, 50), c)
		lbl(c, app.LBL[rw.k] if obj else str(rw), Vector2(0, 81), Vector2(sz.x, 22), 17, INK)
		if got:
			c.modulate = Color(0.8, 0.84, 0.95, 0.75)
			var tk := AppFx.Tick.new(Vector2(28, 28), Color("#22C55E"), 5)
			tk.position = Vector2(sz.x - 32, 24)
			c.add_child(tk)
	var br := _line(vb, 48)
	if can:
		_act(button(br, "green", "Claim", Rect2(16, 0, 174, 46), 20), true, func(): app.daily_give(1))
		_act(button(br, "gold", "2x  Watch ad", Rect2(200, 0, 174, 46), 18), true, func(): app.daily_give_ad())
	else:
		button(br, "grey", "Come back tomorrow", Rect2(16, 0, 358, 46), 18)
	_head(vb, "Today's tasks")
	var t: Dictionary = app.dtask()
	var row: Control = null
	for i in 4:
		if i % 2 == 0:
			row = _line(vb, 146)
		var all := i == 3
		var id: String = "" if all else t.ids[i]
		var goal: int = 3 if all else int(app._dt_def(id).n)
		var p: int = mini(goal, t.got.size() if all else int(t.p.get(id, 0)))
		var got: bool = int(t.get("all", 0)) > 0 if all else t.got.has(id)
		var rew: int = app.DALL if all else app.DREW[i]
		var c := Control.new()
		c.position = Vector2(16 + (i % 2) * 184, 0)
		c.size = Vector2(174, 146)
		c.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(c)
		np("art/menu/card.png", Vector2.ZERO, Vector2(174, 146), 20, c)
		var tl := _wraps(lbl(c, "Finish all three tasks" if all else String(app._dt_def(id).t), Vector2(12, 11), Vector2(150, 40), 15, INK))
		tl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		TopBar.pic("art/web/shop_chest.png" if all else "art/ui-coin.webp", Vector2(46, 53), Vector2(26, 26), c)
		lbl(c, "+%d" % rew, Vector2(76, 53), Vector2(70, 26), 18, Color8(176, 112, 20), 0, Color.BLACK, HORIZONTAL_ALIGNMENT_LEFT)
		if got:
			lbl(c, "Done", Vector2(12, 96), Vector2(150, 34), 19, Color8(50, 150, 60))
		elif p >= goal:
			_act(button(c, "green", "Claim", Rect2(22, 96, 130, 38), 18), true, func(): app.dtask_claim(i))
		else:
			_bar(c, Rect2(16, 106, 142, 18), p, goal)
	_line(vb, 14)

func _bar(c: Control, r: Rect2, v: int, goal: int, txt := "") -> void:
	np("art/menu/bar_back.png", r.position, r.size, 7, c)
	if v > 0:
		np("art/menu/bar_fill.png", r.position, Vector2(maxf(r.size.y, r.size.x * v / maxf(1, goal)), r.size.y), 7, c)
	lbl(c, txt if txt != "" else "%d / %d" % [v, goal], r.position, r.size, 12, Color.WHITE, 4, Color(0.08, 0.2, 0.12))

func _frame(c: Control, r: Rect2, col: Color, rad: int) -> Panel:
	var p := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(rad)
	p.add_theme_stylebox_override("panel", sb)
	p.position = r.position
	p.size = r.size
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(p)
	return p

# ---------------- My Crackers: grid; locked ones grey with their level
func _fill_bag(pg: Control) -> void:
	var vb := _page(pg)
	var reached := int(app.S.lv) + 1
	var m := _line(vb, 112)
	_frame(m, Rect2(13, -3, 364, 116), Color8(255, 196, 50), 20)
	np("art/menu/card.png", Vector2(16, 0), Vector2(358, 110), 20, m)
	var lockm := reached < 101
	var mi := TopBar.pic("art/toy/mayil.png", Vector2(30, 13), Vector2(84, 84), m)
	lbl(m, "LEGENDARY", Vector2(126, 14), Vector2(230, 18), 13, Color8(200, 120, 10), 0, Color.BLACK, HORIZONTAL_ALIGNMENT_LEFT)
	lbl(m, "Mayil Matchbox", Vector2(126, 32), Vector2(230, 28), 22, INK, 0, Color.BLACK, HORIZONTAL_ALIGNMENT_LEFT)
	lbl(m, "Unlocks at Level 101" if lockm else "You have %d" % app.inv("mayil"), Vector2(126, 62), Vector2(230, 22), 15, SOFT, 0, Color.BLACK, HORIZONTAL_ALIGNMENT_LEFT)
	if lockm:
		mi.modulate = Color(0.62, 0.62, 0.7, 0.9)
		TopBar.pic("art/menu/lock.png", Vector2(88, 66), Vector2(32, 32), m)
	var ks: Array = app.SB + app.SL
	ks.sort_custom(func(x, z): return int(app.BAG_UNL.get(x, 1)) < int(app.BAG_UNL.get(z, 1)))
	var row: Control = null
	for i in ks.size():
		if i % 2 == 0:
			row = _line(vb, 154)
		var k: String = ks[i]
		var need := int(app.BAG_UNL.get(k, 1))
		var locked := reached < need
		var c := Control.new()
		c.position = Vector2(16 + (i % 2) * 184, 0)
		c.size = Vector2(174, 154)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(c)
		np("art/menu/card.png", Vector2.ZERO, Vector2(174, 154), 20, c)
		var ic := TopBar.pic(_pt("crk:b%d" % app.IDX[k]), Vector2(49, 9), Vector2(76, 76), c)
		_fit(lbl(c, app.LBL[k], Vector2(10, 87), Vector2(154, 22), 17, INK), 12)
		if locked:
			ic.modulate = Color(0.55, 0.55, 0.62, 0.75)
			TopBar.pic("art/menu/lock.png", Vector2(108, 54), Vector2(32, 32), c)
			lbl(c, "Level %d" % need, Vector2(10, 111), Vector2(154, 24), 16, Color8(120, 124, 140))
		else:
			_wraps(lbl(c, app.SBD.get(k, app.DESC2.get(k, "")), Vector2(12, 109), Vector2(150, 34), 11, SOFT))
			_frame(c, Rect2(122, 10, 42, 26), Color8(46, 160, 70) if app.inv(k) > 0 else Color8(150, 155, 170), 13)
			lbl(c, "x%d" % app.inv(k), Vector2(122, 10), Vector2(42, 26), 16, Color.WHITE)
	_line(vb, 14)

# ---------------- Settings
func _switch(c: Control, at: Vector2, on: bool) -> Control:
	var h := Control.new()
	h.position = at
	h.size = Vector2(64, 34)
	c.add_child(h)
	_frame(h, Rect2(0, 0, 64, 34), Color8(52, 176, 74) if on else Color8(160, 164, 178), 17)
	_frame(h, Rect2(33 if on else 3, 3, 28, 28), Color.WHITE, 14)
	return h

func _set_card(vb: Control, rows: Array) -> void:
	var c := _line(vb, rows.size() * 62 + 8)
	np("art/menu/card.png", Vector2(16, 0), Vector2(358, rows.size() * 62 + 8), 20, c)
	for i in rows.size():
		var r: Dictionary = rows[i]
		var y := 4.0 + i * 62
		if i > 0:
			_frame(c, Rect2(34, y - 0.5, 322, 1.5), Color8(222, 206, 166), 0)
		lbl(c, r.t, Vector2(34, y + 8), Vector2(220, 24), 18, INK, 0, Color.BLACK, HORIZONTAL_ALIGNMENT_LEFT)
		lbl(c, r.s, Vector2(34, y + 32), Vector2(230, 18), 12, SOFT, 0, Color.BLACK, HORIZONTAL_ALIGNMENT_LEFT)
		if r.has("on"):
			_act(_switch(c, Vector2(292, y + 14), r.on), true, r.f)
		elif r.has("speed"):
			for v in 3:
				_act(button(c, "green" if r.speed == v + 1 else "grey", "%dx" % (v + 1), Rect2(206 + v * 52, y + 13, 48, 36), 15), true, func(): r.f.call(v + 1))
		else:
			_act(button(c, r.get("col", "gold"), r.b, Rect2(270, y + 12, 88, 38), 16), true, r.f)

func _fill_set(pg: Control) -> void:
	var vb := _page(pg)
	_head(vb, "Game")
	_set_card(vb, [
		{"t": "Music", "s": "Festival songs", "on": app.sfx.mus_on, "f": func(): app.set_do("mus")},
		{"t": "Sound", "s": "Blasts and taps", "on": app.sfx.fx_on, "f": func(): app.set_do("fx")},
		{"t": "Vibration", "s": "Phone buzz on blasts", "on": bool(app.S.get("vib", true)), "f": func(): app.set_do("vib")},
		{"t": "Game speed", "s": "How fast crackers fall", "speed": int(app.S.get("speed", 1)), "f": func(v): app.set_do("speed", v)}])
	_head(vb, "Crackers Match")
	_set_card(vb, [
		{"t": "Rate us", "s": "Tell us what you think", "b": "Rate", "f": func(): app.set_do("rate")},
		{"t": "Share the game", "s": "Send it to friends", "b": "Share", "f": func(): app.set_do("share")},
		{"t": "Privacy policy", "s": "How we use your data", "b": "Open", "f": func(): app.set_do("priv")}])
	_head(vb, "My data")
	_set_card(vb, [{"t": "Delete my data", "s": "Phone and Google Play save", "b": "Sure?" if app.del_sure else "Delete", "col": "red", "f": func(): app.set_do("del")}])
	lbl(_line(vb, 30), "Crackers Match  v%s  by RetroRaja Games" % app.VERSION, Vector2(16, 0), Vector2(358, 24), 13, Color(1, 1, 1, 0.8))
	_line(vb, 8)

# ---------------- Profile with more details
func _fill_profile2(body: Control) -> void:
	var pg: Control = body.get_parent()
	var vb := _page(pg)
	var S: Dictionary = app.S
	var c := _line(vb, 196)
	np("art/menu/card.png", Vector2(16, 0), Vector2(358, 196), 20, c)
	ProfileEdit.face(c, S, Vector2(32, 16), 88)
	_fit(lbl(c, str(S.get("name", "Guest")), Vector2(132, 16), Vector2(150, 32), 25, INK, 0, Color.BLACK, HORIZONTAL_ALIGNMENT_LEFT), 14)
	var area: int = clampi(int(S.get("area", 1)), 1, 5)
	lbl(c, "Level %d" % (int(S.lv) + 1), Vector2(132, 49), Vector2(220, 22), 18, Color8(214, 84, 20), 0, Color.BLACK, HORIZONTAL_ALIGNMENT_LEFT)
	_fit(lbl(c, "Area %d  %s" % [area, AREA_N[area - 1]], Vector2(132, 72), Vector2(226, 20), 14, SOFT, 0, Color.BLACK, HORIZONTAL_ALIGNMENT_LEFT), 10)
	_act(button(c, "gold", "Edit", Rect2(288, 14, 72, 36), 16), true, func():
		app.sfx.play("ui_tab", 0.6)
		app.edit_profile())
	var tn: int = app.street.TASKS.size()
	var st: int = mini(app.street.step, tn)
	_bar(c, Rect2(34, 116, 322, 18), st, tn, "Builds %d / %d" % [st, tn])
	if app.cloud and app.cloud.signed:
		lbl(c, "Saved to Google Play", Vector2(34, 146), Vector2(322, 30), 17, Color8(40, 140, 60))
	else:
		_act(button(c, "green", "Sign in with Google Play", Rect2(48, 144, 294, 40), 17), true, func(): app.cloud.sign_in())
	# four big numbers
	var steps := 0
	var cnt := [0, 0, 0, 0]
	for T in TRO:
		steps += tro_got(T.id)
		cnt[tro_got(T.id)] += 1
	var q := _line(vb, 92)
	var big := [["art/web/fe-trophy.png", str(int(S.lv)), "Levels won"], ["art/web/fe-star.png", str(stat("star3")), "3-star wins"],
		["art/ui-coin.webp", TopBar.short(stat("coins_won")), "Coins won"], ["art/ui-diya.webp", str(stat("areas")), "Areas done"]]
	for i in 4:
		var x := 16.0 + i * 91.0
		np("art/menu/card.png", Vector2(x, 0), Vector2(85, 92), 20, q)
		TopBar.pic(big[i][0], Vector2(x + 27, 8), Vector2(31, 31), q)
		_fit(lbl(q, big[i][1], Vector2(x + 6, 40), Vector2(73, 24), 20, INK), 12)
		lbl(q, big[i][2], Vector2(x, 65), Vector2(85, 16), 11, SOFT)
	# favourite cracker
	var fav := [["Rocket", 6, stat("make_rocket")], ["Ground Chakra", 8, stat("fire_chakra")], ["Bomb", 10, stat("make_atom")], ["Colour Matchbox", 14, stat("make_matchbox")]]
	fav.sort_custom(func(a, b): return a[2] > b[2])
	if fav[0][2] > 0:
		_head(vb, "Favourite cracker")
		var f := _line(vb, 84)
		np("art/menu/card.png", Vector2(16, 0), Vector2(358, 84), 20, f)
		TopBar.pic("art/crk/b%d.webp" % fav[0][1], Vector2(34, 9), Vector2(66, 66), f)
		lbl(f, fav[0][0], Vector2(116, 16), Vector2(230, 28), 22, INK, 0, Color.BLACK, HORIZONTAL_ALIGNMENT_LEFT)
		lbl(f, "Used %d times" % fav[0][2], Vector2(116, 45), Vector2(230, 20), 14, SOFT, 0, Color.BLACK, HORIZONTAL_ALIGNMENT_LEFT)
	# trophies
	_head(vb, "Trophies")
	var tr := _line(vb, 84)
	np("art/menu/card.png", Vector2(16, 0), Vector2(358, 84), 20, tr)
	for i in 3:
		var x := 32 + i * 74
		TopBar.pic("art/menu/tro_%s.png" % TCOL[3 - i], Vector2(x, 12), Vector2(34, 40), tr)
		lbl(tr, "x%d" % cnt[3 - i], Vector2(x + 35, 16), Vector2(40, 32), 20, INK, 0, Color.BLACK, HORIZONTAL_ALIGNMENT_LEFT)
	lbl(tr, "%d of %d steps" % [steps, TRO.size() * 3], Vector2(32, 55), Vector2(210, 18), 13, SOFT, 0, Color.BLACK, HORIZONTAL_ALIGNMENT_LEFT)
	_act(button(tr, "gold", "See all", Rect2(264, 23, 96, 38), 16), true, func(): tab("trophy"))
	# records
	_head(vb, "My records")
	var recs := [["art/crk/b6.webp", "Rockets", "make_rocket"], ["art/crk/b8.webp", "Ground Chakras", "fire_chakra"], ["art/crk/b10.webp", "Bombs", "make_atom"],
		["art/crk/b14.webp", "Matchboxes", "make_matchbox"], ["art/crate.webp", "Obstacles broken", "break"], ["art/crk/b17.webp", "Boosters used", "booster"],
		["art/web/nav-wheel.png", "Wheel spins", "spin"], ["art/web/ui-gift.webp", "Daily tasks", "daily"]]
	var row: Control = null
	for i in recs.size():
		if i % 2 == 0:
			row = _line(vb, 66)
		var x := 16.0 + (i % 2) * 184.0
		np("art/menu/card.png", Vector2(x, 0), Vector2(174, 66), 20, row)
		TopBar.pic(recs[i][0], Vector2(x + 12, 12), Vector2(42, 42), row)
		lbl(row, TopBar.short(stat(recs[i][2])), Vector2(x + 62, 10), Vector2(104, 26), 20, INK, 0, Color.BLACK, HORIZONTAL_ALIGNMENT_LEFT)
		lbl(row, recs[i][1], Vector2(x + 62, 36), Vector2(106, 18), 12, SOFT, 0, Color.BLACK, HORIZONTAL_ALIGNMENT_LEFT)
	_line(vb, 14)
