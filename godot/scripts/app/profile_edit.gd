# 1 Dec: Edit Profile card (from the Profile page "Edit" button): name box (max 14, simple bad-word block),
# 18 cine-style cartoon heroes (some locked: level / area / trophy steps), 4 frame colours (trophy steps), Save.
# Choice lives in S.avatar / S.frame / S.name (+ S.name_set = 1 so Google Play's name no longer overwrites it);
# the whole save goes to the cloud as before. Only ready-made pictures (tools/pic/avatar_build.py) + labels.
extends Control
class_name ProfileEdit

# key, name, unlock: [] free, ["lv", n] reach level n, ["area", n] finish area n, ["tro", n] trophy steps
const AV := [
	["kabaddi", "Kabaddi Champ", []], ["comedy", "Comedy Friend", []], ["auto_driver", "Auto Hero", []], ["belle", "Village Belle", []],
	["police", "Police Officer", ["lv", 10]], ["heroine", "Dancing Heroine", ["lv", 15]], ["college", "College Hero", ["lv", 20]],
	["village_head", "Village Head", ["lv", 25]], ["mother", "Amma", ["lv", 30]], ["army", "Army Officer", ["lv", 40]],
	["spy", "Spy Agent", ["lv", 50]], ["thatha", "Thatha", ["lv", 60]], ["angry_young", "Angry Young Man", ["lv", 70]],
	["villain", "Stylish Villain", ["lv", 80]], ["king", "Royal King", ["area", 2]], ["robot", "Robot Hero", ["area", 3]],
	["don", "The Don", ["tro", 15]], ["mass_hero", "Mass Hero", ["tro", 25]],
]
const FR := [["gold", []], ["silver", ["tro", 5]], ["ruby", ["tro", 12]], ["emerald", ["tro", 20]]]
const IN := 15.0 / 132.0
const BAD := ["fuck", "shit", "bitch", "bastard", "dick", "pussy", "cunt", "whore", "slut", "sex", "porn", "nigg",
	"rape", "asshole", "otha", "punda", "sunni", "thevdiya", "lavda", "chutiya", "madarchod", "bhenchod", "gandu"]

var app
var pick_av := ""
var pick_fr := ""
var name_box: LineEdit
var cells := {}
var fcells := {}

# ---------------------------------------------------------------- shared: draw the chosen face in any frame
static func face(parent: Control, S: Dictionary, pos: Vector2, size: float, av := "", fr := "") -> Control:
	var c := Control.new()
	c.position = pos
	c.size = Vector2(size, size)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(c)
	var a: String = av if av != "" else str(S.get("avatar", "kabaddi"))
	var f: String = fr if fr != "" else str(S.get("frame", "gold"))
	var o := size * IN - 1.0
	TopBar.pic("art/avatars/a_%s.png" % a, Vector2(o, o), Vector2(size - 2 * o, size - 2 * o), c)
	TopBar.pic("art/avatars/frame_%s.png" % f, Vector2.ZERO, Vector2(size, size), c)
	return c

static func need_ok(app, need: Array) -> bool:
	if need.is_empty():
		return true
	var v := 0
	match str(need[0]):
		"lv":
			v = int(app.S.lv)
		"area":
			v = maxi(0, int(app.S.get("area", 1)) - 1)
		"tro":
			for t in app.S.get("tro", {}).values():
				v += int(t)
	return v >= int(need[1])

static func need_txt(need: Array) -> String:
	match str(need[0]):
		"lv":
			return "Level %d" % int(need[1])
		"area":
			return "Area %d" % int(need[1])
	return "%d trophies" % int(need[1])

# ---------------------------------------------------------------- card
func _lbl(parent: Control, t: String, pos: Vector2, sz: Vector2, fs: int, col: Color, outline := 0, ocol := Color.BLACK) -> Label:
	var l := TopBar.label(fs, col, outline, ocol)
	l.text = t
	l.position = pos
	l.size = sz
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	parent.add_child(l)
	return l

