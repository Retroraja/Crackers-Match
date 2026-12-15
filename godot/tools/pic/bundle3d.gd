# 13 Dec: high-resolution 3D Colour Matchbox (the colourful bundle) for store icons.
#   godot --path . tools/pic/bundle3d.tscn -- --size=1400 --shot=/tmp/bundle.png
extends Node
var a := {}
func mat(c: Color, rough := 0.3, metal := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	m.clearcoat_enabled = metal == 0.0
	m.clearcoat = 1.0
	m.clearcoat_roughness = 0.08
	return m
func _ready() -> void:
	for s in OS.get_cmdline_user_args():
		if s.begins_with("--") and "=" in s:
			a[s.substr(2, s.find("=") - 2)] = s.substr(s.find("=") + 1)
	var N := int(a.get("size", 1400))
	var sv := SubViewport.new()
	sv.size = Vector2i(N, N)
	sv.transparent_bg = true
	sv.msaa_3d = Viewport.MSAA_8X
	sv.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(sv)
	var e := Environment.new()
	e.background_mode = Environment.BG_CLEAR_COLOR
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.75, 0.78, 0.9)
	e.ambient_light_energy = 0.45
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	e.tonemap_exposure = 1.0
	var sky := Sky.new()
	var psm := ProceduralSkyMaterial.new()
	psm.sky_top_color = Color(0.55, 0.7, 1.0)
	psm.sky_horizon_color = Color(1.0, 0.92, 0.75)
	psm.ground_bottom_color = Color(0.25, 0.18, 0.12)
	psm.ground_horizon_color = Color(0.9, 0.8, 0.6)
	sky.sky_material = psm
	e.sky = sky
	e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	e.adjustment_enabled = true
	e.adjustment_saturation = 1.15
	var we := WorldEnvironment.new()
	we.environment = e
	sv.add_child(we)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-40, -30, 0)
	key.light_energy = 1.5
	key.shadow_enabled = true
	sv.add_child(key)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-15, 40, 0)
	fill.light_energy = 0.8
	fill.light_color = Color(0.8, 0.9, 1.0)
	sv.add_child(fill)
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-10, 160, 0)
	rim.light_energy = 1.6
	rim.light_color = Color(1.0, 0.9, 0.7)
	sv.add_child(rim)
	var cam := Camera3D.new()
	cam.fov = 28
	cam.position = Vector3(0, 1.15, 4.4)
	sv.add_child(cam)
	cam.look_at(Vector3(0, 0.05, 0))
	var n := Node3D.new()
	sv.add_child(n)
	var r := 0.19
	var ring := r * 2.02
	var H := 1.4
	# around the centre: front-left green, front blue, front-right red, back-right orange, back pink, back-left yellow
	var cols := [Color("#0fb846"), Color("#1446e8"), Color("#e8101e"), Color("#ff7a00"), Color("#e81fb0"), Color("#ffc800")]
	var angs := [210.0, 270.0, 330.0, 30.0, 90.0, 150.0]
	var pos := [Vector2.ZERO]
	var cc := [Color("#e8101e")]
	for i in 6:
		var ang := deg_to_rad(angs[i])
		pos.append(Vector2(cos(ang), -sin(ang)) * ring)
		cc.append(cols[i])
	for i in pos.size():
		var t := Node3D.new()
		t.position = Vector3(pos[i].x, 0, pos[i].y)
		n.add_child(t)
		var m := mat(cc[i])
		var cy := CylinderMesh.new()
		cy.top_radius = r
		cy.bottom_radius = r
		cy.height = H - 0.06
		cy.radial_segments = 64
		var mi := MeshInstance3D.new()
		mi.mesh = cy
		mi.material_override = m
		t.add_child(mi)
		# rounded top and bottom edges
		for sy in [1.0, -1.0]:
			var tor := TorusMesh.new()
			tor.inner_radius = r - 0.06
			tor.outer_radius = r
			tor.rings = 64
			tor.ring_segments = 24
			var tm := MeshInstance3D.new()
			tm.mesh = tor
			tm.material_override = m
			tm.position.y = sy * (H / 2 - 0.03)
			t.add_child(tm)
			var cap := CylinderMesh.new()
			cap.top_radius = r - 0.03
			cap.bottom_radius = r - 0.03
			cap.height = 0.06
			cap.radial_segments = 64
			var cm := MeshInstance3D.new()
			cm.mesh = cap
			cm.material_override = m
			cm.position.y = sy * (H / 2 - 0.03)
			t.add_child(cm)
	# gold band around the bundle
	var gold := mat(Color("#ffc640"), 0.3, 0.85)
	var band := CylinderMesh.new()
	band.top_radius = ring + r + 0.035
	band.bottom_radius = ring + r + 0.035
	band.height = 0.2
	band.radial_segments = 128
	var bm := MeshInstance3D.new()
	bm.mesh = band
	bm.material_override = gold
	bm.position.y = -0.05
	n.add_child(bm)
	for sy in [1.0, -1.0]:
		var lip := TorusMesh.new()
		lip.inner_radius = ring + r + 0.005
		lip.outer_radius = ring + r + 0.055
		lip.rings = 128
		var lm := MeshInstance3D.new()
		lm.mesh = lip
		lm.material_override = gold
		lm.position.y = -0.05 + sy * 0.085
		n.add_child(lm)
	# fuse: a twisted cream rope from the centre tube
	var rope := mat(Color("#d9d2c0"), 0.6)
	var rope2 := mat(Color("#7d7468"), 0.6)
	var fuse := Node3D.new()
	fuse.position = Vector3(0, H / 2, 0)
	n.add_child(fuse)
	for k in 14:
		var sp := SphereMesh.new()
		sp.radius = 0.04
		sp.height = 0.08
		var sm := MeshInstance3D.new()
		sm.mesh = sp
		sm.material_override = rope if k % 2 == 0 else rope2
		var tt := k / 13.0
		sm.position = Vector3(0.12 * tt * tt, 0.035 + tt * 0.36, -0.04 * tt)
		fuse.add_child(sm)
	n.rotation_degrees.y = float(a.get("spin", 0))
	for i in 6:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	sv.get_texture().get_image().save_png(a.get("shot", "/tmp/bundle.png"))
	print("PIC saved")
	get_tree().quit()
