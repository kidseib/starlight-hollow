extends "res://tools/qa/qa_base.gd"

## Piece 365 audit: own static state dump of Pattern Peaks (children, dress
## MultiMeshes with origin and full-transform hashes, new 364 nodes, colliders
## with shape/XZ/Y, landmark, definitions, story, pickups, finds, named nodes,
## scenery layers) plus a normalised overview of every zone, so the clean old
## tree (0446cb8) and the 364 tree can be compared line for line. Read-only;
## calls _complete() on its last line.

const SPOTS := [
	[-4.2, 31.2, 1.10], [4.4, 31.0, 1.15], [-4.0, 28.2, 0.95], [5.0, 26.6, 0.90],
	[-12.8, 29.0, 1.00], [12.0, 27.0, 0.95], [-4.6, 22.6, 0.85], [3.2, 22.5, 0.80],
	[-8.8, 20.6, 0.95], [10.8, 19.4, 1.00], [-12.6, 5.6, 0.95], [12.8, 0.4, 0.90],
	[-18.5, -1.5, 1.00], [17.5, -3.0, 0.95], [-8.6, -13.2, 0.90], [7.6, -19.5, 0.90],
]


func _r(v: float, d: int = 3) -> String:
	return ("%." + str(d) + "f") % v


func _v(v: Vector3, d: int = 3) -> String:
	return "%s,%s,%s" % [_r(v.x, d), _r(v.y, d), _r(v.z, d)]


func _hash_text(s: String) -> String:
	return "%08x%08x" % [s.hash() & 0xffffffff, (s.length() * 2654435761) & 0xffffffff]


func _norm(nm: String) -> String:
	return "@auto" if nm.begins_with("@") else nm


func _mm_hashes(node: MultiMeshInstance3D) -> String:
	var mm: MultiMesh = node.multimesh
	if mm == null:
		return "inst=0"
	var orig: Array[String] = []
	var full: Array[String] = []
	for i in mm.instance_count:
		var xf := mm.get_instance_transform(i)
		orig.append(_v(xf.origin))
		full.append("%s|%s|%s|%s|%s" % [_v(xf.origin), _v(xf.basis.x), _v(xf.basis.y), _v(xf.basis.z), str(mm.get_instance_color(i)) if mm.use_colors else "w"])
	return "inst=%d o=%s f=%s" % [mm.instance_count, _hash_text("\n".join(orig)), _hash_text("\n".join(full))]


