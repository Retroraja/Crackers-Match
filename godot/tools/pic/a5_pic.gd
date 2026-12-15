# dev (8 Dec): Area 5 start picture - the old empty shop on a busy Madurai street, gopuram far behind, evening.
# -- --shot=/tmp/a5.png --w=1080 --h=2338 [--p=x,y,z --l=x,y,z --fov=50 --sky=belfast]
extends Node

func V3(s: String) -> Vector3:
	var a := s.split(",")
	return Vector3(float(a[0]), float(a[1]), float(a[2]))

var root: Node3D
var A := {}

func put(path: String, pos: Vector3, s := 1.0, rot_y := 0.0) -> Node3D:
	var full := path if path.begins_with("res://") else "res://art/%s.glb" % path
	var o: Node3D = (load(full) as PackedScene).instantiate()
	o.scale = Vector3.ONE * s
	o.rotation.y = rot_y
	o.position = pos
	root.add_child(o)
	return o

func person(kind: String, pos: Vector3, rot_y: float, anim := "idle") -> void:
	if A.has("nopeople"):
		return
	var o := put("a2/people/character-" + kind, pos, 2.5, rot_y)
	var ap: AnimationPlayer = o.find_child("AnimationPlayer", true, false)
	if ap and ap.has_animation(anim):
		ap.play(anim)
		ap.seek(0.4, true)

