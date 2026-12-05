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

# ---------------------------------------------------------------- yard builds: inside his camera view, close to the factory
# every build faces the camera (front = +z)
func gate_wall() -> void:   # 1: wooden fence round the yard
	for z in range(-58, -40, 2):
		P("Prop_WoodenFence_Single", Vector3(-5.4, 0, z), 90, 1.0, {})
		P("Prop_WoodenFence_Single", Vector3(5.4, 0, z), 90, 1.0, {})

func tank() -> void:   # 2: water tank behind the factory plot, left, above the roof line
	var x := -4.4
	var z := -62.0
	for d in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		box(Vector3(x + d.x * 0.8, 4.0, z + d.y * 0.8), Vector3(0.22, 8.0, 0.22), "#6a6f76")
	box(Vector3(x, 3.0, z + 0.8), Vector3(1.8, 0.12, 0.12), "#6a6f76")
	box(Vector3(x, 6.0, z + 0.8), Vector3(1.8, 0.12, 0.12), "#6a6f76")
	cyl(Vector3(x, 8.9, z), 1.4, 2.0, "#5a8fbf", null, 0.3)
	cyl(Vector3(x, 10.0, z), 1.5, 0.18, "#3d6688", null, 0.3)

func godown() -> void:   # 3: store room left of the factory, door to the camera
	var g := Node3D.new()
	g.position = Vector3(-5.0, 0, -56.6)
	g.scale = Vector3.ONE * 0.62
	root.add_child(g)
	var T := {"0": "#8a5a34", "1": "#f1dcb8"}
	P("Wall_Plaster_Window_Wide_Round", Vector3(-2, 0, 2), 0, 1.0, T, g)
	P("Window_Wide_Round1", Vector3(-2, 0, 2), 0, 1.0, {"0": "#8a5a34"}, g)
	P("Wall_Plaster_Door_Round", Vector3(0, 0, 2), 0, 1.0, T, g)
	P("Door_1_Round", Vector3(-0.53, 0, 1.95), 0, 1.0, {"0": "#8a5a34"}, g)
	P("Wall_Plaster_Window_Wide_Round", Vector3(2, 0, 2), 0, 1.0, T, g)
	P("Window_Wide_Round1", Vector3(2, 0, 2), 0, 1.0, {"0": "#8a5a34"}, g)
	for xx in [-2.0, 0.0, 2.0]:
		P("Wall_Plaster_Straight", Vector3(xx, 0, -2), 180, 1.0, T, g)
	for zz in [-1.0, 1.0]:
		P("Wall_Plaster_Straight", Vector3(3, 0, zz), 90, 1.0, T, g)
		P("Wall_Plaster_Straight", Vector3(-3, 0, zz), -90, 1.0, T, g)
	P("Roof_RoundTiles_6x4", Vector3(0, 3.12, 0), 0, 1.0, {"0": "#8a5a34", "1": "#3f7f9a"}, g)
	P("Roof_Front_Brick6", Vector3(0, 3.12, 2), 0, 1.0, T, g)
	P("Roof_Front_Brick6", Vector3(0, 3.12, -2), 180, 1.0, T, g)
	for k in 3:
		P("Crate_Wooden", Vector3(-2.2 + k * 0.9, 0, 3.0), k * 20.0, 0.9, {}, g)

const BOXC := ["#d8322a", "#f0b62a", "#2f6fd0", "#2f9a55", "#e0602a"]
func cracker_box(pos: Vector3, c: int, par: Node3D, s := 1.0) -> void:
	box(pos, Vector3(0.62, 0.36, 0.44) * s, BOXC[c % BOXC.size()], par)
	box(pos + Vector3(0, 0.0, 0.225 * s), Vector3(0.44, 0.16, 0.02) * s, "#fff2c8", par)

func drying_yard() -> void:   # 4: cracker boxes out in the sun on low wooden racks, both sides
	for side in [-1, 1]:
		var g := Node3D.new()
		g.position = Vector3(side * 2.7, 0, -47.2)
		root.add_child(g)
		box(Vector3(0, 0.12, 0), Vector3(2.4, 0.08, 1.6), "#a8743e", g)
		for lx in [-1.0, 1.0]:
			for lz in [-0.65, 0.65]:
				box(Vector3(lx, 0.06, lz), Vector3(0.12, 0.12, 0.12), "#7a5230", g)
		var k := 0
		for row in 2:
			for col in 3:
				var h := 1 + (k * 7 + (1 if side > 0 else 0)) % 2
				for lvl in h:
					cracker_box(Vector3(-0.7 + col * 0.7, 0.36 + lvl * 0.37, -0.4 + row * 0.75), k + lvl + (2 if side > 0 else 0), g)
				k += 1

