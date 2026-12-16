extends "res://tools/qa/qa_base.gd"

## Piece 363 audit: dumps the Words zone's static state (scenery children,
## subtree hashes, MultiMesh instances, colliders, pickups, find nodes, story,
## landmark), then a Grove check and a light overview of every other zone, so
## the pre-362 tree (72a8633) and the 362 tree can be diffed line for line.
## Read-only; calls _complete() on its last line.
##
##   Godot --headless --path godot --script res://tools/qa/qa_363_dump.gd -- <out-dir>


func _r(v: float, d: int = 3) -> String:
	return ("%." + str(d) + "f") % v


func _v(v: Vector3, d: int = 3) -> String:
	return "%s,%s,%s" % [_r(v.x, d), _r(v.y, d), _r(v.z, d)]


func _hash_text(s: String) -> String:
	return "%08x%08x" % [s.hash() & 0xffffffff, (s.length() * 2654435761) & 0xffffffff]


func _node_hash(root_node: Node, include_multimesh: bool = true) -> Dictionary:
	var parts: Array[String] = []
	var count := 0
	var mm_count := 0
	var stack: Array = [root_node]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n != root_node:
			count += 1
			var rel := String(root_node.get_path_to(n))
			var detail := ""
			if n is Node3D:
				var g: Transform3D = (n as Node3D).global_transform
				detail = "p=%s bx=%s by=%s bz=%s" % [_v(g.origin), _v(g.basis.x, 4), _v(g.basis.y, 4), _v(g.basis.z, 4)]
			var extra := ""
			if include_multimesh and n is MultiMeshInstance3D:
				var mm: MultiMesh = (n as MultiMeshInstance3D).multimesh
				if mm != null:
					mm_count += 1
					var mm_parts: Array[String] = []
					for i in mm.instance_count:
						var xf := mm.get_instance_transform(i)
						mm_parts.append("%s|%s|%s|%s" % [_v(xf.origin), _v(xf.basis.x), _v(xf.basis.y), _v(xf.basis.z)])
					extra = " mm=%d[%s]" % [mm.instance_count, "".join(mm_parts)]
			parts.append("%s|%s|%s%s%s" % [rel, n.get_class(), String(n.name), detail, extra])
		var kids := n.get_children()
		for i in range(kids.size() - 1, -1, -1):
			stack.append(kids[i])
	parts.sort()
	var joined := "\n".join(parts)
	return {"count": count, "mm": mm_count, "hash": _hash_text(joined)}