func _ready() -> void:
	var a := A
	for s in OS.get_cmdline_user_args():
		if s.begins_with("--") and "=" in s:
			a[s.substr(2, s.find("=") - 2)] = s.substr(s.find("=") + 1)
	RenderingServer.directional_shadow_atlas_set_size(8192, true)
	var sv := SubViewport.new()
	sv.size = Vector2i(int(a.get("w", 1080)), int(a.get("h", 2338)))
	sv.msaa_3d = Viewport.MSAA_4X
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(sv)
	root = Node3D.new()
	sv.add_child(root)
	# evening sky + warm low sun
	var env := Environment.new()
	var sky := Sky.new()
	var pm := ProceduralSkyMaterial.new()
	pm.sky_top_color = Color("#2a66cc")
	pm.sky_horizon_color = Color("#ffd2b0")
	pm.sky_curve = float(a.get("curve", 0.45))
	pm.ground_horizon_color = Color("#ffd2b0")
	pm.ground_bottom_color = Color("#7a5a50")
	pm.sun_angle_max = 8.0
	pm.energy_multiplier = float(a.get("skye", 1.0))
	sky.sky_material = pm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.sky_rotation = Vector3(0, deg_to_rad(float(a.get("skyr", 200))), 0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#dfe6f2")
	env.ambient_light_energy = float(a.get("amb", 0.75))
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = float(a.get("exp", 1.1))
	env.adjustment_enabled = true
	env.adjustment_saturation = float(A.get("sat", 1.2))
	env.adjustment_contrast = float(A.get("con", 1.12))
	env.fog_enabled = true
	env.fog_light_color = Color("#e4ecf6")
	env.fog_density = float(a.get("fog", 0.0008))
	env.ssao_enabled = true
	env.glow_enabled = true
	env.glow_intensity = 0.6
	var we := WorldEnvironment.new()
	we.environment = env
	root.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.light_color = Color("#fff0dc")
	sun.light_energy = float(a.get("sun", 1.6))
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 120
	sun.rotation = Vector3(deg_to_rad(-38), deg_to_rad(-55), 0)
	root.add_child(sun)
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.fov = float(a.get("fov", 50))
	cam.position = V3(a.get("p", "0.3,2.0,15.5"))
	cam.look_at(V3(a.get("l", "0,7.0,0")), Vector3.UP)
	cam.current = true
	if a.get("v", "1") == "3":
		build3()
	elif a.get("v", "1") == "2":
		build2()
	else:
		build()
	for i in 8:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := sv.get_texture().get_image()
	img.save_png(a.get("shot", "/tmp/a5.png"))
	print("PIC saved")
	get_tree().quit()

func build() -> void:
	put("a5/gen/m_road", Vector3.ZERO)
	put("a5/gen/m_old", Vector3.ZERO)
	put("a5/gen/m_row", Vector3.ZERO)
	put("a5/gen/m_board", Vector3(0, 3.76, 0.14))
	var sh := put("a2/gen/shutter", Vector3(0, 3.3, -0.12))
	sh.scale.y = 0.62           # half down
	put("a2/gen/wires", Vector3.ZERO)
	for x in [-26, -6, 14, 34]:
		put("a2/gen/pole", Vector3(x, 0.18, 3.0))
	# the temple tower far behind, over the roofs
	put("a5/gen/gopuram", Vector3(3.0, 0, -85), 1.2)
	# buildings behind the row
	var back := [["building-l", -30, -18], ["building-n", -15, -22], ["building-i", -8, -19], ["building-m", 14, -24], ["building-j", 24, -20], ["building-g", -22, -15], ["building-d", 30, -14]]
	for b in back:
		put("a2/city/" + b[0], Vector3(b[1], 0, b[2]), 9.0, PI)
	for t in [[-9.5, -13, 9.0], [16.5, -13.5, 9.5], [-24, -14, 8.5], [27, -13, 9.0]]:
		put("a2/nature/tree_palmTall", Vector3(t[0], 0, t[1]), t[2], t[0])
	for x in [-15, 15]:
		put("a2/roads/light-curved", Vector3(x, 0.18, 3.0), 9.5, 0.0)
	put("a2/gen/stall", Vector3(8.6, 0.18, 2.1), 1.0, 0.2)
	# dusty cartons in front of the old shop
	for p in [[-2.6, 0.38, 1.1, 0.3], [-1.9, 0.38, 1.4, 1.1], [2.4, 0.38, 1.2, 0.6]]:
		put("res://art/shop/cardboardBoxClosed.glb", Vector3(p[0], p[1], p[2]), 3.2, p[3])
	put("a2/gen/auto", Vector3(-4.8, 0.0, 5.2), 1.0, PI / 2 + 0.15)
	put("a2/gen/bike", Vector3(4.4, 0.0, 4.6), 1.0, 0.5)
	put("a2/gen/auto", Vector3(20, 0.0, 7.4), 1.0, PI / 2)
	person("female-a", Vector3(-9.2, 0.18, 1.6), 0.3)
	person("male-c", Vector3(-7.8, 0.18, 1.9), -0.5)
	person("female-c", Vector3(9.6, 0.18, 2.2), PI)
	person("worker", Vector3(8.0, 0.18, 1.2), 0.2)
	person("male-e", Vector3(13.8, 0.18, 1.5), 0.6)
	person("female-b", Vector3(-14, 0.18, 2.6), PI / 2, "walk")
	person("male-b", Vector3(-3, 0.18, 17.2), -PI / 2, "walk")

# v2 (8 Dec): traditional Madurai street seen down its length, our old tile-roof shop at the front left,
# the temple tower at the far end of the street
func build2() -> void:
	put("a5/gen/t_road", Vector3.ZERO)
	put("a5/gen/t_old", Vector3.ZERO)
	put("a5/gen/t_left", Vector3.ZERO)
	put("a5/gen/t_right", Vector3(0, 0, 10.5), 1.0, PI)
	put("a5/gen/t_bunting", Vector3.ZERO)
	put("a5/gen/gopuram", Vector3(float(A.get("gx", 150)), 0, float(A.get("gz", -35))), float(A.get("gs", 1.3)), -PI / 2 + 0.3)
	for x in [22, 52]:
		put("a2/gen/pole", Vector3(x, 0.18, 3.0))
	put("a2/gen/stall", Vector3(9.0, 0.18, 3.3), 1.0, 0.0)
	put("a2/gen/stall", Vector3(24.0, 0.18, 7.4), 1.0, PI)
	for p in [[-2.6, 0.75, 1.4, 0.3], [-1.9, 0.75, 1.7, 1.1], [2.6, 0.75, 1.3, 0.6]]:
		put("res://art/shop/cardboardBoxClosed.glb", Vector3(p[0], p[1], p[2]), 3.2, p[3])
	put("a2/gen/auto", Vector3(14, 0.0, 6.2), 1.0, 0.0)
	put("a2/gen/auto", Vector3(40, 0.0, 4.8), 1.0, PI)
	put("a2/gen/bike", Vector3(30, 0.0, 6.6), 1.0, 0.0)
	person("female-c", Vector3(18, 0.18, 5.2), PI / 2, "walk")
	person("worker", Vector3(23.5, 0.18, 6.2), PI / 2)
	person("male-e", Vector3(27, 0.18, 4.2), -PI / 2, "walk")
	person("female-b", Vector3(34, 0.18, 6.5), PI / 2, "walk")
	person("male-b", Vector3(46, 0.18, 4.0), -PI / 2, "walk")
	person("female-e", Vector3(55, 0.18, 6.0), PI / 2, "walk")

# v3 (8 Dec): facing our shop from across a wider street; the tower rises behind its roof
func build3() -> void:
	put("a5/gen/s_road", Vector3.ZERO)
	var stp := int(A.get("step", -1))
	put("a5/gen/s_old" if stp < 0 else "a5/gen/s_step%d" % stp, Vector3.ZERO)
	put("a5/gen/s_left", Vector3.ZERO)
	put("a5/gen/t_right", Vector3(0, 0, 17.0), 1.0, PI)
	put("a5/gen/s_bunting", Vector3.ZERO)
	put("a5/gen/gopuram", Vector3(float(A.get("gx", -38)), 0, float(A.get("gz", -78))), float(A.get("gs", 1.3)), 0.45)
	var back := [["building-l", -30, -18], ["building-m", 26, -22]]
	for b in back:
		put("a2/city/" + b[0], Vector3(b[1], 0, b[2]), 8.0, PI)
	var cm := StandardMaterial3D.new()
	cm.albedo_color = Color("#a8743f")
	cm.roughness = 0.9
	for p in ([] if stp >= 1 else [[-2.2, 0.55, 1.5, 0.3], [-1.5, 0.55, 1.8, 1.1], [0.9, 0.55, -1.6, 0.6], [2.2, 0.55, -2.8, 0.2]]):
		var o := put("res://art/shop/cardboardBoxClosed.glb", Vector3(p[0], p[1], p[2]), 3.0, p[3])
		for c in o.find_children("*", "MeshInstance3D", true, false):
			(c as MeshInstance3D).material_override = cm
	var lt := OmniLight3D.new()
	lt.light_color = Color("#ffd2a0")
	lt.light_energy = float(A.get("inl", 1.6)) * (2.2 if stp >= 7 else 1.0)
	lt.omni_range = 6.0
	lt.position = Vector3(0.5, 2.6, -1.8)
	root.add_child(lt)
	put("a2/gen/stall", Vector3(8.5, 0.18, 3.6), 1.0, 0.0)
	if stp >= 10 and A.get("dots", "0") == "1":
		fireworks()   # old dot test; the game uses the title's SpriteFw bursts (art/fx/fw_*.png)
	put("a2/gen/auto", Vector3(-9, 0.0, 9.0), 1.0, 0.2)
	put("a2/gen/auto", Vector3(18, 0.0, 6.0), 1.0, PI)
	person("female-c", Vector3(9.5, 0.18, 4.2), -0.4)
	person("worker", Vector3(7.6, 0.18, 4.4), 0.6)
	person("male-e", Vector3(-7.5, 0.18, 3.6), 0.3)
	person("female-b", Vector3(14, 0.18, 9.5), PI / 2, "walk")
	person("male-b", Vector3(-14, 0.18, 7.5), -PI / 2, "walk")

func fireworks() -> void:
	var cols := [Color("#ff4060"), Color("#ffd040"), Color("#40c0ff"), Color("#70ff90"), Color("#ff80e0")]
	var spots := [Vector3(-26, 38, -40), Vector3(22, 42, -45), Vector3(-30, 22, -35), Vector3(28, 26, -38)]
	for si in spots.size():
		var c: Color = cols[si % cols.size()]
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = c
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = 3.0
		var sm := SphereMesh.new()
		sm.radius = 0.25
		sm.height = 0.5
		sm.material = m
		for i in 70:
			var dir := Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)).normalized()
			for t in [0.4, 0.55, 0.7, 0.85, 1.0]:
				var mi := MeshInstance3D.new()
				mi.mesh = sm
				mi.position = spots[si] + dir * 6.5 * t
				mi.scale = Vector3.ONE * (0.9 - t * 0.6)
				root.add_child(mi)
