extends "res://tools/qa/qa_base.gd"

## Piece 366: dumps Tallybrook Falls' static state (island children, FallsDress
## MultiMesh instances with full transforms and tints, new 366 nodes, colliders,
## pickups, finds, story, landmark), then a light overview of every other zone,
## so the pre-366 tree (60b1e09) and the 366 tree can be diffed line for line.
## Run WINDOWED: a headless dump reads MultiMesh transforms back as identity,
## so placement is proven windowed. Read-only; calls _complete() on its last
## line.
##
##   qa.ps1 -Out build/qa/366-dump-new -Scenario tools/qa/qa_366_dump.gd
## (the same probe is copied into the clean 60b1e09 extract for the old dump)

const NEW_NODES := ["FallsTwinCascade", "FallsSprayPlumes"]


func _r(v: float, d: int = 3) -> String:
	return ("%." + str(d) + "f") % v


func _v(v: Vector3, d: int = 3) -> String:
	return "%s,%s,%s" % [_r(v.x, d), _r(v.y, d), _r(v.z, d)]


func _hash_text(s: String) -> String:
	return "%08x%08x" % [s.hash() & 0xffffffff, (s.length() * 2654435761) & 0xffffffff]


func _layer_name(node: Node) -> String:
	var nm := String(node.name)
	return "@auto" if nm.begins_with("@") else nm


func _multimesh_hash(node: MultiMeshInstance3D, full: bool) -> String:
	var mm: MultiMesh = node.multimesh
	if mm == null:
		return "none"
	var parts: Array[String] = []
	for i in mm.instance_count:
		var xf := mm.get_instance_transform(i)
		if full:
			parts.append("%s|%s|%s|%s|%s" % [_v(xf.origin), _v(xf.basis.x), _v(xf.basis.y), _v(xf.basis.z), str(mm.get_instance_color(i)) if mm.use_colors else "w"])
		else:
			parts.append(_v(xf.origin))
	return "inst=%d hash=%s" % [mm.instance_count, _hash_text("\n".join(parts))]