func _multimesh_instance_hash(node: MultiMeshInstance3D, full: bool) -> String:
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
	if not await _go("words"):
		_check(false, "the probe reaches Words")
		return
	await _seconds(0.6)
	var island: Node3D = game.island
	print("AUD363_ZONE zone=words children=%d rng_state=%d" % [island.get_child_count(), int(island.rng.state) if island.get("rng") != null else 0])
	# Every direct child of the island, with a hash of its whole subtree.
	for child in island.get_children():
		var h := _node_hash(child, true)
		print("AUD363_CHILD name=%s class=%s nodes=%d mm=%d hash=%s" % [String(child.name), child.get_class(), int(h.count), int(h.mm), String(h.hash)])
	# WordsDress children in detail.
	var wd := island.find_child("WordsDress", true, false)
	if wd == null and island.get("words_dress") != null:
		wd = island.words_dress
	if wd != null:
		print("AUD363_DRESS node=%s children=%d" % [String(wd.name), wd.get_child_count()])
		for child in wd.get_children():
			var line := "AUD363_DRESS_CHILD name=%s class=%s" % [String(child.name), child.get_class()]
			if child is MultiMeshInstance3D:
				var mm_node: MultiMeshInstance3D = child
				line += " " + _multimesh_instance_hash(mm_node, false) + " " + _multimesh_instance_hash(mm_node, true)
				if mm_node.multimesh != null:
					var mm: MultiMesh = mm_node.multimesh
					line += " use_colors=%s mesh=%s" % [str(mm.use_colors), mm.mesh.get_class() if mm.mesh != null else "none"]
					if mm.mesh != null and mm.mesh is SphereMesh:
						var sp: SphereMesh = mm.mesh
						line += " sphere=%dx%d" % [sp.radial_segments, sp.rings]
			elif child is Node3D:
									line += " pos=%s scale=%s" % [_v((child as Node3D).global_position, 4), _v((child as Node3D).global_transform.basis.get_scale(), 4)]
			print(line)
	# All colliders inside the island.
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
			cols.append("shape=%s | pos=%s | parent=%s | owner=%s" % [det, _v(cs.global_position, 3), String(cs.get_parent().name), String(cs.get_parent().get_parent().name if cs.get_parent() != null and cs.get_parent().get_parent() != null else "")])
		elif n is Area3D:
			cols.append("area=%s pos=%s parent=%s" % [String(n.name), _v((n as Area3D).global_position, 3), String(n.get_parent().name)])
		for c in n.get_children():
			col_stack.append(c)
	cols.sort()
	print("AUD363_COLLIDERS count=%d hash=%s" % [cols.size(), _hash_text("\n".join(cols))])
	for line in cols:
		print("AUD363_COL " + line)
	# Landmark and stage.
	var lm: Node3D = island.landmark
	if lm != null:
		var stage := lm.find_child("StorysongStage", true, false) as Node3D
		var stage_meshes := stage.find_children("*", "MeshInstance3D", true, false).size() if stage != null else 0
		var lm_hash := _node_hash(lm, true)
		print("AUD363_LANDMARK pos=%s nodes=%d mm=%d hash=%s stage_meshes=%d pennant=%s target=%s wonder=%s" % [
			_v(lm.global_position, 4), int(lm_hash.count), int(lm_hash.mm), String(lm_hash.hash), stage_meshes,
			str(lm.find_child("StagePennant", true, false) != null),
			str(island.get("landmark_target") != null),
			str(island.get("wonder_line")),
		])
	# Zone definitions.
	var d: Dictionary = island.definition
	for key in ["stations", "puzzles", "secrets", "friends", "portals"]:
		var rows: Array[String] = []
		for spec: Dictionary in d.get(key, []):
			var at_v = spec.get("at", [])
			rows.append("%s@%s" % [String(spec.get("id", "?")), str(at_v)])
		rows.sort()
		print("AUD363_DEF key=%s count=%d hash=%s" % [key, rows.size(), _hash_text("\n".join(rows))])
		print("AUD363_DEF_LIST key=%s %s" % [key, " ; ".join(rows)])
	print("AUD363_STORY hash=%s" % _hash_text(JSON.stringify(d.get("story", {})) + "|" + JSON.stringify(d.get("landmark", {})) + "|" + JSON.stringify(d.get("lantern_at", []))))
	# Pickups and find nodes.
	var fun = island.get("fun_pass")
	if fun != null and fun.get("pickups") != null:
		var bases: Array[String] = []
		for p in fun.pickups:
			bases.append(_v(p.base, 4) if p.get("base") != null else "?")
		print("AUD363_PICKUPS count=%d hash=%s" % [bases.size(), _hash_text("\n".join(bases))])
	for nm in ["find", "secret", "paper"]:
		var hits: Array[String] = []
		var st2: Array = [island]
		while not st2.is_empty():
			var n2: Node = st2.pop_back()
			if String(n2.name).to_lower().contains(nm):
				var pos_s := ""
				if n2 is Node3D:
					pos_s = _v((n2 as Node3D).global_position, 3)
				hits.append("%s|%s|%s" % [String(island.get_path_to(n2)), n2.get_class(), pos_s])
			for c2 in n2.get_children():
				st2.append(c2)
		hits.sort()
		print("AUD363_NAMED key=%s count=%d hash=%s" % [nm, hits.size(), _hash_text("\n".join(hits))])
		for h in hits:
			print("AUD363_NAMED_LINE key=%s %s" % [nm, h])
	# Grove scenery.
	if await _go("grove"):
		await _seconds(0.5)
		var g: Node3D = game.island
		print("AUD363_GROVE children=%d" % g.get_child_count())
		for child in g.get_children():
			var gh := _node_hash(child, true)
			if String(child.name).contains("Grove") or String(child.name).contains("Scenery") or child.get_script() != null:
				print("AUD363_GROVE_CHILD name=%s class=%s nodes=%d mm=%d hash=%s" % [String(child.name), child.get_class(), int(gh.count), int(gh.mm), String(gh.hash)])
		for child in g.get_children():
			if child.get_script() != null and String(child.get_script().resource_path).ends_with("storybook_scenery.gd"):
				var sc: Node = child
				var layers: Array[String] = []
				for lc in sc.get_children():
					var det2 := ""
					if lc is MultiMeshInstance3D and (lc as MultiMeshInstance3D).multimesh != null:
						det2 = "inst=%d" % (lc as MultiMeshInstance3D).multimesh.instance_count
					layers.append("%s|%s|%s" % [String(lc.name), lc.get_class(), det2])
				layers.sort()
				print("AUD363_GROVE_SCENERY children=%d rng_state=%d layers=%d layer_hash=%s" % [sc.get_child_count(), int(sc.rng.state), layers.size(), _hash_text("\n".join(layers))])
		if g.get("fun_pass") != null and g.fun_pass.get("pickups") != null:
			var gb: Array[String] = []
			for p in g.fun_pass.pickups:
				gb.append(_v(p.base, 4) if p.get("base") != null else "?")
			print("AUD363_GROVE_PICKUPS count=%d hash=%s" % [gb.size(), _hash_text("\n".join(gb))])
	# Light overview of every other zone.
	var zones: Array = game.catalog.zones.keys()
	zones.sort()
	for z in zones:
		if String(z) == "words":
			continue
		if not await _go(String(z)):
			print("AUD363_OTHER zone=%s reach=false" % String(z))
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
		for child in iz.get_children():
			if child.get_script() != null and String(child.get_script().resource_path).ends_with("storybook_scenery.gd"):
				rng_text = str(int(child.rng.state))
		var pk = iz.get("fun_pass")
		var pk_text := "none"
		if pk != null and pk.get("pickups") != null:
			var pb: Array[String] = []
			for p in pk.pickups:
				pb.append(_v(p.base, 4) if p.get("base") != null else "?")
			pk_text = "%d:%s" % [pb.size(), _hash_text("\n".join(pb))]
		print("AUD363_OTHER zone=%s children=%d rng=%s child_hash=%s pickups=%s" % [String(z), iz.get_child_count(), rng_text, _hash_text("\n".join(kids_parts)), pk_text])
	_check(true, "363 dump printed")
	_complete()