func _zone_line(iz: Node3D, zone: String) -> void:
	var kids: Array[String] = []
	for child in iz.get_children():
		kids.append("%s|%s|%d" % [_norm(String(child.name)), child.get_class(), child.get_child_count()])
	kids.sort()
	var rng_text := "-"
	var layer_hash := "-"
	for child in iz.get_children():
		if child.get_script() != null and String(child.get_script().resource_path).ends_with("storybook_scenery.gd"):
			rng_text = str(int(child.rng.state))
			var ls: Array[String] = []
			for lc in child.get_children():
				var det := ""
				if lc is MultiMeshInstance3D and (lc as MultiMeshInstance3D).multimesh != null:
					det = "inst=%d" % (lc as MultiMeshInstance3D).multimesh.instance_count
				ls.append("%s|%s|%s" % [_norm(String(lc.name)), lc.get_class(), det])
			ls.sort()
			layer_hash = _hash_text("\n".join(ls))
	var pk = iz.get("fun_pass")
	var pk_text := "none"
	if pk != null and pk.get("pickups") != null:
		var pb: Array[String] = []
		for p in pk.pickups:
			pb.append(_v(p.base, 4) if p.get("base") != null else "?")
		pk_text = "%d:%s" % [pb.size(), _hash_text("\n".join(pb))]
	print("AUD365_OTHER zone=%s children=%d rng=%s child_hash=%s layers=%s pickups=%s" % [
		zone, iz.get_child_count(), rng_text, _hash_text("\n".join(kids)), layer_hash, pk_text,
	])
	if zone == "peaks":
		for k in kids:
			print("AUD365_CHILD " + k)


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
	if not await _go("peaks"):
		_check(false, "the probe reaches Peaks")
		return
	await _seconds(0.6)
	var island: Node3D = game.island
	_zone_line(island, "peaks")
	var pd: Node = island.get("peaks_dress")
	if pd == null:
		pd = island.find_child("PeaksDress", true, false)
	if pd != null:
		print("AUD365_DRESS node=%s children=%d" % [String(pd.name), pd.get_child_count()])
		for child in pd.get_children():
			if child is MultiMeshInstance3D:
				var mmi: MultiMeshInstance3D = child
				print("AUD365_DRESS_CHILD name=%s %s use_colors=%s mesh=%s" % [
					String(child.name), _mm_hashes(mmi), str(mmi.multimesh.use_colors),
					mmi.multimesh.mesh.get_class() if mmi.multimesh != null and mmi.multimesh.mesh != null else "none",
				])
			elif child is Node3D:
				print("AUD365_DRESS_CHILD name=%s pos=%s scale=%s" % [
					String(child.name), _v((child as Node3D).global_position, 4), _v((child as Node3D).global_transform.basis.get_scale(), 4),
				])
	for nm in ["PeaksSummitCrown", "PeaksStarCrystals"]:
		var node: Node = island.find_child(nm, true, false)
		if node == null:
			print("AUD365_NEW name=%s missing=true" % nm)
		elif node is MultiMeshInstance3D:
			var mmi2: MultiMeshInstance3D = node
			print("AUD365_NEW name=%s class=%s %s use_colors=%s" % [nm, node.get_class(), _mm_hashes(mmi2), str(mmi2.multimesh.use_colors)])
			var mm2: MultiMesh = mmi2.multimesh
			for i in mm2.instance_count:
				var xf := mm2.get_instance_transform(i)
				print("AUD365_SPOT i=%d x=%.3f y=%.4f z=%.3f sx=%.3f sy=%.3f sz=%.3f" % [i, xf.origin.x, xf.origin.y, xf.origin.z, xf.basis.get_scale().x, xf.basis.get_scale().y, xf.basis.get_scale().z])
		elif node is Node3D:
			print("AUD365_NEW name=%s class=%s pos=%s scale=%s" % [nm, node.get_class(), _v((node as Node3D).global_position, 4), _v((node as Node3D).global_transform.basis.get_scale(), 4)])
	# Colliders: shape, full position and shape+XZ hash.
	var cols: Array[String] = []
	var cols_xz: Array[String] = []
	var stack: Array = [island]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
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
			cols.append("shape=%s | p=(%s,%s,%s) | parent=%s | owner=%s" % [
				det, _r(gp.x, 3), _r(gp.y, 3), _r(gp.z, 3), _norm(String(cs.get_parent().name)),
				_norm(String(cs.get_parent().get_parent().name if cs.get_parent() != null and cs.get_parent().get_parent() != null else "")),
			])
			cols_xz.append("shape=%s | xz=(%s,%s) | parent=%s | owner=%s" % [
				det, _r(gp.x, 3), _r(gp.z, 3), _norm(String(cs.get_parent().name)),
				_norm(String(cs.get_parent().get_parent().name if cs.get_parent() != null and cs.get_parent().get_parent() != null else "")),
			])
		elif n is Area3D:
			var ap := (n as Area3D).global_position
			cols.append("area=%s p=(%s,%s,%s) parent=%s" % [_norm(String(n.name)), _r(ap.x, 3), _r(ap.y, 3), _r(ap.z, 3), _norm(String(n.get_parent().name))])
		for c in n.get_children():
			stack.append(c)
	cols.sort()
	cols_xz.sort()
	print("AUD365_COLLIDERS count=%d hash_full=%s hash_shape_xz=%s" % [cols.size(), _hash_text("\n".join(cols)), _hash_text("\n".join(cols_xz))])
	# Landmark and spire.
	var lm: Node3D = island.landmark
	if lm != null:
		var spire := lm.find_child("PeaksSpire", true, false) as Node3D
		var bodies: Array[String] = []
		for b in lm.find_children("*", "StaticBody3D", true, false):
			bodies.append(String(b.name))
		bodies.sort()
		var spire_tris := 0
		if spire != null:
			for m in spire.find_children("*", "MeshInstance3D", true, false):
				var mi: MeshInstance3D = m
				if mi.mesh != null:
					for s in mi.mesh.get_surface_count():
						var idx = mi.mesh.surface_get_arrays(s)[Mesh.ARRAY_INDEX]
						spire_tris += int(idx.size()) / 3 if idx != null else 0
		print("AUD365_LANDMARK pos=%s scale=%s spire=%s meshes=%d tris=%d vane=%s bodies=%s target=%s wonder=%s" % [
			_v(lm.global_position, 4), _v(lm.scale, 3), str(spire != null),
			spire.find_children("*", "MeshInstance3D", true, false).size() if spire != null else 0, spire_tris,
			str(lm.find_child("SpireVane", true, false) != null), ",".join(bodies),
			str(island.get("landmark_target") != null), str(island.get("wonder_line")),
		])
	# Definitions.
	var d: Dictionary = island.definition
	for key in ["stations", "puzzles", "secrets", "friends", "portals"]:
		var rows: Array[String] = []
		var full: Array[String] = []
		for spec: Dictionary in d.get(key, []):
			rows.append("%s@%s" % [String(spec.get("id", "?")), str(spec.get("at", []))])
			full.append(JSON.stringify(spec))
		rows.sort()
		full.sort()
		print("AUD365_DEF key=%s count=%d hash=%s full_hash=%s | %s" % [key, rows.size(), _hash_text("\n".join(rows)), _hash_text("\n".join(full)), " ; ".join(rows)])
	print("AUD365_STORY hash=%s" % _hash_text(JSON.stringify(d.get("story", {})) + "|" + JSON.stringify(d.get("landmark", {})) + "|" + JSON.stringify(d.get("lantern_at", []))))
	# Pickups and finds.
	var fun = island.get("fun_pass")
	if fun != null and fun.get("pickups") != null:
		var bases: Array[String] = []
		for p in fun.pickups:
			bases.append(_v(p.base, 4) if p.get("base") != null else "?")
		print("AUD365_PICKUPS count=%d hash=%s" % [bases.size(), _hash_text("\n".join(bases))])
	var finds: Array = island.get("finds")
	if finds != null:
		for f in finds:
			if f is Node3D:
				print("AUD365_FIND name=%s pos=%s" % [_norm(String(f.name)), _v((f as Node3D).global_position, 4)])
	var named: Array[String] = []
	var st2: Array = [island]
	while not st2.is_empty():
		var n2: Node = st2.pop_back()
		var low := String(n2.name).to_lower()
		if low.contains("find") or low.contains("secret") or low.contains("cairn"):
			var pos_s := ""
			if n2 is Node3D:
				pos_s = _v((n2 as Node3D).global_position, 3)
			var path := ""
			for part in String(island.get_path_to(n2)).split("/"):
				path += ("/" if path != "" else "") + _norm(part)
			named.append("%s|%s|%s" % [path, n2.get_class(), pos_s])
		for c2 in n2.get_children():
			st2.append(c2)
	named.sort()
	print("AUD365_NAMED count=%d hash=%s" % [named.size(), _hash_text("\n".join(named))])
	for h in named:
		print("AUD365_NAMED_LINE " + h)
	# Scenery layers at Peaks.
	for child in island.get_children():
		if child.get_script() != null and String(child.get_script().resource_path).ends_with("storybook_scenery.gd"):
			var sc: Node = child
			var ls: Array[String] = []
			for lc in sc.get_children():
				var det := ""
				if lc is MultiMeshInstance3D and (lc as MultiMeshInstance3D).multimesh != null:
					det = "inst=%d" % (lc as MultiMeshInstance3D).multimesh.instance_count
				ls.append("%s|%s|%s" % [_norm(String(lc.name)), lc.get_class(), det])
			ls.sort()
			print("AUD365_SCENERY children=%d rng_state=%d layers=%d layer_hash=%s" % [sc.get_child_count(), int(sc.rng.state), ls.size(), _hash_text("\n".join(ls))])
	# Every zone.
	var zones: Array = game.catalog.zones.keys()
	zones.sort()
	for z in zones:
		if String(z) == "peaks":
			continue
		if not await _go(String(z)):
			print("AUD365_OTHER zone=%s reach=false" % String(z))
			continue
		await _seconds(0.3)
		_zone_line(game.island, String(z))
	_check(true, "365 dump printed")
	_complete()
