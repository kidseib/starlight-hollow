extends "res://tools/qa/qa_base.gd"

## Piece 367 audit: own static state dump of Tallybrook Falls (children, dress
## MultiMeshes with origin and full-transform hashes, mesh bodies, new 366
## nodes, colliders with shape/position/XZ, landmark, pads, lip, ridge, perch,
## lanterns, definitions, story, pickups, finds, named nodes, scenery layers)
## plus a normalised overview of every zone, so the clean old tree (60b1e09)
## and the 366 tree can be diffed line for line. Read-only; calls _complete()
## on its last line. Run WINDOWED: headless reads MultiMesh transforms back as
## identity.

const NAMED_NODES := [
	"FallsWheel", "WheelRotor", "FallsEdge", "FallsRidge", "FallsRidgeFoot",
	"FallsSteps", "FallsStepsMesh", "WindPerch", "WindPerchBody", "WindColumn",
	"Trails", "ZoneLantern", "FallsTwinCascade", "FallsSprayPlumes",
	"FallsDress", "Ledge", "FallsLedge",
]


func _r(v: float, d: int = 3) -> String:
	return ("%." + str(d) + "f") % v


func _v(v: Vector3, d: int = 3) -> String:
	return "%s,%s,%s" % [_r(v.x, d), _r(v.y, d), _r(v.z, d)]


func _hash_text(s: String) -> String:
	return "%08x%08x" % [s.hash() & 0xffffffff, (s.length() * 2654435761) & 0xffffffff]


func _norm(nm: String) -> String:
	return "@auto" if nm.begins_with("@") else nm


func _mesh_hash(mesh: Mesh) -> String:
	if mesh == null:
		return "none"
	var parts: Array[String] = []
	for s in mesh.get_surface_count():
		var arr := mesh.surface_get_arrays(s)
		var verts = arr[Mesh.ARRAY_VERTEX]
		var idx = arr[Mesh.ARRAY_INDEX]
		var vtxt: Array[String] = []
		if verts != null:
			for v in verts:
				vtxt.append(_v(v as Vector3, 3))
		var itxt := "-"
		if idx != null:
			var iv: Array[String] = []
			for i in idx:
				iv.append(str(int(i)))
			itxt = ",".join(iv)
		parts.append("s%d|v%d|%s|i%d|%s" % [s, vtxt.size() if verts != null else 0, _hash_text(";".join(vtxt)), idx.size() if idx != null else 0, _hash_text(itxt)])
	return "surf=%d %s" % [mesh.get_surface_count(), " ".join(parts)]


func _mm_hashes(mm: MultiMesh) -> String:
	if mm == null:
		return "inst=0 o=- f=-"
	var orig: Array[String] = []
	var full: Array[String] = []
	for i in mm.instance_count:
		var xf := mm.get_instance_transform(i)
		orig.append(_v(xf.origin, 4))
		full.append("%s|%s|%s|%s|%s" % [_v(xf.origin, 4), _v(xf.basis.x, 4), _v(xf.basis.y, 4), _v(xf.basis.z, 4), str(mm.get_instance_color(i)) if mm.use_colors else "w"])
	return "inst=%d o=%s f=%s" % [mm.instance_count, _hash_text("\n".join(orig)), _hash_text("\n".join(full))]