func build(a) -> void:
	app = a
	size = Vector2(390, 844)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.04, 0.11, 0.7)
	dim.position = Vector2(0, -600)
	dim.size = Vector2(390, 2044)
	add_child(dim)
	MenuUI.np("art/menu/card.png", Vector2(12, 40), Vector2(366, 770), 20, self)
	_lbl(self, "Edit Profile", Vector2(12, 52), Vector2(366, 36), 28, Color8(16, 39, 80))
	var x := Control.new()
	x.position = Vector2(326, 50)
	x.size = Vector2(40, 40)
	add_child(x)
	TopBar.pic("art/menu/back.png", Vector2.ZERO, Vector2(40, 40), x)
	app.tap(x, close)
	# name
	_lbl(self, "Name", Vector2(28, 98), Vector2(70, 44), 18, Color8(120, 85, 45))
	name_box = LineEdit.new()
	name_box.position = Vector2(98, 98)
	name_box.size = Vector2(262, 44)
	name_box.max_length = 14
	name_box.alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_box.add_theme_font_override("font", WebLayout.font("TitanOne"))
	name_box.add_theme_font_size_override("font_size", 20)
	name_box.add_theme_color_override("font_color", Color8(16, 39, 80))
	name_box.add_theme_color_override("caret_color", Color8(16, 39, 80))
	for st in ["normal", "focus"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color8(255, 250, 238)
		sb.border_color = Color8(232, 176, 48) if st == "focus" else Color8(214, 190, 150)
		sb.set_border_width_all(3)
		sb.set_corner_radius_all(14)
		name_box.add_theme_stylebox_override(st, sb)
	add_child(name_box)
	# heroes
	_lbl(self, "Choose your hero", Vector2(12, 150), Vector2(366, 28), 19, Color8(16, 39, 80))
	for i in AV.size():
		var e: Array = AV[i]
		var cell := Control.new()
		cell.position = Vector2(29 + (i % 5) * 68, 182 + (i / 5) * 76)
		cell.size = Vector2(64, 64)
		add_child(cell)
		cells[e[0]] = cell
		app.tap(cell, func(): _pick_av(e))
	# frames
	_lbl(self, "Frame", Vector2(12, 490), Vector2(366, 28), 19, Color8(16, 39, 80))
	for i in FR.size():
		var e: Array = FR[i]
		var cell := Control.new()
		cell.position = Vector2(43 + i * 80, 522)
		cell.size = Vector2(64, 64)
		add_child(cell)
		fcells[e[0]] = cell
		app.tap(cell, func(): _pick_fr(e))
	# preview + save
	var sv := Control.new()
	sv.position = Vector2(60, 734)
	sv.size = Vector2(270, 56)
	add_child(sv)
	MenuUI.np("art/menu/btn_green.png", Vector2.ZERO, sv.size, 20, sv)
	_lbl(sv, "Save", Vector2(0, -1), sv.size, 24, Color.WHITE, 6, Color(0.1, 0.25, 0.05))
	app.tap(sv, _save)

func open() -> void:
	pick_av = str(app.S.get("avatar", "kabaddi"))
	pick_fr = str(app.S.get("frame", "gold"))
	name_box.text = str(app.S.get("name", "Guest"))
	visible = true
	_draw_cells()

func close() -> void:
	name_box.release_focus()
	DisplayServer.virtual_keyboard_hide()
	visible = false

func _draw_cells() -> void:
	for e in AV:
		_cell(cells[e[0]], e, true)
	for e in FR:
		_cell(fcells[e[0]], e, false)
	var pv: Control = get_node_or_null("pv")
	if pv:
		pv.free()
	pv = face(self, app.S, Vector2(195 - 54, 610), 108, pick_av, pick_fr)
	pv.name = "pv"

func _cell(cell: Control, e: Array, is_av: bool) -> void:
	for c in cell.get_children():
		c.free()
	var ok := need_ok(app, e[2] if is_av else e[1])
	var on: bool = (pick_av if is_av else pick_fr) == e[0]
	if on:
		var glow := TopBar.pic("art/menu/circle.png", Vector2(-6, -6), Vector2(76, 76), cell)
		glow.modulate = Color(1, 0.85, 0.3)
	var f := face(cell, app.S, Vector2.ZERO, 64, e[0] if is_av else pick_av, pick_fr if is_av else e[0])
	if not ok:
		f.modulate = Color(0.42, 0.42, 0.48)
		TopBar.pic("art/menu/lock.png", Vector2(20, 12), Vector2(24, 26), cell)
		_lbl(cell, need_txt(e[2] if is_av else e[1]), Vector2(-6, 40), Vector2(76, 20), 11, Color.WHITE, 4, Color(0.1, 0.1, 0.2))

func _pick_av(e: Array) -> void:
	if not need_ok(app, e[2]):
		app.sfx.play("ui_tab", 0.3)
		app.toast28("%s unlocks at %s" % [e[1], need_txt(e[2])])
		return
	app.sfx.play("ui_tab", 0.6)
	pick_av = e[0]
	_draw_cells()

func _pick_fr(e: Array) -> void:
	if not need_ok(app, e[1]):
		app.sfx.play("ui_tab", 0.3)
		app.toast28("This frame unlocks at %s" % need_txt(e[1]))
		return
	app.sfx.play("ui_tab", 0.6)
	pick_fr = e[0]
	_draw_cells()

static func clean_ok(t: String) -> bool:
	var s := t.to_lower().replace(" ", "").replace("0", "o").replace("1", "i").replace("3", "e").replace("@", "a").replace("$", "s")
	for w in BAD:
		if s.contains(w):
			return false
	return true

func _save() -> void:
	var t := name_box.text.strip_edges()
	if t.length() < 2:
		app.toast28("Please type a name")
		return
	if not clean_ok(t):
		app.toast28("Please pick another name")
		return
	app.sfx.play("ui_tab", 0.8)
	app.S.name = t
	app.S.name_set = 1
	app.S.avatar = pick_av
	app.S.frame = pick_fr
	app.save()
	if app.cloud:
		app.cloud.push.call_deferred()
	close()
	app.home_ui.top.set_face()
	app.home_ui.menu.refresh_profile()
	app.toast28("Profile saved!")
