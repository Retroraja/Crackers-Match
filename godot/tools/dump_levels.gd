# dev (5 Dec): dump the final level list (Levels.all()) as JSON for board checks
extends SceneTree
func _init() -> void:
	var L: Array = Levels.all()
	var out := []
	for o in L:
		out.append({"name": o.name, "moves": o.moves, "colors": o.colors, "rows": o.rows, "goal": o.get("goal", {}), "luck": o.get("luck", 0)})
	var f := FileAccess.open("/tmp/levels.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(out))
	f.close()
	print("dumped ", out.size())
	quit()