func _node_line(island: Node3D, node: Node) -> String:
	var parts: Array[String] = ["name=%s class=%s path=%s" % [_norm(String(node.name)), node.get_class(), _norm(String(island.get_path_to(node)))]]
	if node is Node3D:
		var n3 := node as Node3D
		parts.append("pos=%s scale=%s rot=%s" % [_v(n3.global_position, 4), _v(n3.global_transform.basis.get_scale(), 4), _v(n3.rotation, 3)])
	parts.append("children=%d" % node.get_child_count())
	if node is MultiMeshInstance3D:
		var mmi := node as MultiMeshInstance3D
		parts.append("mm=[%s]" % _mm_hashes(mmi.multimesh))
		parts.append("use_colors=%s mesh=%s" % [str(mmi.multimesh.use_colors) if mmi.multimesh != null else "-", mmi.multimesh.mesh.get_class() if mmi.multimesh != null and mmi.multimesh.mesh != null else "none"])
		parts.append("shadow=%s" % str(mmi.cast_shadow))
	elif node is MeshInstance3D:
		var mi := node as MeshInstance3D
		parts.append("mesh=%s" % _mesh_hash(mi.mesh))
		parts.append("shadow=%s" % str(mi.cast_shadow))
	var sub_mm: Array[String] = []
	for c in node.find_children("*", "MultiMeshInstance3D", true, false):
		var mmi2 := c as MultiMeshInstance3D
		sub_mm.append("%s:[%s]" % [_norm(String(c.name)), _mm_hashes(mmi2.multimesh)])
	if not sub_mm.is_empty():
		parts.append("sub_mm=%s" % " ".join(sub_mm))
	var sub_mesh: Array[String] = []
	if not (node is MeshInstance3D):
		for c in node.find_children("*", "MeshInstance3D", true, false):
			var mi2 := c as MeshInstance3D
			sub_mesh.append("%s:%s:%s" % [_norm(String(c.name)), _v(mi2.global_position, 3), _hash_text(_mesh_hash(mi2.mesh))])
		if not sub_mesh.is_empty():
			parts.append("sub_mesh=%s" % " ".join(sub_mesh))
	var sub_body: Array[String] = []
	for c in node.find_children("*", "StaticBody3D", true, false):
		var shapes: Array[String] = []
		for s2 in c.get_children():
			if s2 is CollisionShape3D:
				var cs := s2 as CollisionShape3D
				var det := cs.shape.get_class() if cs.shape != null else "null"
				if cs.shape is BoxShape3D:
					det += " size=%s" % _v((cs.shape as BoxShape3D).size, 3)
				elif cs.shape is CylinderShape3D:
					det += " r=%.3f h=%.3f" % [(cs.shape as CylinderShape3D).radius, (cs.shape as CylinderShape3D).height]
				shapes.append(det)
		sub_body.append("%s:[%s]" % [_norm(String(c.name)), ";".join(shapes)])
	if not sub_body.is_empty():
		parts.append("sub_body=%s" % " ".join(sub_body))
	return " ".join(parts)