func packing_shed() -> void:   # 5: open packing shed right of the factory, facing the camera
	var g := Node3D.new()
	g.position = Vector3(4.8, 0, -56.4)
	root.add_child(g)
	P("Stall_Empty", Vector3(0, 0, 0), 0, 1.15, {}, g)
	P("Table_Large", Vector3(0, 0, 1.6), 0, 0.7, {}, g)
	for k in 4:
		cracker_box(Vector3(-0.6 + k * 0.42, 0.95, 1.6), k, g, 0.6)
	for k in 3:
		cracker_box(Vector3(1.3, 0.18 + k * 0.37, 1.0), k + 2, g)

func tea_stall() -> void:   # 6: workers' tea cart, left of the yard
	var g := Node3D.new()
	g.position = Vector3(-3.6, 0, -51.4)
	g.rotation_degrees.y = 25
	root.add_child(g)
	P("Stall_Cart_Empty", Vector3.ZERO, 0, 1.0, {}, g)
	P("Pot_1", Vector3(-0.3, 0.95, 0.1), 0, 0.9, {}, g)
	for k in 3:
		P("Mug", Vector3(0.2 + k * 0.26, 0.95, 0.2), 0, 1.1, {}, g)
	P("Stool", Vector3(0.6, 0, 1.4), 0, 0.9, {}, g)
	P("Stool", Vector3(-0.6, 0, 1.5), 0, 0.9, {}, g)

func temple() -> void:   # 7: small shrine, right of the yard
	var g := Node3D.new()
	g.position = Vector3(3.6, 0, -51.2)
	g.rotation_degrees.y = -25
	g.scale = Vector3.ONE * 0.9
	root.add_child(g)
	box(Vector3(0, 0.2, 0), Vector3(1.6, 0.4, 1.6), "#e9e2d0", g)
	box(Vector3(0, 1.05, 0), Vector3(1.1, 1.3, 1.1), "#f7f1e4", g)
	box(Vector3(0, 0.95, 0.57), Vector3(0.5, 0.8, 0.04), "#8a2a1a", g)
	P("Roof_Tower_RoundTiles", Vector3(0, 1.7, 0), 0, 0.36, {"1": "#e8a23a"}, g)
	P("Flower_3_Group", Vector3(-0.6, 0.4, 0.8), 0, 0.6, {}, g)
	P("Flower_3_Group", Vector3(0.6, 0.4, 0.8), 0, 0.6, {}, g)

func loading() -> void:   # 8: cart loaded with cracker boxes, front right
	var g := Node3D.new()
	g.position = Vector3(3.3, 0, -44.2)
	g.rotation_degrees.y = 200
	g.scale = Vector3.ONE * 0.75
	root.add_child(g)
	P("Prop_Wagon", Vector3.ZERO, 0, 1.0, {}, g)
	for k in 5:
		cracker_box(Vector3(-0.45 + (k % 3) * 0.6, 0.98 + (k / 3) * 0.38, -0.2), k, g, 0.9)

func lights() -> void:   # 9: Diwali lanterns + flower bushes
	for p in [Vector3(-2.2, 0, -53.6), Vector3(2.2, 0, -53.6), Vector3(-1.3, 0, -45.0), Vector3(1.3, 0, -45.0)]:
		P("lantern_standing", p, 0, 0.75, {})
	for p in [Vector3(-5.0, 0, -45.5), Vector3(5.0, 0, -48.6), Vector3(-2.0, 0, -49.6), Vector3(2.0, 0, -49.6)]:
		P("Bush_Common_Flowers", p, 0, 0.8, {})

func decor() -> void:   # always there: a pretty green plot from day one
	cyl(Vector3(-3.1, 0.05, -44.2), 1.1, 0.06, "#4aa3d8")
	for k in 10:
		var a := k * TAU / 10.0
		P("Pebble_Round_1" if k % 2 == 0 else "Rock_Medium_1", Vector3(-3.1 + cos(a) * 1.15, 0, -44.2 + sin(a) * 1.15), k * 40.0, 0.26 if k % 2 else 0.85, {})
	P("Bench", Vector3(0.6, 0, -43.4), -10, 0.85, {})
	for p in [Vector3(-5.2, 0, -52), Vector3(5.3, 0, -53), Vector3(-4.9, 0, -47.6), Vector3(4.9, 0, -46.0), Vector3(-4.8, 0, -40), Vector3(4.6, 0, -40.5)]:
		P("Bush_Common_Flowers", p, 0, 0.8, {})
	for k in 8:
		P(["Flower_3_Group", "Flower_4_Group"][k % 2], Vector3(-4.4 + k * 1.25, 0, -41.6 - (k % 3) * 0.4), k * 50.0, 0.6, {})
	for p in [Vector3(-7.0, 0, -59), Vector3(7.0, 0, -60), Vector3(-7.6, 0, -50), Vector3(7.6, 0, -49)]:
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
	fn.frequency = 0.02
	nt.noise = fn
	var gr := Gradient.new()
	gr.set_color(0, Color("#4f8a37"))
	gr.set_color(1, Color("#79b04e"))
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
	var B := [gate_wall, tank, godown, drying_yard, packing_shed, tea_stall, temple, loading, lights]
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
