# dev (5 Dec): CONCEPT for the new Area 1 = a cracker factory yard (instead of the long street).
# Builds the yard from our 3D kit on top of the Area 1 ground and renders one picture per stage.
# -- --stages=0,3,6,9,10 --p=x,y,z --l=x,y,z --fov=52 --w=1080 --h=2338 --out=/tmp/dir
extends Node

const FZ := -57.2   # factory centre (z); it faces +z (towards the camera)
var st: Street
var root: Node3D
var M := {}

func V3(s: String) -> Vector3:
	var a := s.split(",")
	return Vector3(float(a[0]), float(a[1]), float(a[2]))

func P(n: String, pos: Vector3, rot_deg := 0.0, s := 1.0, tint := {}, par: Node3D = null) -> MeshInstance3D:
	var mi := st.piece(n)
	for si in tint:
		var base := mi.mesh.surface_get_material(int(si))
		if base:
			mi.set_surface_override_material(int(si), st._tinted(base, tint[si]))
	mi.position = pos
	mi.rotation_degrees.y = rot_deg
	mi.scale = Vector3.ONE * s
	(par if par else root).add_child(mi)
	return mi

func mat(c: String, rough := 0.8, metal := 0.0) -> StandardMaterial3D:
	if not M.has(c + str(metal)):
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(c)
		m.roughness = rough
		m.metallic = metal
		M[c + str(metal)] = m
	return M[c + str(metal)]