func _zone_line(iz: Node3D, zone: String, with_children: bool) -> void:
	var kids: Array[String] = []
	for child in iz.get_children():
		kids.append("%s|%s|%d" % [_norm(String(child.name)), child.get_class(), child.get_child_count()])
	kids.sort()
	var rng_text := "-"
	var layer_hash := "-"
	var layers_n := 0
	var layer_lines: Array[String] = []
	for child in iz.get_children():
		if child.get_script() != null and String(child.get_script().resource_path).ends_with("storybook_scenery.gd"):
			rng_text = str(int(child.rng.state))
			var ls: Array[String] = []
			for lc in child.get_children():
				var det := ""
				if lc is MultiMeshInstance3D and (lc as MultiMeshInstance3D).multimesh != null:
					det = "inst=%d" % (lc as MultiMeshInstance3D).multimesh.instance_count
				ls.append("%s|%s|%s" % [_norm(String(lc.name)), lc.get_class(), det])
				if with_children:
					layer_lines.append("%s|%s|%s" % [_norm(String(lc.name)), lc.get_class(), det])
			ls.sort()
			layer_hash = _hash_text("\n".join(ls))
			layers_n = ls.size()
	var pk = iz.get("fun_pass")
	var pk_text := "none"
	if pk != null and pk.get("pickups") != null:
		var pb: Array[String] = []
		for p in pk.pickups:
			pb.append(_v(p.base, 4) if p.get("base") != null else "?")
		pk_text = "%d:%s" % [pb.size(), _hash_text("\n".join(pb))]
	print("AUD367_OTHER zone=%s children=%d rng=%s child_hash=%s layers=%d layer_hash=%s pickups=%s" % [
		zone, iz.get_child_count(), rng_text, _hash_text("\n".join(kids)), layers_n, layer_hash, pk_text,
	])
	if with_children:
		for k in kids:
			print("AUD367_CHILD " + k)
		for ll in layer_lines:
			print("AUD367_LAYER " + ll)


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
	_zone_line(island, "falls", true)

	# Named nodes of interest (wheel, lip, ridge, steps, perch, wind, trails, lantern, dress).
	for nm: String in NAMED_NODES:
		var node: Node = island.find_child(nm, true, false)
		if node == null:
			print("AUD367_NODE name=%s missing=true" % nm)
		else:
			print("AUD367_NODE " + _node_line(island, node))

	# FallsDress children in detail.
	var fd: Node = island.get("falls_dress")
	if fd == null:
		fd = island.find_child("FallsDress", true, false)
	if fd != null:
		print("AUD367_DRESS node=%s children=%d" % [String(fd.name), fd.get_child_count()])
		for child in fd.get_children():
			var line := "AUD367_DRESS_CHILD name=%s class=%s" % [String(child.name), child.get_class()]
			if child is MultiMeshInstance3D:
				var mmi: MultiMeshInstance3D = child
				line += " mm=[%s] use_colors=%s mesh=%s" % [
					_mm_hashes(mmi.multimesh), str(mmi.multimesh.use_colors) if mmi.multimesh != null else "-",
					mmi.multimesh.mesh.get_class() if mmi.multimesh != null and mmi.multimesh.mesh != null else "none",
				]
				if mmi.multimesh != null and mmi.multimesh.mesh != null:
					line += " " + _mesh_hash(mmi.multimesh.mesh)
			elif child is MeshInstance3D:
				var mi: MeshInstance3D = child
				line += " pos=%s scale=%s mesh=%s shadow=%s" % [
					_v(mi.global_position, 4), _v(mi.global_transform.basis.get_scale(), 4), _mesh_hash(mi.mesh), str(mi.cast_shadow),
				]
			elif child is Node3D:
				line += " pos=%s scale=%s" % [_v((child as Node3D).global_position, 4), _v((child as Node3D).global_transform.basis.get_scale(), 4)]
			print(line)

	# New 366 nodes.
	for nm: String in ["FallsTwinCascade", "FallsSprayPlumes"]:
		var node: Node = island.find_child(nm, true, false)
		if node == null:
			print("AUD367_NEW name=%s missing=true" % nm)
			continue
		var line2 := "AUD367_NEW name=%s class=%s parent=%s" % [nm, node.get_class(), String(node.get_parent().name)]
		if node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh != null:
			var mmi2: MultiMeshInstance3D = node
			line2 += " mm=[%s] use_colors=%s shadow=%s" % [_mm_hashes(mmi2.multimesh), str(mmi2.multimesh.use_colors), str(mmi2.cast_shadow)]
			var mm2: MultiMesh = mmi2.multimesh
			for i in mm2.instance_count:
				var xf := mm2.get_instance_transform(i)
				print("AUD367_SPOT i=%d x=%.3f y=%.4f z=%.3f sx=%.3f sy=%.3f sz=%.3f yaw=%.3f" % [
					i, xf.origin.x, xf.origin.y, xf.origin.z,
					xf.basis.get_scale().x, xf.basis.get_scale().y, xf.basis.get_scale().z,
					xf.basis.get_euler().y,
				])
		elif node is Node3D:
			var n3 := node as Node3D
			line2 += " pos=%s scale=%s rot=%s" % [_v(n3.global_position, 4), _v(n3.global_transform.basis.get_scale(), 4), _v(n3.rotation, 4)]
			var sub := node.find_children("*", "MeshInstance3D", true, false)
			for m in sub:
				var mi3 := m as MeshInstance3D
				line2 += " mesh=[%s] shadow=%s" % [_mesh_hash(mi3.mesh), str(mi3.cast_shadow)]
		print(line2)

	# Pads, ledge, wind, lantern facts.
	var pads: Array = []
	for pad in island.find_children("BouncePad_*", "", true, false):
		if pad is Node3D:
			var p3 := pad as Node3D
			pads.append("AUD367_PAD name=%s pos=%s scale=%s" % [String(p3.name), _v(p3.global_position, 4), _v(p3.scale, 3)])
	pads.sort()
	for pl in pads:
		print(pl)
	var ledge = island.get("ledge")
	if ledge is Node3D:
		var l3 := ledge as Node3D
		print("AUD367_LEDGE pos=%s top=%s" % [_v(l3.global_position, 4), str(ledge.get("top"))])
	var wc = island.get("wind")
	if wc is Node3D:
		print("AUD367_WIND pos=%s scale=%s" % [_v((wc as Node3D).global_position, 4), _v((wc as Node3D).scale, 3)])
	var zp = island.get("zone_lantern")
	if zp is Node3D:
		print("AUD367_LANTERN kind=zone pos=%s children=%d" % [_v((zp as Node3D).global_position, 4), zp.get_child_count()])
	var rp = island.get("return_lantern")
	if rp is Node3D:
		print("AUD367_LANTERN kind=return pos=%s children=%d" % [_v((rp as Node3D).global_position, 4), rp.get_child_count()])

	# Colliders: shape, full position, shape+XZ.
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
	print("AUD367_COLLIDERS count=%d hash_full=%s hash_shape_xz=%s" % [cols.size(), _hash_text("\n".join(cols)), _hash_text("\n".join(cols_xz))])
	for line in cols:
		print("AUD367_COL " + line)

	# Landmark and wheel.
	var lm: Node3D = island.landmark
	var wheel := lm.find_child("FallsWheel", true, false) as Node3D
	if lm != null:
		var bodies: Array[String] = []
		for b in lm.find_children("*", "StaticBody3D", true, false):
			bodies.append(_norm(String(b.name)))
		bodies.sort()
		var w_names: Array[String] = []
		if wheel != null:
			for m in wheel.find_children("*", "MeshInstance3D", true, false):
				w_names.append(_norm(String(m.name)))
			w_names.sort()
		print("AUD367_LANDMARK pos=%s scale=%s wheel=%s wheel_meshes=%d rotor=%s bodies=%s target=%s wonder=%s wheel_children=%s" % [
			_v(lm.global_position, 4), _v(lm.scale, 4), str(wheel != null),
			wheel.find_children("*", "MeshInstance3D", true, false).size() if wheel != null else 0,
			str(lm.find_child("WheelRotor", true, false) != null), ",".join(bodies),
			str(island.get("landmark_target") is ZapTarget), str(island.get("wonder_line")), ",".join(w_names),
		])

	# Definitions, story, pickups, finds, named.
	var d: Dictionary = island.definition
	for key in ["stations", "puzzles", "secrets", "friends", "portals"]:
		var rows: Array[String] = []
		var full: Array[String] = []
		for spec: Dictionary in d.get(key, []):
			rows.append("%s@%s" % [String(spec.get("id", "?")), str(spec.get("at", []))])
			full.append(JSON.stringify(spec))
		rows.sort()
		full.sort()
		print("AUD367_DEF key=%s count=%d hash=%s full_hash=%s | %s" % [key, rows.size(), _hash_text("\n".join(rows)), _hash_text("\n".join(full)), " ; ".join(rows)])
	print("AUD367_STORY hash=%s" % _hash_text(JSON.stringify(d.get("story", {})) + "|" + JSON.stringify(d.get("landmark", {})) + "|" + JSON.stringify(d.get("lantern_at", []))))
	var fun = island.get("fun_pass")
	if fun != null and fun.get("pickups") != null:
		var bases: Array[String] = []
		for p in fun.pickups:
			bases.append(_v(p.base, 4) if p.get("base") != null else "?")
		print("AUD367_PICKUPS count=%d hash=%s" % [bases.size(), _hash_text("\n".join(bases))])
	else:
		print("AUD367_PICKUPS count=0 hash=%s" % _hash_text(""))
	var finds: Array = island.get("finds")
	if finds != null:
		for f in finds:
			if f is Node3D:
				print("AUD367_FIND name=%s pos=%s" % [_norm(String(f.name)), _v((f as Node3D).global_position, 4)])
	var named: Array[String] = []
	var st2: Array = [island]
	while not st2.is_empty():
		var n2: Node = st2.pop_back()
		var low := String(n2.name).to_lower()
		if low.contains("find") or low.contains("secret") or low.contains("cairn") or low.contains("paper"):
			var pos_s := ""
			if n2 is Node3D:
				pos_s = _v((n2 as Node3D).global_position, 3)
			named.append("%s|%s|%s" % [_norm(String(island.get_path_to(n2))), n2.get_class(), pos_s])
		for c2 in n2.get_children():
			st2.append(c2)
	named.sort()
	print("AUD367_NAMED count=%d hash=%s" % [named.size(), _hash_text("\n".join(named))])
	for h in named:
		print("AUD367_NAMED_LINE " + h)

	# Every other zone overview.
	var zones: Array = game.catalog.zones.keys()
	zones.sort()
	for z in zones:
		if String(z) == "falls":
			continue
		if not await _go(String(z)):
			print("AUD367_OTHER zone=%s reach=false" % String(z))
			continue
		await _seconds(0.3)
		_zone_line(game.island, String(z), false)
	_check(true, "367 dump printed")
	_complete()
