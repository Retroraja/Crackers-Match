extends Node
# 12 Dec: Tamil Nadu map story (Area 4 end -> Area 5 start): the lorry drives from Chennai (GHILLI) to Madurai (MERSAL).
# v2: faceted relief (Western Ghats, Nilgiris, Eastern hills), rivers, villages, paddy fields, beach + surf, boats,
# asphalt road with a gold trail, a detailed Indian lorry built here (cab, grille, chrome, 6 wheels, painted body, tarp).
# Still:  godot --path . tools/pic/tnmap.tscn -- --t=0.45 --shot=/tmp/tn.png
# Film:   ... -- --frames=225 --out=/tmp/fr/        (frames f0000.jpg ...)
# Map data: tools/pic/tnmap.json (1 unit = 0.1 degree, x = east, z = south, centre 78.4E 10.9N)

var A := {}
var M := {}
var root: Node3D
var cam: Camera3D
var sv: SubViewport
var lorry: Node3D
var wheels: Array = []
var glow: MeshInstance3D
var roadp: Array = []
var roadL := 0.0
var trail: MeshInstance3D
var tn: PackedVector2Array
var tn_in: PackedVector2Array
var edges: Array = []
const TOP := 0.6
const C0 := Vector2(78.4, 10.9)

# ---------------------------------------------------------------- helpers
func V3(s: String) -> Vector3:
	var p := s.split(",")
	return Vector3(float(p[0]), float(p[1]), float(p[2]))

func ll(lon: float, lat: float) -> Vector2:
	return Vector2((lon - C0.x) * 10.0, -(lat - C0.y) * 10.0)