func _scenario() -> void:
	await _skip_cinematic()
	await _wait_control()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.4)
	_ensure_playing()
	if is_instance_valid(game.hud):
		game.hud.visible = false
	if not await _go("falls"):
		_check(false, "the probe reaches Falls")
		return
	await _seconds(0.6)
	var island: Node3D = game.island
	var scenery: Node = null
	for child in island.get_children():
		if child.get_script() != null and String(child.get_script().resource_path).ends_with("storybook_scenery.gd"):
			scenery = child
	print("AUD366_ZONE zone=falls children=%d scenery_rng=%s" % [
		island.get_child_count(), str(int(scenery.rng.state)) if scenery != null else "-",
	])
	# Every direct child of the island, with auto-generated names normalised.
	var kids: Array[String] = []
	for child in island.get_children():
		var cname := String(child.name)
		if cname.begins_with("@"):
			cname = "@auto"
		kids.append("%s|%s|%d" % [cname, child.get_class(), child.get_child_count()])
	kids.sort()
	print("AUD366_CHILDREN count=%d hash=%s" % [kids.size(), _hash_text("\n".join(kids))])
	for line in kids:
		print("AUD366_CHILD " + line)
	# FallsDress children in detail (full MultiMesh transforms and tints).
	var pd: Node = island.get("falls_dress")
	if pd == null:
		pd = island.find_child("FallsDress", true, false)
	if pd != null:
		print("AUD366_DRESS node=%s children=%d" % [String(pd.name), pd.get_child_count()])
		for child in pd.get_children():
			var line := "AUD366_DRESS_CHILD name=%s class=%s" % [String(child.name), child.get_class()]
			if child is MultiMeshInstance3D:
				var mm_node: MultiMeshInstance3D = child
				line += " " + _multimesh_hash(mm_node, false) + " " + _multimesh_hash(mm_node, true)
				if mm_node.multimesh != null:
					var mm: MultiMesh = mm_node.multimesh
					line += " use_colors=%s mesh=%s" % [str(mm.use_colors), mm.mesh.get_class() if mm.mesh != null else "none"]
			elif child is Node3D:
				line += " pos=%s scale=%s" % [_v((child as Node3D).global_position, 4), _v((child as Node3D).global_transform.basis.get_scale(), 4)]
			print(line)
	# New 366 nodes, if present.
	for nm: String in NEW_NODES:
		var node: Node = island.find_child(nm, true, false)
		if node == null:
			print("AUD366_NEW name=%s missing=true" % nm)
			continue
		var line2 := "AUD366_NEW name=%s class=%s" % [nm, node.get_class()]
		if node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh != null:
			line2 += " " + _multimesh_hash(node as MultiMeshInstance3D, false) + " " + _multimesh_hash(node as MultiMeshInstance3D, true)
		elif node is Node3D:
			line2 += " pos=%s scale=%s" % [_v((node as Node3D).global_position, 4), _v((node as Node3D).global_transform.basis.get_scale(), 4)]
		print(line2)
	# All colliders inside the island: shape and XZ (Y bobs on idle props).
	var cols: Array[String] = []
	var col_stack: Array = [island]
	while not col_stack.is_empty():
		var n: Node = col_stack.pop_back()
		if n is CollisionShape3D:
			var cs: CollisionShape3D = n
			var det := cs.shape.get_class() if cs.shape != null else "null"
			if cs.shape is BoxShape3D:
				det += " size=%s" % _v((cs.shape as BoxShape3D).size, 3)
			elif cs.shape is CylinderShape3D:
				det += " r=%.3f h=%.3f" % [(cs.shape as CylinderShape3D).radius, (cs.shape as CylinderShape3D).height]
			elif cs.shape is SphereShape3D:
				det += " r=%.3f" % (cs.shape as SphereShape3D).radius
			elif cs.shape is CapsuleShape3D:
				det += " r=%.3f h=%.3f" % [(cs.shape as CapsuleShape3D).radius, (cs.shape as CapsuleShape3D).height]
			var gp := cs.global_position
			cols.append("shape=%s | xz=(%s,%s) | parent=%s | owner=%s" % [
				det, _r(gp.x, 3), _r(gp.z, 3), String(cs.get_parent().name),
				String(cs.get_parent().get_parent().name if cs.get_parent() != null and cs.get_parent().get_parent() != null else ""),
			])
		elif n is Area3D:
			var ap := (n as Area3D).global_position
			cols.append("area=%s xz=(%s,%s) parent=%s" % [String(n.name), _r(ap.x, 3), _r(ap.z, 3), String(n.get_parent().name)])
		for c in n.get_children():
			col_stack.append(c)
	cols.sort()
	print("AUD366_COLLIDERS count=%d hash=%s" % [cols.size(), _hash_text("\n".join(cols))])
	for line in cols:
		print("AUD366_COL " + line)
	# Landmark and wheel.
	var lm: Node3D = island.landmark
	if lm != null:
		var wheel := lm.find_child("FallsWheel", true, false) as Node3D
		var wheel_meshes := wheel.find_children("*", "MeshInstance3D", true, false).size() if wheel != null else 0
		var rotor := lm.find_child("WheelRotor", true, false)
		var bodies: Array[String] = []
		for b in lm.find_children("*", "StaticBody3D", true, false):
			bodies.append(String(b.name))
		bodies.sort()
		print("AUD366_LANDMARK pos=%s wheel=%s wheel_meshes=%d rotor=%s bodies=%s target=%s wonder=%s" % [
			_v(lm.global_position, 4), str(wheel != null), wheel_meshes, str(rotor != null), ",".join(bodies),
			str(island.get("landmark_target") != null), str(island.get("wonder_line")),
		])
	# Zone definitions.
	var d: Dictionary = island.definition
	for key in ["stations", "puzzles", "secrets", "friends", "portals"]:
		var rows: Array[String] = []
		for spec: Dictionary in d.get(key, []):
			var at_v = spec.get("at", [])
			rows.append("%s@%s" % [String(spec.get("id", "?")), str(at_v)])
		rows.sort()
		print("AUD366_DEF key=%s count=%d hash=%s" % [key, rows.size(), _hash_text("\n".join(rows))])
		print("AUD366_DEF_LIST key=%s %s" % [key, " ; ".join(rows)])
	print("AUD366_STORY hash=%s" % _hash_text(JSON.stringify(d.get("story", {})) + "|" + JSON.stringify(d.get("landmark", {})) + "|" + JSON.stringify(d.get("lantern_at", []))))
	# Pickups and find nodes.
	var fun = island.get("fun_pass")
	if fun != null and fun.get("pickups") != null:
		var bases: Array[String] = []
		for p in fun.pickups:
			bases.append(_v(p.base, 4) if p.get("base") != null else "?")
		print("AUD366_PICKUPS count=%d hash=%s" % [bases.size(), _hash_text("\n".join(bases))])
	else:
		print("AUD366_PICKUPS count=0 hash=%s" % _hash_text(""))
	var finds: Array = island.get("finds")
	if finds != null:
		for f in finds:
			if f is Node3D:
				print("AUD366_FIND name=%s pos=%s" % [String(f.name), _v((f as Node3D).global_position, 4)])
	var named: Array[String] = []
	var st2: Array = [island]
	while not st2.is_empty():
		var n2: Node = st2.pop_back()
		var low := String(n2.name).to_lower()
		if low.contains("find") or low.contains("secret") or low.contains("paper") or low.contains("cairn"):
			var pos_s := ""
			if n2 is Node3D:
				pos_s = _v((n2 as Node3D).global_position, 3)
			named.append("%s|%s|%s" % [String(island.get_path_to(n2)), n2.get_class(), pos_s])
		for c2 in n2.get_children():
			st2.append(c2)
	named.sort()
	print("AUD366_NAMED count=%d hash=%s" % [named.size(), _hash_text("\n".join(named))])
	for h in named:
		print("AUD366_NAMED_LINE " + h)
	# Scenery layers.
	if scenery != null:
		var layers: Array[String] = []
		for lc in scenery.get_children():
			var det2 := ""
			if lc is MultiMeshInstance3D and (lc as MultiMeshInstance3D).multimesh != null:
				det2 = "inst=%d" % (lc as MultiMeshInstance3D).multimesh.instance_count
			layers.append("%s|%s|%s" % [_layer_name(lc), lc.get_class(), det2])
		layers.sort()
		print("AUD366_SCENERY children=%d rng_state=%d layers=%d layer_hash=%s" % [scenery.get_child_count(), int(scenery.rng.state), layers.size(), _hash_text("\n".join(layers))])
	# Light overview of every zone, including scenery.
	var zones: Array = game.catalog.zones.keys()
	zones.sort()
	for z in zones:
		if not await _go(String(z)):
			print("AUD366_OTHER zone=%s reach=false" % String(z))
			continue
		await _seconds(0.3)
		var iz: Node3D = game.island
		var kids_parts: Array[String] = []
		for child in iz.get_children():
			var cname := String(child.name)
			if cname.begins_with("@"):
				cname = "@auto"
			kids_parts.append("%s|%s|%d" % [cname, child.get_class(), child.get_child_count()])
		kids_parts.sort()
		var rng_text := "-"
		var layer_hash := "-"
		for child in iz.get_children():
			if child.get_script() != null and String(child.get_script().resource_path).ends_with("storybook_scenery.gd"):
				rng_text = str(int(child.rng.state))
				var ls: Array[String] = []
				for lc in child.get_children():
					var det3 := ""
					if lc is MultiMeshInstance3D and (lc as MultiMeshInstance3D).multimesh != null:
						det3 = "inst=%d" % (lc as MultiMeshInstance3D).multimesh.instance_count
					ls.append("%s|%s|%s" % [_layer_name(lc), lc.get_class(), det3])
				ls.sort()
				layer_hash = _hash_text("\n".join(ls))
		var pk = iz.get("fun_pass")
		var pk_text := "none"
		if pk != null and pk.get("pickups") != null:
			var pb: Array[String] = []
			for p in pk.pickups:
				pb.append(_v(p.base, 4) if p.get("base") != null else "?")
			pk_text = "%d:%s" % [pb.size(), _hash_text("\n".join(pb))]
		print("AUD366_OTHER zone=%s children=%d rng=%s child_hash=%s layers=%s pickups=%s" % [
			String(z), iz.get_child_count(), rng_text, _hash_text("\n".join(kids_parts)), layer_hash, pk_text,
		])
	_check(true, "366 dump printed")
	_complete()
