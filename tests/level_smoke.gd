extends SceneTree
## Headless content validation for the single-haveli layout. Builds the mahal,
## checks every chapter anchor/spawn, verifies navigation and reports geometry.

var failures := 0
var _seen_spawns := {}


func _initialize() -> void:
	print("=== HAVELI CONTENT SMOKE TEST ===")
	var t0 := Time.get_ticks_msec()
	var data := Levels.build("mahal")
	var ms := Time.get_ticks_msec() - t0
	var root: Node3D = data["root"]
	get_root().add_child(root)
	var nav: NavigationRegion3D = null
	for child in root.get_children():
		if child is NavigationRegion3D:
			nav = child
	var polys := 0
	var verts := 0
	if nav != null and nav.navigation_mesh != null:
		verts = nav.navigation_mesh.vertices.size()
		polys = nav.navigation_mesh.get_polygon_count()
	var meshes := 0
	var tris := 0
	for n in root.find_children("*", "MeshInstance3D", true, false):
		meshes += 1
		var mi := n as MeshInstance3D
		if mi.mesh != null:
			tris += mi.mesh.get_faces().size() / 3
	var anchors: Dictionary = data["anchors"]
	print("  mahal build=%dms anchors=%d meshes=%d tris=%d nav_polys=%d nav_verts=%d" % [
		ms, anchors.size(), meshes, tris, polys, verts])
	if nav == null or polys == 0:
		_fail("mahal: navigation mesh is empty")
	if meshes == 0:
		_fail("mahal: no geometry")
	if anchors.size() < 100:
		_fail("mahal: expected 100+ anchors, found %d" % anchors.size())

	for i in ChapterDefs.count():
		var ch := ChapterDefs.get_chapter(i)
		var level := String(ch.get("level", ""))
		if level != "mahal":
			_fail("chapter %d uses level '%s' (expected mahal)" % [i, level])
			continue
		var spawn := String(ch.get("spawn", ""))
		if spawn.is_empty():
			_fail("ch%d has no spawn anchor" % i)
		elif not anchors.has(spawn):
			_fail("ch%d spawn anchor missing '%s'" % [i, spawn])
		elif _seen_spawns.has(spawn):
			_fail("ch%d reuses spawn '%s' (ch%d)" % [i, spawn, _seen_spawns[spawn]])
		else:
			_seen_spawns[spawn] = i
		for step in ch.get("steps", []):
			var t := String(step.get("type", ""))
			if t in ["reach", "talk", "interact"]:
				var target := String(step.get("target", ""))
				var count := int(step.get("count", 1))
				if count > 1:
					var found := 0
					for k in count:
						if anchors.has("%s%d" % [target, k + 1]):
							found += 1
					if found < count and not anchors.has(target):
						_fail("ch%d step %s missing %d anchors '%sN'" % [i, step.get("id", ""), count, target])
				elif not anchors.has(target):
					_fail("ch%d step %s missing anchor '%s'" % [i, step.get("id", ""), target])
			if t == "puzzle":
				var p := String(step.get("puzzle", ""))
				if p not in ["haveli_seal", "temple_idols", "school_bells"]:
					_fail("ch%d unknown puzzle %s" % [i, p])
			for act in step.get("on_complete", []):
				if String(act.get("action", "")) == "spawn":
					for an in act.get("at", []):
						if not anchors.has(String(an)):
							_fail("ch%d spawn action anchor missing '%s'" % [i, an])
		for pk in ch.get("pickups", []):
			if not anchors.has(String(pk[1])):
				_fail("ch%d pickup anchor missing '%s'" % [i, pk[1]])
		for np in ch.get("npcs", []):
			if not anchors.has(String(np[1])):
				_fail("ch%d npc anchor missing '%s'" % [i, np[1]])
		for en in ch.get("enemies", []):
			if not anchors.has(String(en[1])):
				_fail("ch%d enemy anchor missing '%s'" % [i, en[1]])
		var col: Array = ch.get("collectible", [])
		if col.size() == 2 and not anchors.has(String(col[1])):
			_fail("ch%d collectible anchor missing '%s'" % [i, col[1]])
	print("=== RESULT: %s (%d failures) ===" % ["PASS" if failures == 0 else "FAIL", failures])
	quit(1 if failures > 0 else 0)


func _fail(msg: String) -> void:
	failures += 1
	printerr("  FAIL: " + msg)