func mat(c: String, rough := 0.8, emit := 0.0, metal := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(c)
	m.roughness = rough
	m.metallic = metal
	if emit > 0.0:
		m.emission_enabled = true
		m.emission = Color(c)
		m.emission_energy_multiplier = emit
	return m

func box(parent: Node3D, size: Vector3, pos: Vector3, m: Material, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = m
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi

func cyl(parent: Node3D, r: float, h: float, pos: Vector3, m: Material, rot := Vector3.ZERO, seg := 24) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = h
	cm.radial_segments = seg
	cm.rings = 1
	mi.mesh = cm
	mi.material_override = m
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi

func put(path: String, pos: Vector3, h := 1.0, rot_y := 0.0) -> Node3D:
	var o: Node3D = (load("res://art/%s.glb" % path) as PackedScene).instantiate()
	root.add_child(o)
	var bb := AABB()
	var first := true
	for mi in o.find_children("*", "MeshInstance3D", true, false):
		var b: AABB = (mi as MeshInstance3D).global_transform * (mi as MeshInstance3D).get_aabb()
		bb = b if first else bb.merge(b)
		first = false
	var s: float = h / maxf(bb.size.y, 0.001)
	o.scale = Vector3.ONE * s
	o.rotation.y = rot_y
	o.position = pos - Vector3(0, bb.position.y * s, 0)
	return o

func slab(poly: PackedVector2Array, top: float, depth: float, m: Material) -> void:
	var c := CSGPolygon3D.new()
	var p2 := PackedVector2Array()
	for v in poly:
		p2.append(Vector2(v.x, -v.y))
	c.polygon = p2
	c.depth = depth
	c.material = m
	c.rotation.x = -PI / 2
	c.position.y = top
	root.add_child(c)

func ring(k: String, i := 0) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in M[k][i]:
		out.append(Vector2(p[0], p[1]))
	return out

func city2(n: String) -> Vector2:
	return Vector2(M.cities[n][0], M.cities[n][1])

func city(n: String) -> Vector3:
	var p := city2(n)
	return Vector3(p.x, ground(p.x, p.y), p.y)

func label(txt: String, pos: Vector3, size := 96, col := "#ffffff", off := 0.0) -> void:
	var l := Label3D.new()
	l.text = txt
	l.font = load("res://fonts/LilitaOne.ttf")
	l.font_size = size
	l.outline_size = int(size * 0.28)
	l.outline_modulate = Color("#3a1d0e")
	l.modulate = Color(col)
	l.pixel_size = float(A.get("lps", 0.024))
	if A.has("frames"):
		l.fixed_size = true
		l.pixel_size = float(A.get("fps_px", 0.0002))
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.offset = Vector2(0, off)
	l.position = pos
	root.add_child(l)

# ---------------------------------------------------------------- relief
# hills: lon, lat, radius (deg), height (units)
const HILLS := [
	[76.75, 11.42, 0.32, 4.2], [76.95, 11.25, 0.22, 2.6], [77.0, 10.42, 0.28, 3.4], [77.45, 10.25, 0.26, 3.2],
	[77.3, 9.75, 0.22, 2.8], [77.3, 9.25, 0.22, 2.7], [77.35, 8.8, 0.2, 2.4], [77.5, 8.45, 0.16, 1.8],
	[77.1, 10.85, 0.18, 1.6], [78.2, 11.8, 0.18, 2.0], [78.35, 11.35, 0.12, 1.5], [78.75, 12.55, 0.2, 1.7],
	[78.05, 12.45, 0.3, 0.9], [77.75, 11.9, 0.2, 1.1], [79.0, 12.25, 0.12, 0.8], [77.9, 10.35, 0.12, 0.9]]

func dist_edge(p: Vector2) -> float:
	var d := 1e9
	for e in edges:
		var q := Geometry2D.get_closest_point_to_segment(p, e[0], e[1])
		d = minf(d, p.distance_squared_to(q))
	return sqrt(d)

var hcache := {}
func hraw(x: float, z: float) -> float:
	var h := 0.0
	for hl in HILLS:
		var c := ll(hl[0], hl[1])
		var r: float = hl[2] * 10.0
		var d2 := (x - c.x) * (x - c.x) + (z - c.y) * (z - c.y)
		h += hl[3] * float(A.get("hs", 1.8)) * exp(-d2 / (r * r))
	h += 0.12 * sin(x * 0.9 + z * 0.4) * cos(z * 0.7 - x * 0.3)
	return h

func ground(x: float, z: float) -> float:
	var key := Vector2i(int(round(x * 20.0)), int(round(z * 20.0)))
	if hcache.has(key):
		return hcache[key]
	var p := Vector2(x, z)
	var h := TOP
	if Geometry2D.is_point_in_polygon(p, tn):
		var de := dist_edge(p)
		h = TOP + maxf(0.0, hraw(x, z)) * smoothstep(0.0, 0.7, de)
	hcache[key] = h
	return h

func relief() -> void:
	# faceted height mesh: plains green, forest dark green on the hills, rock + grass on the tops
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var g := float(A.get("grid", 0.42))
	var x0 := -23.0
	var z0 := -29.0
	var nx := int(46.0 / g)
	var nz := int(60.0 / g)
	var H := {}
	for i in nx + 1:
		for j in nz + 1:
			var x := x0 + i * g
			var z := z0 + j * g
			H[Vector2i(i, j)] = Vector3(x, ground(x, z), z)
	for i in nx:
		for j in nz:
			var a: Vector3 = H[Vector2i(i, j)]
			var b: Vector3 = H[Vector2i(i + 1, j)]
			var c: Vector3 = H[Vector2i(i, j + 1)]
			var d: Vector3 = H[Vector2i(i + 1, j + 1)]
			for tri in [[a, c, b], [b, c, d]]:
				var cen: Vector3 = (tri[0] + tri[1] + tri[2]) / 3.0
				if not Geometry2D.is_point_in_polygon(Vector2(cen.x, cen.z), tn_in):
					continue
				var n: Vector3 = (tri[1] - tri[0]).cross(tri[2] - tri[0]).normalized()
				if n.y < 0:
					n = -n
				var h: float = cen.y - TOP
				var slope := 1.0 - n.y
				var nz2 := 0.5 + 0.5 * sin(cen.x * 1.7 + cen.z * 2.3) * cos(cen.z * 1.3 - cen.x * 0.8)
				var col: Color
				h /= float(A.get("hs", 1.8)) / 1.0
				if h < 0.35:
					col = Color("#78bd4f").lerp(Color("#93c95a"), nz2)
				elif h < 2.4:
					col = Color("#3f8f3e").lerp(Color("#2f7a37"), nz2).lerp(Color("#78bd4f"), clampf((0.9 - h) / 0.55, 0, 1))
				else:
					col = Color("#6f8a4a").lerp(Color("#8a7b62"), clampf(slope * 3.0, 0, 1))
				if h > 3.3:
					col = col.lerp(Color("#b8b0a0"), 0.5)
				st.set_color(col)
				st.set_normal(n)
				for v in tri:
					st.add_vertex(v)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 0.9
	mi.material_override = m
	root.add_child(mi)

# ---------------------------------------------------------------- ribbons (rivers, road)
func ribbon(pts: Array, w: float, lift: float, m: Material, from := 0.0, to := 1e9) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var acc := 0.0
	var any := false
	for i in pts.size() - 1:
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var l := a.distance_to(b)
		if acc + l < from or acc > to:
			acc += l
			continue
		acc += l
		var dirv := (b - a).normalized()
		var side := Vector3(-dirv.z, 0, dirv.x) * w * 0.5
		var ya := ground(a.x, a.z) + lift
		var yb := ground(b.x, b.z) + lift
		var a1 := Vector3(a.x, ya, a.z) + side
		var a2 := Vector3(a.x, ya, a.z) - side
		var b1 := Vector3(b.x, yb, b.z) + side
		var b2 := Vector3(b.x, yb, b.z) - side
		st.set_normal(Vector3.UP)
		for v in [a1, b1, a2, a2, b1, b2]:
			st.add_vertex(v)
		any = true
	var mi := MeshInstance3D.new()
	if any:
		mi.mesh = st.commit()
	if m is StandardMaterial3D:
		(m as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = m
	root.add_child(mi)
	return mi

func smooth_path(ps: Array, step := 0.25) -> Array:
	var c := Curve3D.new()
	for p in ps:
		c.add_point(Vector3(p.x, 0, p.y))
	for i in range(1, c.point_count - 1):
		var dv := (c.get_point_position(i + 1) - c.get_point_position(i - 1)) * 0.25
		c.set_point_in(i, -dv)
		c.set_point_out(i, dv)
	c.bake_interval = step
	return Array(c.get_baked_points())

# ---------------------------------------------------------------- the lorry (forward = -Z)
func make_lorry() -> Node3D:
	var L := Node3D.new()
	root.add_child(L)
	var body := Node3D.new()
	L.add_child(body)
	var paint := mat("#f2a516", 0.45)
	var paint2 := mat("#d6262b", 0.5)
	var green := mat("#1f8a4c", 0.5)
	var chrome := mat("#e6e9ee", 0.18, 0.0, 0.9)
	var black := mat("#1b1b1e", 0.7)
	var tyre := mat("#202024", 0.95)
	var glass := mat("#1d3550", 0.08, 0.0, 0.3)
	var wood := mat("#7a3e1d", 0.75)
	var tarp := mat("#2f6fb8", 0.85)
	var rope := mat("#f2d36b", 0.7)
	# chassis + fuel tank
	box(body, Vector3(0.78, 0.16, 3.0), Vector3(0, 0.42, 0.1), black)
	cyl(body, 0.13, 0.5, Vector3(0.5, 0.42, -0.35), chrome, Vector3(PI / 2, 0, 0))
	# wheels: front single, rear dual (tyre, rim, hub, nuts)
	for z in [-1.0, 0.85, 1.25]:
		for sx in [-1.0, 1.0]:
			var w := Node3D.new()
			w.position = Vector3(0.5 * sx, 0.31, z)
			body.add_child(w)
			var spin := Node3D.new()
			w.add_child(spin)
			cyl(spin, 0.31, 0.24, Vector3.ZERO, tyre, Vector3(0, 0, PI / 2), 28)
			cyl(spin, 0.19, 0.26, Vector3.ZERO, mat("#c9ccd2", 0.3, 0.0, 0.7), Vector3(0, 0, PI / 2), 20)
			cyl(spin, 0.07, 0.28, Vector3.ZERO, paint2, Vector3(0, 0, PI / 2), 12)
			for k in 6:
				var a := k * TAU / 6.0
				cyl(spin, 0.022, 0.285, Vector3(0, cos(a) * 0.12, sin(a) * 0.12), chrome, Vector3(0, 0, PI / 2), 6)
			wheels.append(spin)
	for z in [-1.0, 1.05]:
		for sx in [-1.0, 1.0]:
			box(body, Vector3(0.28, 0.05, 0.75 if z > 0 else 0.62), Vector3(0.5 * sx, 0.66, z), black)
	# cab: angled profile extruded across the width
	var cab := CSGPolygon3D.new()
	cab.polygon = PackedVector2Array([Vector2(1.62, 0.5), Vector2(1.62, 1.12), Vector2(1.5, 1.6), Vector2(1.38, 1.72),
		Vector2(0.72, 1.72), Vector2(0.72, 0.5)])
	cab.depth = 1.14
	cab.material = paint
	cab.rotation.y = PI / 2
	cab.position = Vector3(0.57, 0, 0)
	body.add_child(cab)
	# windscreen, side windows, stripes, mirrors, visor crown
	box(body, Vector3(1.0, 0.42, 0.04), Vector3(0, 1.38, -1.57), glass, Vector3(deg_to_rad(-20), 0, 0))
	for sx in [-1.0, 1.0]:
		box(body, Vector3(0.04, 0.36, 0.44), Vector3(0.575 * sx, 1.38, -1.05), glass)
		box(body, Vector3(0.03, 0.06, 0.9), Vector3(0.58 * sx, 1.0, -1.17), paint2)
		box(body, Vector3(0.03, 0.035, 0.9), Vector3(0.58 * sx, 0.93, -1.17), green)
		box(body, Vector3(0.22, 0.03, 0.03), Vector3(0.68 * sx, 1.42, -1.5), black)
		box(body, Vector3(0.05, 0.22, 0.14), Vector3(0.8 * sx, 1.36, -1.5), black)
	box(body, Vector3(1.2, 0.16, 0.22), Vector3(0, 1.8, -1.42), paint2)
	box(body, Vector3(1.22, 0.05, 0.24), Vector3(0, 1.72, -1.42), green)
	for k in 7:
		box(body, Vector3(0.07, 0.07, 0.02), Vector3(-0.48 + k * 0.16, 1.8, -1.535), mat(["#ffd54a", "#ffffff", "#2a9d5b"][k % 3], 0.4, 0.4))
	# grille, bumper, lights, plate
	box(body, Vector3(0.7, 0.3, 0.04), Vector3(0, 0.88, -1.64), chrome)
	for k in 5:
		box(body, Vector3(0.66, 0.025, 0.05), Vector3(0, 0.76 + k * 0.06, -1.655), black)
	box(body, Vector3(1.22, 0.14, 0.16), Vector3(0, 0.56, -1.66), chrome)
	for sx in [-1.0, 1.0]:
		cyl(body, 0.085, 0.06, Vector3(0.43 * sx, 0.9, -1.645), mat("#fff6d8", 0.2, 2.0), Vector3(PI / 2, 0, 0), 16)
		cyl(body, 0.05, 0.05, Vector3(0.36 * sx, 0.56, -1.75), mat("#ffd23a", 0.2, 1.4), Vector3(PI / 2, 0, 0), 12)
	box(body, Vector3(0.34, 0.1, 0.02), Vector3(0, 0.56, -1.745), mat("#ffd54a", 0.5))
	# cargo body: wood with painted panels and the shop name
	box(body, Vector3(1.2, 0.08, 2.3), Vector3(0, 0.56, 0.48), wood)
	for sx in [-1.0, 1.0]:
		box(body, Vector3(0.06, 0.62, 2.3), Vector3(0.6 * sx, 0.9, 0.48), wood)
		box(body, Vector3(0.02, 0.36, 2.0), Vector3(0.635 * sx, 0.92, 0.48), paint2)
		box(body, Vector3(0.022, 0.05, 2.2), Vector3(0.64 * sx, 1.16, 0.48), mat("#ffd54a", 0.5))
		box(body, Vector3(0.022, 0.05, 2.2), Vector3(0.64 * sx, 0.68, 0.48), mat("#ffd54a", 0.5))
		var sign := Label3D.new()
		sign.text = "GHILLI CRACKERS"
		sign.font = load("res://fonts/LilitaOne.ttf")
		sign.font_size = 64
		sign.outline_size = 10
		sign.outline_modulate = Color("#5a1208")
		sign.modulate = Color("#fff3c4")
		sign.pixel_size = 0.0042
		sign.position = Vector3(0.648 * sx, 0.93, 0.48)
		sign.rotation.y = PI / 2 * sx
		body.add_child(sign)
	box(body, Vector3(1.2, 0.62, 0.06), Vector3(0, 0.9, 1.62), wood)
	box(body, Vector3(1.0, 0.3, 0.02), Vector3(0, 0.95, 1.655), paint)
	var hn := Label3D.new()
	hn.text = "HORN OK PLEASE"
	hn.font = load("res://fonts/LilitaOne.ttf")
	hn.font_size = 48
	hn.outline_size = 8
	hn.outline_modulate = Color("#3a1d0e")
	hn.modulate = Color("#d6262b")
	hn.pixel_size = 0.0034
	hn.position = Vector3(0, 0.95, 1.668)
	body.add_child(hn)
	for sx in [-1.0, 1.0]:
		box(body, Vector3(0.12, 0.08, 0.03), Vector3(0.48 * sx, 0.62, 1.66), mat("#ff2a1a", 0.3, 1.6))
		box(body, Vector3(0.2, 0.28, 0.02), Vector3(0.5 * sx, 0.34, 1.5), paint2)
	# load: cracker boxes, tarp with ropes
	var cols := ["#e8402f", "#2a9d5b", "#ffd54a", "#7c3fc2", "#1f7fd6", "#ff8a1f"]
	for k in 9:
		box(body, Vector3(0.36, 0.2, 0.34), Vector3(-0.38 + (k % 3) * 0.38, 1.3, -0.45 + int(k / 3) * 0.75), mat(cols[k % 6], 0.6))
	box(body, Vector3(1.24, 0.3, 2.34), Vector3(0, 1.45, 0.48), tarp)
	box(body, Vector3(1.1, 0.08, 2.2), Vector3(0, 1.62, 0.48), tarp)
	for k in 5:
		box(body, Vector3(1.28, 0.025, 0.03), Vector3(0, 1.62, -0.45 + k * 0.46), rope)
		for sx in [-1.0, 1.0]:
			box(body, Vector3(0.03, 0.36, 0.03), Vector3(0.625 * sx, 1.44, -0.45 + k * 0.46), rope)
	box(body, Vector3(0.03, 0.025, 2.36), Vector3(0, 1.665, 0.48), rope)
	body.scale = Vector3.ONE * float(A.get("lscale", 1.0))
	return L

# ---------------------------------------------------------------- small things
func house(p: Vector3, s: float, rng: RandomNumberGenerator) -> void:
	var walls := ["#f4ead6", "#f6d7a7", "#e9c3c0", "#d8e6ef", "#fff3e0"]
	var roofs := ["#b84a2e", "#c7532f", "#9c3c25", "#7a7f88"]
	var n := Node3D.new()
	n.position = p
	n.rotation.y = rng.randf() * TAU
	root.add_child(n)
	var w := rng.randf_range(0.28, 0.42) * s
	var d := rng.randf_range(0.26, 0.36) * s
	var h := rng.randf_range(0.2, 0.3) * s
	box(n, Vector3(w, h, d), Vector3(0, h / 2, 0), mat(walls[rng.randi() % walls.size()], 0.85))
	var r := MeshInstance3D.new()
	var pm := PrismMesh.new()
	pm.size = Vector3(w * 1.15, h * 0.65, d * 1.12)
	r.mesh = pm
	r.material_override = mat(roofs[rng.randi() % roofs.size()], 0.8)
	r.position = Vector3(0, h + h * 0.32, 0)
	n.add_child(r)

func tower(p: Vector3, rng: RandomNumberGenerator) -> void:
	var cols := ["#e9e4da", "#d9dde3", "#f1e2c8", "#c9d3dd", "#e7d2c4"]
	var h := rng.randf_range(0.5, 1.4)
	var w := rng.randf_range(0.35, 0.55)
	var n := box(root, Vector3(w, h, w), p + Vector3(0, h / 2, 0), mat(cols[rng.randi() % cols.size()], 0.7))
	n.rotation.y = rng.randf() * PI
	for k in int(h / 0.18):
		box(n, Vector3(w + 0.01, 0.04, w + 0.01), Vector3(0, -h / 2 + 0.12 + k * 0.18, 0), mat("#4b6a88", 0.3))

func boat(p: Vector3, rot: float) -> void:
	var n := Node3D.new()
	n.position = p
	n.rotation.y = rot
	root.add_child(n)
	var hull := CSGPolygon3D.new()
	hull.polygon = PackedVector2Array([Vector2(-0.55, 0.12), Vector2(0.55, 0.12), Vector2(0.4, -0.06), Vector2(-0.4, -0.06)])
	hull.depth = 0.26
	hull.material = mat(["#e8402f", "#1f7fd6", "#2a9d5b", "#ffd54a"][int(abs(p.x * 7)) % 4], 0.6)
	hull.position.z = 0.13
	n.add_child(hull)
	box(n, Vector3(0.3, 0.16, 0.2), Vector3(-0.1, 0.2, 0), mat("#f4ead6", 0.7))
	box(n, Vector3(0.02, 0.5, 0.02), Vector3(0.15, 0.37, 0), mat("#6b4a2a"))

# ---------------------------------------------------------------- scene
func _ready() -> void:
	for s in OS.get_cmdline_user_args():
		if s.begins_with("--") and "=" in s:
			A[s.substr(2, s.find("=") - 2)] = s.substr(s.find("=") + 1)
	M = JSON.parse_string(FileAccess.get_file_as_string("res://tools/pic/tnmap.json"))
	RenderingServer.directional_shadow_atlas_set_size(8192, true)
	sv = SubViewport.new()
	sv.size = Vector2i(int(A.get("w", 1080)), int(A.get("h", 2338)))
	sv.msaa_3d = Viewport.MSAA_8X
	sv.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(sv)
	root = Node3D.new()
	sv.add_child(root)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#1b6c9a")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#e8eef8")
	env.ambient_light_energy = float(A.get("amb", 0.35))
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = float(A.get("exp", 0.6))
	env.adjustment_enabled = true
	env.adjustment_saturation = float(A.get("sat", 1.08))
	env.adjustment_contrast = float(A.get("con", 1.06))
	env.ssao_enabled = true
	env.glow_enabled = true
	env.glow_intensity = 0.4
	var we := WorldEnvironment.new()
	we.environment = env
	root.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.light_color = Color("#fff3e2")
	sun.light_energy = float(A.get("sun", 0.9))
	sun.shadow_enabled = true
	sun.shadow_bias = 0.03
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_max_distance = 140
	sun.rotation = Vector3(deg_to_rad(float(A.get("sunx", -38))), deg_to_rad(-35), 0)
	root.add_child(sun)
	cam = Camera3D.new()
	root.add_child(cam)
	cam.fov = float(A.get("fov", 40))
	cam.position = V3(A.get("p", "2.5,92,80"))
	cam.look_at(V3(A.get("l", "2.5,0,6")), Vector3.UP)
	cam.current = true
	build()
	print("BUILT")
	if A.has("near"):
		cam.position = lorry.position + V3(A.near)
		cam.look_at(lorry.position + Vector3(0, 0.6, 0), Vector3.UP)
	if A.has("frames"):
		await film()
		return
	for i in 10:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	sv.get_texture().get_image().save_png(A.get("shot", "/tmp/tn.png"))
	print("PIC saved")
	get_tree().quit()

func build() -> void:
	tn = ring("tn")
	tn_in = Geometry2D.offset_polygon(tn, -0.45)[0]
	for i in tn.size():
		edges.append([tn[i], tn[(i + 1) % tn.size()]])
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	# sea (glossy) + shallow water + surf along the coasts
	var sea := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(400, 400)
	sea.mesh = pm
	var sm := mat("#1786bd", 0.18)
	sm.metallic_specular = 0.9
	sea.material_override = sm
	sea.position.y = -0.4
	root.add_child(sea)
	for k in ["tn", "kl", "ap"]:
		var o := Geometry2D.offset_polygon(ring(k), 1.3)
		if o.size() > 0:
			slab(o[0], -0.36, 0.2, mat("#3fb2d8", 0.3))
		var o2 := Geometry2D.offset_polygon(ring(k), 0.45)
		if o2.size() > 0:
			slab(o2[0], -0.3, 0.2, mat("#bfe9f7", 0.4))
	# neighbour states: muted sand
	for k in ["kl", "ka", "ap"]:
		slab(ring(k), 0.3, 0.9, mat("#d2c193", 0.95))
		var inner := Geometry2D.offset_polygon(ring(k), -0.6)
		if inner.size() > 0:
			slab(inner[0], 0.33, 0.1, mat("#c6b585", 0.95))
	# Tamil Nadu: gold rim, beach, then the relief mesh
	var rim := Geometry2D.offset_polygon(tn, 0.35)
	slab(rim[0], TOP - 0.12, 1.2, mat("#f2b630", 0.4, 0.12))
	slab(tn, TOP, 1.4, mat("#ecd9a2", 0.9))
	slab(tn_in, TOP + 0.005, 0.1, mat("#78bd4f"))
	relief()
	# rivers: Kaveri, Vaigai, Thamirabarani
	var water := mat("#3aa7e0", 0.15, 0.25)
	ribbon(smooth_path([ll(77.78, 12.12), ll(77.75, 11.75), ll(77.95, 11.2), ll(78.35, 10.98), ll(78.7, 10.86), ll(79.2, 10.95), ll(79.55, 11.02), ll(79.85, 11.05)]), 0.36, 0.06, water)
	ribbon(smooth_path([ll(79.2, 10.95), ll(79.45, 10.75), ll(79.75, 10.6)]), 0.24, 0.06, water)
	ribbon(smooth_path([ll(77.45, 9.85), ll(77.8, 9.98), ll(78.12, 9.93), ll(78.5, 9.75), ll(78.9, 9.45), ll(79.05, 9.32)]), 0.26, 0.06, water)
	ribbon(smooth_path([ll(77.35, 8.75), ll(77.7, 8.72), ll(78.0, 8.7), ll(78.12, 8.65)]), 0.22, 0.06, water)
	# paddy fields: Kaveri delta and along the Vaigai
	var fields := ["#a8d65c", "#c2dd6a", "#8fcb53", "#d6d77a"]
	for k in 160:
		var c := ll(rng.randf_range(78.9, 79.8), rng.randf_range(10.35, 11.25))
		if k > 110:
			c = ll(rng.randf_range(77.9, 78.9), rng.randf_range(9.4, 10.0))
		if not Geometry2D.is_point_in_polygon(c, tn_in) or ground(c.x, c.y) > TOP + 0.3:
			continue
		var f := box(root, Vector3(rng.randf_range(0.5, 0.9), 0.03, rng.randf_range(0.4, 0.7)), Vector3(c.x, ground(c.x, c.y) + 0.02, c.y), mat(fields[rng.randi() % 4], 0.9))
		f.rotation.y = rng.randf_range(-0.3, 0.3)
	# the road: kerb, asphalt, centre dashes, gold trail behind the lorry
	var road := road_pts()
	roadp = road
	roadL = 0.0
	for i in road.size() - 1:
		roadL += road[i].distance_to(road[i + 1])
	ribbon(road, 0.72, 0.035, mat("#f3ead4", 0.9))
	ribbon(road, 0.62, 0.05, mat("#4a4d55", 0.85))
	var dsh := mat("#fff8e6", 0.6)
	var d := 0.0
	while d < roadL:
		ribbon(road, 0.07, 0.07, dsh, d, d + 0.18)
		d += 0.5
	trail = ribbon(road, 0.3, 0.09, mat("#ffcf3a", 0.4, 1.2), 0.0, 0.01)
	# trees: forests on the hills, palms + scattered trees on the plains
	var forest := ["a2/nature/tree_default", "a2/nature/tree_oak", "a2/nature/tree_detailed"]
	var plains := ["a2/nature/tree_palmTall", "a2/nature/tree_palm", "a2/nature/tree_palmDetailedTall", "a2/nature/tree_palmBend", "a2/nature/tree_detailed"]
	var road2: Array = []
	for i in range(0, road.size(), 3):
		road2.append(Vector2(road[i].x, road[i].z))
	var n := 0
	var tries := 0
	var want := int(A.get("trees", 420))
	while n < want and tries < 20000:
		tries += 1
		var p := Vector2(rng.randf_range(-22, 22), rng.randf_range(-28, 30))
		if not Geometry2D.is_point_in_polygon(p, tn_in):
			continue
		var gy := ground(p.x, p.y)
		var hill := gy - TOP > 1.2
		if not hill and rng.randf() < 0.55:
			continue
		var near := false
		for q in road2:
			if p.distance_to(q) < 1.0:
				near = true
				break
		for c in ["Chennai", "Madurai", "Coimbatore"]:
			if p.distance_to(city2(c)) < 3.0:
				near = true
		if near:
			continue
		var kind: String = forest[rng.randi() % forest.size()] if hill else plains[rng.randi() % plains.size()]
		put(kind, Vector3(p.x, gy, p.y), rng.randf_range(0.9, 1.6) if hill else rng.randf_range(1.0, 1.7), rng.randf() * TAU)
		n += 1
	# villages
	for k in 34:
		var c := Vector2(rng.randf_range(-20, 20), rng.randf_range(-26, 28))
		if not Geometry2D.is_point_in_polygon(c, tn_in) or ground(c.x, c.y) > TOP + 0.6:
			continue
		var near3 := false
		for q in road2:
			if c.distance_to(q) < 1.4:
				near3 = true
				break
		if near3:
			continue
		for j in rng.randi_range(4, 8):
			var q := c + Vector2(rng.randf_range(-0.8, 0.8), rng.randf_range(-0.8, 0.8))
			house(Vector3(q.x, ground(q.x, q.y), q.y), 1.0, rng)
	# towns around the cities
	for nm in ["Chennai", "Madurai", "Trichy", "Coimbatore"]:
		var cc := city2(nm)
		var cnt := 26 if nm in ["Chennai", "Madurai"] else 12
		for j in cnt:
			var a := rng.randf() * TAU
			var r := rng.randf_range(1.6, 3.2)
			var q := cc + Vector2(cos(a), sin(a)) * r
			if not Geometry2D.is_point_in_polygon(q, tn_in):
				continue
			var near2 := false
			for rp in road2:
				if q.distance_to(rp) < 0.8:
					near2 = true
					break
			if near2:
				continue
			if rng.randf() < 0.5:
				tower(Vector3(q.x, ground(q.x, q.y), q.y), rng)
			else:
				house(Vector3(q.x, ground(q.x, q.y), q.y), 1.3, rng)
	# boats
	for k in 12:
		var p := Vector2(rng.randf_range(20, 32), rng.randf_range(-30, 25))
		if k > 8:
			p = Vector2(rng.randf_range(8, 18), rng.randf_range(15, 22))
		var inside := false
		for kk in ["tn", "ap"]:
			var o := Geometry2D.offset_polygon(ring(kk), 1.6)
			if o.size() > 0 and Geometry2D.is_point_in_polygon(p, o[0]):
				inside = true
		if not inside:
			boat(Vector3(p.x, -0.3, p.y), rng.randf() * TAU)
	# Chennai shop, Madurai temple + ring, Coimbatore locked
	put("a2/gen/ghilli_new", city("Chennai") + Vector3(-2.2, 0, -0.8), 2.6, PI * 0.15)
	put("a5/gen/gopuram", city("Madurai"), 5.0, PI * 0.1)
	glow = MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 2.3
	tm.outer_radius = 2.6
	tm.rings = 64
	glow.mesh = tm
	glow.material_override = mat("#ffd54a", 0.3, 2.5)
	glow.position = city("Madurai") + Vector3(0, 0.1, 0)
	root.add_child(glow)
	cyl(root, 0.9, 0.25, city("Coimbatore") + Vector3(0, 0.12, 0), mat("#8d8d96", 0.6))
	label("CHENNAI", city("Chennai") + Vector3(-2.0, 7.0, 0), 110)
	label("GHILLI Crackers", city("Chennai") + Vector3(-2.0, 7.0, 0), 80, "#ffd54a", -125.0)
	label("MADURAI", city("Madurai") + Vector3(0, 10.0, 0), 120)
	label("MERSAL Crackers", city("Madurai") + Vector3(0, 10.0, 0), 80, "#ffd54a", -130.0)
	label("Coimbatore", city("Coimbatore") + Vector3(2.5, 3.6, 0), 76, "#d7d7df")
	label("?", city("Coimbatore") + Vector3(2.5, 3.6, 0), 90, "#d7d7df", -110.0)
	lorry = make_lorry()
	lorry_to(float(A.get("t", 0.45)))

func road_pts() -> Array:
	var ps := []
	for nm in ["Chennai", "Chengalpattu", "Villupuram", "Trichy", "Madurai"]:
		ps.append(city2(nm))
	return smooth_path(ps, 0.2)

func at_dist(pts: Array, d: float) -> Vector3:
	var acc := 0.0
	for i in pts.size() - 1:
		var l: float = pts[i].distance_to(pts[i + 1])
		if acc + l >= d:
			return pts[i].lerp(pts[i + 1], (d - acc) / max(l, 0.0001))
		acc += l
	return pts[pts.size() - 1]

func road_to(t: float) -> void:
	var m: Material = trail.material_override
	trail.queue_free()
	trail = ribbon(roadp, 0.3, 0.09, m, 0.0, maxf(0.01, t * (roadL - 2.9) - 0.8))

func lorry_to(t: float) -> void:
	var dd := clampf(t * (roadL - 2.9), 0.0, roadL)
	var lp := at_dist(roadp, dd)
	var a := at_dist(roadp, maxf(dd - 0.6, 0.0))
	var b := at_dist(roadp, minf(dd + 0.6, roadL))
	var y := ground(lp.x, lp.z) + 0.07
	lorry.position = Vector3(lp.x, y, lp.z)
	var dirv := b - a
	dirv.y = 0
	if dirv.length() > 0.001:
		lorry.look_at(lorry.position + dirv.normalized(), Vector3.UP)
	lorry.rotation.y += deg_to_rad(float(A.get("lrot", 0)))

func ease3(x: float) -> float:
	x = clampf(x, 0, 1)
	return x * x * (3 - 2 * x)

# the film: 0-1 s on Chennai; 1-4.6 s the lorry drives (camera follows, rising); 4.6-6 s Madurai glows, wide map
func film() -> void:
	var fps := int(A.get("fps", 30))
	var n := int(A.get("frames", 225))
	var out := String(A.get("out", "/tmp/fr/"))
	var wideP := V3(A.get("p", "2.5,92,80"))
	var wideL := V3(A.get("l", "2.5,0,6"))
	var ch := city("Chennai")
	var lastp := lorry.position
	for i in n:
		var ts := float(i) / fps
		var tr := ease3((ts - 1.0) / 3.6)
		road_to(tr)
		lorry_to(tr)
		var lp := lorry.position
		var spin := lp.distance_to(lastp) / 0.31
		lastp = lp
		for w in wheels:
			w.rotation.x -= spin
		var follP := lp + Vector3(1.5, 30, 26)
		var follL := lp + Vector3(0, 0, 1.5)
		var startP := ch + Vector3(-3, 14, 14)
		var startL := ch + Vector3(-3, 0, 2.5)
		var p: Vector3
		var l: Vector3
		if ts < 1.0:
			var u := ease3(ts / 1.0)
			p = startP.lerp(follP, u * 0.25)
			l = startL.lerp(follL, u * 0.25)
		elif ts < 4.6:
			var u := ease3((ts - 1.0) / 1.3)
			p = startP.lerp(follP, 0.25 + 0.75 * u)
			l = startL.lerp(follL, 0.25 + 0.75 * u)
		else:
			var u := ease3((ts - 4.6) / 1.4)
			p = follP.lerp(wideP, u)
			l = follL.lerp(wideL, u)
		cam.position = p
		cam.look_at(l, Vector3.UP)
		var arr := clampf((ts - 4.5) / 0.4, 0, 1)
		glow.scale = Vector3.ONE * (0.6 + 0.4 * arr + 0.08 * sin(ts * 7.0) * arr)
		(glow.material_override as StandardMaterial3D).emission_energy_multiplier = 0.5 + 3.0 * arr
		if i < int(A.get("from", 0)):
			continue
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		sv.get_texture().get_image().save_jpg("%sf%04d.jpg" % [out, i], 0.94)
	print("FILM done")
	get_tree().quit()