func box(pos: Vector3, size: Vector3, c: String, par: Node3D = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	mi.mesh = b
	mi.material_override = mat(c)
	mi.position = pos
	(par if par else root).add_child(mi)
	return mi

func cyl(pos: Vector3, r: float, h: float, c: String, par: Node3D = null, metal := 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var b := CylinderMesh.new()
	b.top_radius = r
	b.bottom_radius = r
	b.height = h
	mi.mesh = b
	mi.material_override = mat(c, 0.5, metal)
	mi.position = pos
	(par if par else root).add_child(mi)
	return mi

func sign_board(pos: Vector3, w: float, par: Node3D = null) -> void:
	var g := Node3D.new()
	g.position = pos
	(par if par else root).add_child(g)
	var b := P("Floor_WoodDark", Vector3.ZERO, 0, 1.0, {}, g)
	b.rotation_degrees.x = 90
	b.scale = Vector3(w * 0.55, 1, 0.33)
	var q := QuadMesh.new()
	q.size = Vector2(w, w / 4.0)
	var mi := MeshInstance3D.new()
	mi.mesh = q
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://street/art/board3.png")
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.3
	mi.material_override = m
	mi.position = Vector3(0, 0, 0.04)
	g.add_child(mi)

# ---------------------------------------------------------------- the factory
const BR := {"0": "#7a3e26", "2": "#e9d2b0"}
const WIN := {"0": "#7a3e26"}
func factory(broken: bool) -> void:
	var g := Node3D.new()
	g.position = Vector3(0, 0, FZ)
	root.add_child(g)
	var floors := 2
	for f in floors:
		var y := f * 3.12
		for i in 3:
			var x := -2.0 + i * 2.0
			if broken and ((f == 0 and i == 1 and false) or (f == 1 and i == 1)):
				continue   # holes in the old walls
			var wn := "Wall_UnevenBrick_Door_Round" if (f == 0 and i == 1) else "Wall_UnevenBrick_Window_Wide_Round"
			P(wn, Vector3(x, y, 2), 0, 1.0, BR, g)
			P("Wall_UnevenBrick_Straight", Vector3(x, y, -2), 180, 1.0, BR, g)
		for z in [-1.0, 1.0]:
			if broken and f == 1:
				continue
			P("Wall_UnevenBrick_Straight", Vector3(3, y, z), 90, 1.0, BR, g)
			P("Wall_UnevenBrick_Straight", Vector3(-3, y, z), -90, 1.0, BR, g)
		for c in [[3, 2, 0], [-3, 2, 90], [3, -2, -90], [-3, -2, 180]]:
			P("Corner_Exterior_Brick", Vector3(c[0], y, c[1]), c[2], 1.0, {"0": "#e9d2b0"}, g)
	if broken:
		# old, falling apart: no roof, a few beams, bricks and vines
		for x in [-2.0, 1.0]:
			var bm := box(Vector3(x, 6.0, 0), Vector3(0.3, 0.3, 4.4), "#4a3020", g)
			bm.rotation_degrees.x = 8.0 if x < 0.0 else -10.0
		box(Vector3(0, 6.1, 1.9), Vector3(6.2, 0.3, 0.3), "#4a3020", g).rotation_degrees.z = 4
		for k in 8:
			P("Prop_Brick%d" % (k % 4 + 1), Vector3(-2.8 + k * 0.8, 0, 2.8 + (k % 3) * 0.4), k * 37.0, 1.3, {}, g)
		P("Prop_Vine1", Vector3(-3.05, 0.2, 0), -90, 1.6, {}, g)
		P("Prop_Vine2", Vector3(2, 0.2, 2.05), 0, 1.6, {}, g)
		P("Prop_Vine1", Vector3(-2, 3.3, 2.05), 0, 1.3, {}, g)
		box(Vector3(0, 1.3, 2.2), Vector3(1.8, 0.15, 0.1), "#5a4030", g).rotation_degrees.z = 12
		box(Vector3(0.1, 1.0, 2.22), Vector3(1.7, 0.15, 0.1), "#5a4030", g).rotation_degrees.z = -10
		return
	g.queue_free()
	_real_factory(true)

func _real_factory(on: bool) -> void:
	var top: Node3D = st.N.get(158)
	if top == null:
		return
	top.visible = on
	for n in top.find_children("*", "Node3D", true, false):
		n.visible = on

# ---------------------------------------------------------------- yard builds (5 Dec polish: real kit textures, no plain blocks)
# camera is centred (x = 0). Visible half-width on a tall phone ~0.22 x depth. Usable band: z -45 .. -60.
var KM := {}
func kmat(n: String, tri := 0.5, tint := "") -> StandardMaterial3D:
	var key := n + str(tri) + tint
	if not KM.has(key):
		var m: StandardMaterial3D = load("res://street/kit/mat_%s.tres" % n).duplicate()
		m.uv1_triplanar = true
		m.uv1_scale = Vector3.ONE * tri
		if tint != "":
			m.albedo_color = Color(tint)
		KM[key] = m
	return KM[key]

func kbox(pos: Vector3, size: Vector3, n: String, par: Node3D = null, tri := 0.5, tint := "") -> MeshInstance3D:
	var mi := box(pos, size, "#ffffff", par)
	mi.material_override = kmat(n, tri, tint)
	return mi

func kcyl(pos: Vector3, r: float, h: float, n: String, par: Node3D = null, tri := 0.5, tint := "") -> MeshInstance3D:
	var mi := cyl(pos, r, h, "#ffffff", par)
	mi.material_override = kmat(n, tri, tint)
	return mi

func gold() -> StandardMaterial3D:
	if not M.has("gold"):
		var m := StandardMaterial3D.new()
		m.albedo_color = Color("#e8b440")
		m.metallic = 0.85
		m.roughness = 0.3
		M["gold"] = m
	return M["gold"]

var LBL := {}
func label_mat(i: int, top := false) -> StandardMaterial3D:
	var key := ("t" if top else "f") + str(i)
	if not LBL.has(key):
		var img := Image.load_from_file(ProjectSettings.globalize_path("res://tools/pic/labels/%s%d.png" % ["top" if top else "box", i]))
		var m := StandardMaterial3D.new()
		m.albedo_texture = ImageTexture.create_from_image(img)
		m.roughness = 0.6
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		LBL[key] = m
	return LBL[key]

const BOXC := ["#ce2824", "#f0b21e", "#2868c8", "#289650", "#e26024"]
# a printed cracker box: coloured carton, our cracker picture on the front, lid stripe on top
func cracker_box(pos: Vector3, c: int, par: Node3D, s := 1.0, rot := 0.0) -> void:
	var g := Node3D.new()
	g.position = pos
	g.rotation_degrees.y = rot
	g.scale = Vector3.ONE * s
	par.add_child(g)
	var i := c % BOXC.size()
	var b := box(Vector3.ZERO, Vector3(0.64, 0.4, 0.46), BOXC[i], g)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(BOXC[i]).darkened(0.08)
	m.roughness = 0.65
	b.material_override = m
	for side in [1.0, -1.0]:
		var q := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(0.62, 0.38)
		q.mesh = qm
		q.material_override = label_mat(i)
		q.position = Vector3(0, 0, 0.232 * side)
		q.rotation_degrees.y = 0.0 if side > 0 else 180.0
		g.add_child(q)
	var t := MeshInstance3D.new()
	var tm := QuadMesh.new()
	tm.size = Vector2(0.62, 0.44)
	t.mesh = tm
	t.material_override = label_mat(i, true)
	t.position = Vector3(0, 0.202, 0)
	t.rotation_degrees.x = -90
	g.add_child(t)

func gate_wall() -> void:   # 1: ENTRANCE ARCH (thoranam) at the front of the yard
	var g := Node3D.new()
	g.position = Vector3(0, 0, -52.4)
	g.scale = Vector3(1.4, 1.08, 1.0)
	root.add_child(g)
	for x in [-2.3, 2.3]:
		kbox(Vector3(x, 0.25, 0), Vector3(0.95, 0.5, 0.95), "MI_RockTrim", g, 0.8)
		kbox(Vector3(x, 1.75, 0), Vector3(0.62, 2.5, 0.62), "MI_Brick", g, 0.7, "#f3e2c8")
		kbox(Vector3(x, 3.1, 0), Vector3(0.85, 0.22, 0.85), "MI_RockTrim", g, 0.8)
		# gold kalash on each pillar
		var k := MeshInstance3D.new()
		var sp := SphereMesh.new()
		sp.radius = 0.24
		sp.height = 0.42
		k.mesh = sp
		k.material_override = gold()
		k.position = Vector3(x, 3.42, 0)
		g.add_child(k)
		var kt := cyl(Vector3(x, 3.68, 0), 0.08, 0.16, "#ffffff", g)
		kt.material_override = gold()
	# carved top beam with a little gable
	kbox(Vector3(0, 3.05, 0), Vector3(4.2, 0.42, 0.5), "MI_WoodTrim", g, 0.6, "#a8522a")
	kbox(Vector3(0, 3.36, 0), Vector3(4.5, 0.12, 0.62), "MI_WoodTrim", g, 0.6, "#7a3a1c")
	# marigold garlands (3 swags) + mango-leaf toran along the beam
	var mo := StandardMaterial3D.new()
	mo.albedo_color = Color("#ff8a1a")
	mo.roughness = 0.75
	var my := StandardMaterial3D.new()
	my.albedo_color = Color("#ffc21a")
	my.roughness = 0.75
	var lf := StandardMaterial3D.new()
	lf.albedo_color = Color("#3f8a2a")
	lf.roughness = 0.6
	for sw in 3:
		var x0 := -2.0 + sw * 1.333
		for j in 15:
			var t := j / 14.0
			var bead := MeshInstance3D.new()
			var bs := SphereMesh.new()
			bs.radius = 0.075
			bs.height = 0.15
			bead.mesh = bs
			bead.material_override = mo if j % 2 == 0 else my
			bead.position = Vector3(x0 + t * 1.333, 2.82 - sin(t * PI) * 0.42, 0.27)
			g.add_child(bead)
	for j in 17:
		var leaf := MeshInstance3D.new()
		var ls := SphereMesh.new()
		ls.radius = 0.07
		ls.height = 0.34
		leaf.mesh = ls
		leaf.material_override = lf
		leaf.position = Vector3(-2.0 + j * 0.25, 2.66, 0.3)
		g.add_child(leaf)
	# hanging marigold strings on the pillars
	for x in [-2.0, 2.0]:
		for j in 9:
			var bead2 := MeshInstance3D.new()
			var b2 := SphereMesh.new()
			b2.radius = 0.07
			b2.height = 0.14
			bead2.mesh = b2
			bead2.material_override = mo if j % 2 == 0 else my
			bead2.position = Vector3(x, 2.75 - j * 0.15, 0.32)
			g.add_child(bead2)

func tank() -> void:   # 2: steel water tank on a frame, back left
	var g := Node3D.new()
	g.position = Vector3(-3.7, 0, -61.5)
	root.add_child(g)
	for d in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		kbox(Vector3(d.x * 0.8, 3.0, d.y * 0.8), Vector3(0.2, 6.0, 0.2), "MI_Trim_Metal", g, 1.0, "#8a8f96")
	for y in [1.6, 3.4, 5.2]:
		kbox(Vector3(0, y, 0.8), Vector3(1.8, 0.1, 0.1), "MI_Trim_Metal", g, 1.0, "#8a8f96")
		kbox(Vector3(0, y, -0.8), Vector3(1.8, 0.1, 0.1), "MI_Trim_Metal", g, 1.0, "#8a8f96")
	# ladder
	for x in [0.95, 1.25]:
		kbox(Vector3(x, 3.4, 0.9), Vector3(0.06, 6.8, 0.06), "MI_Trim_Metal", g, 1.0, "#6a6f76")
	for k in 14:
		kbox(Vector3(1.1, 0.4 + k * 0.45, 0.9), Vector3(0.32, 0.05, 0.05), "MI_Trim_Metal", g, 1.0, "#6a6f76")
	var tk := cyl(Vector3(0, 7.1, 0), 1.35, 2.1, "#ffffff", g)
	var tm := StandardMaterial3D.new()
	tm.albedo_color = Color("#9fb4c6")
	tm.metallic = 0.6
	tm.roughness = 0.35
	tk.material_override = tm
	for y in [6.3, 7.1, 7.9]:
		var rb := cyl(Vector3(0, y, 0), 1.38, 0.08, "#ffffff", g)
		rb.material_override = kmat("MI_Trim_Metal", 1.0, "#5c6770")
	var lid := MeshInstance3D.new()
	var cn := CylinderMesh.new()
	cn.top_radius = 0.15
	cn.bottom_radius = 1.45
	cn.height = 0.5
	lid.mesh = cn
	lid.material_override = kmat("MI_Trim_Metal", 1.0, "#5c6770")
	lid.position = Vector3(0, 8.4, 0)
	g.add_child(lid)

func godown() -> void:   # 3: brick store room left of the factory, door to the camera
	var g := Node3D.new()
	g.position = Vector3(-3.95, 0, -55.6)
	g.scale = Vector3.ONE * 0.42
	root.add_child(g)
	var T := {"0": "#6a3a22", "2": "#e9d2b0"}
	P("Wall_UnevenBrick_Window_Wide_Round", Vector3(-2, 0, 2), 0, 1.0, T, g)
	P("Window_Wide_Round1", Vector3(-2, 0, 2), 0, 1.0, {"0": "#6a3a22"}, g)
	P("Wall_UnevenBrick_Door_Round", Vector3(0, 0, 2), 0, 1.0, T, g)
	P("Door_1_Round", Vector3(-0.53, 0, 1.95), 0, 1.0, {"0": "#6a3a22"}, g)
	P("Wall_UnevenBrick_Window_Wide_Round", Vector3(2, 0, 2), 0, 1.0, T, g)
	P("Window_Wide_Round1", Vector3(2, 0, 2), 0, 1.0, {"0": "#6a3a22"}, g)
	for xx in [-2.0, 0.0, 2.0]:
		P("Wall_UnevenBrick_Straight", Vector3(xx, 0, -2), 180, 1.0, T, g)
	for zz in [-1.0, 1.0]:
		P("Wall_UnevenBrick_Straight", Vector3(3, 0, zz), 90, 1.0, T, g)
		P("Wall_UnevenBrick_Straight", Vector3(-3, 0, zz), -90, 1.0, T, g)
	for c in [[3, 2, 0], [-3, 2, 90], [3, -2, -90], [-3, -2, 180]]:
		P("Corner_Exterior_Brick", Vector3(c[0], 0, c[1]), c[2], 1.0, {"0": "#e9d2b0"}, g)
	P("Roof_RoundTiles_6x4", Vector3(0, 3.12, 0), 0, 1.0, {"0": "#6a3a22", "1": "#c0582e"}, g)
	P("Roof_Front_Brick6", Vector3(0, 3.12, 2), 0, 1.0, T, g)
	P("Roof_Front_Brick6", Vector3(0, 3.12, -2), 180, 1.0, T, g)
	P("Lantern_Wall", Vector3(-1.2, 2.2, 2.05), 0, 1.2, {}, g)
	for k in 2:
		P("Crate_Wooden", Vector3(1.6 + k * 0.95, 0, 3.0), k * 15.0, 0.95, {}, g)
	P("Bag", Vector3(-2.2, 0, 3.0), 0, 1.6, {}, g)
	P("Bag", Vector3(-1.6, 0, 3.2), 50, 1.5, {}, g)

func drying_yard() -> void:   # 4: printed cracker boxes on wooden racks, drying in the sun
	for side in [-1, 1]:
		var g := Node3D.new()
		g.position = Vector3(side * 1.05, 0, -49.2)
		g.rotation_degrees.y = side * -4.0
		root.add_child(g)
		kbox(Vector3(0, 0.3, 0), Vector3(1.9, 0.08, 1.2), "MI_WoodTrim", g, 0.8, "#b07a46")
		for lx in [-0.85, 0.85]:
			for lz in [-0.5, 0.5]:
				kbox(Vector3(lx, 0.14, lz), Vector3(0.1, 0.28, 0.1), "MI_WoodTrim", g, 0.8, "#7a5230")
		var k := 0
		for row in 2:
			for col in 3:
				cracker_box(Vector3(-0.6 + col * 0.6, 0.55, -0.27 + row * 0.55), k + (2 if side > 0 else 0), g, 0.85, (k * 13) % 9 - 4.0)
				k += 1
		cracker_box(Vector3(-0.3, 0.9, 0.0), 1 if side < 0 else 4, g, 0.85, 6)

func packing_shed() -> void:   # 5: open-front brick shed right of the factory, tiled roof, boxes on shelves
	var g := Node3D.new()
	g.position = Vector3(3.95, 0, -55.6)
	g.scale = Vector3.ONE * 0.42
	root.add_child(g)
	var T := {"0": "#6a3a22", "2": "#e9d2b0"}
	for xx in [-2.0, 0.0, 2.0]:
		P("Wall_UnevenBrick_Straight", Vector3(xx, 0, -2), 180, 1.0, T, g)
	for zz in [-1.0, 1.0]:
		P("Wall_UnevenBrick_Straight", Vector3(3, 0, zz), 90, 1.0, T, g)
		P("Wall_UnevenBrick_Straight", Vector3(-3, 0, zz), -90, 1.0, T, g)
	for x in [-3.0, 3.0]:
		P("Corner_Exterior_Brick", Vector3(x, 0, 2), 0 if x > 0 else 90, 1.0, {"0": "#e9d2b0"}, g)
	kbox(Vector3(0, 3.0, 2.0), Vector3(6.2, 0.3, 0.3), "MI_WoodTrim", g, 0.6, "#6a3a22")
	for x in [-1.0, 1.0]:
		kbox(Vector3(x, 1.5, 2.0), Vector3(0.22, 3.0, 0.22), "MI_WoodTrim", g, 0.6, "#6a3a22")
	P("Roof_RoundTiles_6x4", Vector3(0, 3.12, 0), 0, 1.0, {"0": "#6a3a22", "1": "#c0582e"}, g)
	P("Roof_Front_Brick6", Vector3(0, 3.12, 2), 0, 1.0, T, g)
	P("Roof_Front_Brick6", Vector3(0, 3.12, -2), 180, 1.0, T, g)
	# shelves with boxes inside (nothing pokes through)
	for y in [0.0, 1.1]:
		kbox(Vector3(0, 0.55 + y, -1.4), Vector3(5.4, 0.1, 0.9), "MI_WoodTrim", g, 0.6, "#a8743e")
		for k in 6:
			cracker_box(Vector3(-2.2 + k * 0.88, 0.82 + y, -1.4), k + int(y), g, 1.25)
	# packing table in front with boxes
	P("Table_Large", Vector3(0, 0, 2.9), 0, 1.0, {}, g)
	for k in 3:
		cracker_box(Vector3(-0.8 + k * 0.8, 1.15, 2.9), k + 1, g, 1.3, (k - 1) * 8.0)

func cabin() -> void:   # watchman's cabin at the yard front, right
	var g := Node3D.new()
	g.position = Vector3(3.2, 0, -46.4)
	g.rotation_degrees.y = -25
	g.scale = Vector3.ONE * 0.28
	root.add_child(g)
	var T := {"0": "#6a3a22", "1": "#f1dcb8"}
	P("Wall_Plaster_Window_Wide_Round", Vector3(-1, 0, 1.5), 0, 1.0, T, g)
	P("Window_Wide_Round1", Vector3(-1, 0, 1.5), 0, 1.0, {"0": "#6a3a22"}, g)
	P("Wall_Plaster_Door_Round", Vector3(1, 0, 1.5), 0, 1.0, T, g)
	P("Door_1_Round", Vector3(0.47, 0, 1.45), 0, 1.0, {"0": "#6a3a22"}, g)
	for xx in [-1.0, 1.0]:
		P("Wall_Plaster_Straight", Vector3(xx, 0, -1.5), 180, 1.0, T, g)
	for zz in [-0.5, 0.5]:
		P("Wall_Plaster_Straight", Vector3(2, 0, zz), 90, 1.0, T, g)
		P("Wall_Plaster_Straight", Vector3(-2, 0, zz), -90, 1.0, T, g)
	P("Roof_RoundTiles_4x4", Vector3(0, 3.12, 0), 0, 1.0, {"0": "#6a3a22", "1": "#c0582e"}, g)
	P("Roof_Front_Brick4", Vector3(0, 3.12, 1.5), 0, 1.0, T, g)
	P("Roof_Front_Brick4", Vector3(0, 3.12, -1.5), 180, 1.0, T, g)
	P("Lantern_Wall", Vector3(-0.2, 2.2, 1.55), 0, 1.3, {}, g)
	P("Chair_1", Vector3(-1.4, 0, 2.6), 20, 1.2, {}, g)

func tea_stall() -> void:   # 6: workers' tea cart with a striped awning, front left
	var g := Node3D.new()
	g.position = Vector3(-3.15, 0, -51.0)
	g.rotation_degrees.y = 28
	root.add_child(g)
	P("Stall_Cart_Empty", Vector3.ZERO, 0, 1.0, {}, g)
	P("Pot_1", Vector3(-0.35, 0.95, 0.1), 0, 1.0, {}, g)
	P("Cauldron", Vector3(0.35, 0.95, 0.0), 0, 0.5, {}, g)
	for k in 4:
		P("Mug", Vector3(-0.2 + k * 0.22, 0.95, 0.35), 0, 1.1, {}, g)
	P("Stool", Vector3(0.7, 0, 1.3), 0, 1.0, {}, g)
	P("Stool", Vector3(-0.5, 0, 1.5), 0, 1.0, {}, g)

func temple() -> void:   # 7: small white shrine on a stone base, gold top + bell, front right
	var g := Node3D.new()
	g.position = Vector3(3.15, 0, -50.4)
	g.rotation_degrees.y = -28
	root.add_child(g)
	kbox(Vector3(0, 0.18, 0), Vector3(1.9, 0.36, 1.9), "MI_RockTrim", g, 0.8)
	kbox(Vector3(0, 0.45, 0.95), Vector3(0.9, 0.18, 0.35), "MI_RockTrim", g, 0.8)
	kbox(Vector3(0, 1.25, 0), Vector3(1.25, 1.4, 1.25), "MI_Plaster", g, 0.7, "#fff8ea")
	kbox(Vector3(0, 1.15, 0.63), Vector3(0.55, 0.95, 0.04), "MI_WoodTrim", g, 0.8, "#9a2a18")
	kbox(Vector3(0, 2.0, 0), Vector3(1.45, 0.14, 1.45), "MI_RockTrim", g, 0.8)
	# stepped tower top (shikhara)
	for k in 4:
		var w := 1.15 - k * 0.24
		kbox(Vector3(0, 2.22 + k * 0.26, 0), Vector3(w, 0.26, w), "MI_Plaster", g, 0.7, "#ffe2b0" if k % 2 else "#fff8ea")
	var top := MeshInstance3D.new()
	var tsp := SphereMesh.new()
	tsp.radius = 0.16
	tsp.height = 0.3
	top.mesh = tsp
	top.material_override = gold()
	top.position = Vector3(0, 3.36, 0)
	g.add_child(top)
	var bell := cyl(Vector3(0.45, 1.85, 0.7), 0.07, 0.14, "#ffffff", g)
	bell.material_override = gold()
	P("Flower_3_Group", Vector3(-0.7, 0.36, 0.85), 0, 0.6, {}, g)
	P("Flower_3_Group", Vector3(0.7, 0.36, 0.85), 0, 0.6, {}, g)

func loading() -> void:   # 8: wagon loaded with printed boxes, front right (fully on screen)
	var g := Node3D.new()
	g.position = Vector3(-2.5, 0, -47.5)
	g.rotation_degrees.y = 165
	g.scale = Vector3.ONE * 0.72
	root.add_child(g)
	P("Prop_Wagon", Vector3.ZERO, 0, 1.0, {}, g)
	for k in 5:
		cracker_box(Vector3(-0.55 + (k % 3) * 0.6, 1.05 + (k / 3) * 0.42, -0.2), k, g, 0.95, (k * 11) % 7 - 3.0)

func lights() -> void:   # 9: Diwali lanterns + string lights on the arch + flower bushes
	for p in [Vector3(-1.4, 0, -54.4), Vector3(1.4, 0, -54.4), Vector3(-0.9, 0, -46.0), Vector3(0.9, 0, -46.0)]:
		P("lantern_standing", p, 0, 0.7, {})
	for p in [Vector3(4.6, 0, -47.0), Vector3(1.9, 0, -45.2)]:
		P("Bush_Common_Flowers", p, 0, 0.7, {})
	# diyas along the yard front
	var em := StandardMaterial3D.new()
	em.albedo_color = Color("#ffd27a")
	em.emission_enabled = true
	em.emission = Color("#ffb040")
	em.emission_energy_multiplier = 2.5
	for k in 9:
		var x := -2.0 + k * 0.5
		var d := cyl(Vector3(x, 0.06, -44.6), 0.09, 0.08, "#ffffff")
		d.material_override = kmat("MI_Brick", 1.0, "#c0582e")
		var fl := MeshInstance3D.new()
		var fs := SphereMesh.new()
		fs.radius = 0.04
		fs.height = 0.12
		fl.mesh = fs
		fl.material_override = em
		fl.position = Vector3(x, 0.17, -44.6)
		root.add_child(fl)

func decor() -> void:   # always there: grass tufts, flowers, trees framing the plot
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for k in 90:
		var x := rng.randf_range(-5.5, 5.5)
		var z := rng.randf_range(-60.0, -43.5)
		if absf(x) < 3.2 and z < -54.0:
			continue   # not on the factory plot
		P(["Grass_Common_Short", "Grass_Common_Short", "Clover_1", "Grass_Common_Short"][k % 4], Vector3(x, 0, z), rng.randf() * 360.0, rng.randf_range(0.45, 0.8), {})
	for p in [Vector3(-5.4, 0, -53), Vector3(5.5, 0, -53.5), Vector3(-4.8, 0, -48.5), Vector3(4.9, 0, -49.0)]:
		P("Bush_Common_Flowers", p, 0, 0.8, {})
	for k in 8:
		P(["Flower_3_Group", "Flower_4_Group"][k % 2], Vector3(-3.6 + k * 1.0, 0, -44.0 - (k % 3) * 0.35), k * 50.0, 0.55, {})
	for p in [Vector3(-7.0, 0, -59), Vector3(7.0, 0, -60), Vector3(-7.6, 0, -51), Vector3(7.6, 0, -50)]:
		P("CommonTree_%d" % (1 + int(absf(p.z)) % 5), p, p.z * 10.0, 1.0, {})

func plot_sign() -> void:   # before the factory: the plot is marked with pegs + rope and a sign
	var z0 := -59.0
	var z1 := -55.4
	for c in [Vector2(-3, z0), Vector2(3, z0), Vector2(-3, z1), Vector2(3, z1), Vector2(0, z1), Vector2(0, z0)]:
		box(Vector3(c.x, 0.3, c.y), Vector3(0.1, 0.6, 0.1), "#8a5a34")
	for e in [[Vector3(0, 0.5, z1), Vector3(6, 0.03, 0.03)], [Vector3(0, 0.5, z0), Vector3(6, 0.03, 0.03)],
			[Vector3(-3, 0.5, (z0 + z1) / 2), Vector3(0.03, 0.03, z1 - z0)], [Vector3(3, 0.5, (z0 + z1) / 2), Vector3(0.03, 0.03, z1 - z0)]]:
		box(e[0], e[1], "#f2e6c8")
	for x in [-1.5, 1.5]:
		box(Vector3(x, 1.2, -54.8), Vector3(0.18, 2.4, 0.18), "#6b4226")
	sign_board(Vector3(0, 2.1, -54.68), 3.6)
	# building materials waiting on the plot
	for k in 6:
		P("Prop_Brick%d" % (k % 4 + 1), Vector3(-2.2 + (k % 3) * 0.55, (k / 3) * 0.3, -57.4), k * 30.0, 1.4, {})
	for k in 4:
		var lg := cyl(Vector3(1.9, 0.18 + (k / 2) * 0.32, -57.6 + (k % 2) * 0.36), 0.17, 2.2, "#9a6a3c")
		lg.rotation_degrees.x = 90
		lg.rotation_degrees.y = 70
	P("Bag", Vector3(0.6, 0, -57.0), 0, 1.4, {})
	P("Bag", Vector3(0.1, 0, -57.4), 40, 1.3, {})

func ground() -> void:   # soft green lawn over the old sand clearing
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(30, 40)
	mi.mesh = pm
	var m := StandardMaterial3D.new()
	var nt := NoiseTexture2D.new()
	nt.width = 512
	nt.height = 512
	nt.seamless = true
	var fn := FastNoiseLite.new()
	fn.frequency = 0.035
	nt.noise = fn
	var gr := Gradient.new()
	gr.set_color(0, Color("#47812f"))
	gr.set_color(1, Color("#6fa646"))
	nt.color_ramp = gr
	m.albedo_texture = nt
	m.uv1_scale = Vector3(3, 3, 1)
	m.roughness = 1.0
	mi.material_override = m
	mi.position = Vector3(0, 0.03, -48)
	root.add_child(mi)
	# packed earth in front of the factory plot
	var dm := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 4.2
	cm.bottom_radius = 4.2
	cm.height = 0.02
	dm.mesh = cm
	dm.material_override = mat("#c2a27a", 1.0)
	dm.position = Vector3(0, 0.045, -55)
	dm.scale = Vector3(1, 1, 0.55)
	root.add_child(dm)

func build(stage: int) -> void:
	if root:
		root.queue_free()
		await get_tree().process_frame
	root = Node3D.new()
	st.add_child(root)
	# stone yard + road to the gate


	_real_factory(stage >= 10)
	ground()
	if stage < 10:
		plot_sign()
	# 5 Dec: arch dropped (his call) - build 1 = water tank; + watchman's cabin
	var B := [tank, godown, drying_yard, packing_shed, tea_stall, temple, cabin, loading, lights]
	for i in mini(stage, B.size()):
		B[i].call()
	decor()

func _ready() -> void:
	var a := {}
	for s in OS.get_cmdline_user_args():
		if s.begins_with("--") and "=" in s:
			a[s.substr(2, s.find("=") - 2)] = s.substr(s.find("=") + 1)
	RenderingServer.directional_shadow_atlas_set_size(8192, true)
	var sv := SubViewport.new()
	sv.size = Vector2i(int(a.get("w", 1080)), int(a.get("h", 2338)))
	sv.transparent_bg = true
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(sv)
	st = Street.new()
	st.sv = sv
	sv.add_child(st)
	await get_tree().process_frame
	st.sun.shadow_enabled = true
	if not a.has("evening"):
		# 5 Dec: bright daytime, not yellow
		st.sun.light_color = Color("#fff3e0")
		st.sun.light_energy = 1.05
		st.env.ambient_light_color = Color("#b8c8e8")
		st.env.ambient_light_energy = 0.6
		st.env.fog_light_color = Color("#cfe3f5")
	st.sun.directional_shadow_max_distance = 90
	st.skip_to(0)
	st.SHOW = false
	st.EM.clear()
	st.fx.clear()
	st.process_mode = Node.PROCESS_MODE_DISABLED
	# clear the old street things out of the factory yard (keep the forest behind)
	for n in st.find_children("*", "Node3D", true, false):
		var gp: Vector3 = (n as Node3D).global_position
		if n is MeshInstance3D and gp.z > -70 and gp.z < -14 and absf(gp.x) < 14 and gp.y < 20:
			if (n as MeshInstance3D).mesh is PlaneMesh or ((n as MeshInstance3D).mesh is QuadMesh and gp.y < 0.5):
				continue
			n.visible = false
	st.cam.fov = float(a.get("fov", 52))
	st.cam.position = V3(a.get("p", "0,12,-26"))
	st.cam.look_at(V3(a.get("l", "0,2,-56")), Vector3.UP)
	for sg in String(a.get("stages", "0,3,6,9,10")).split(","):
		await build(int(sg))
		if a.has("night"):
			st.night(float(a.night))
		for i in 4:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var img := sv.get_texture().get_image()
		var path := "%s/s%s.png" % [a.get("out", "/tmp"), sg]
		img.save_png(path)
		print("PIC saved ", path)
	get_tree().quit()
