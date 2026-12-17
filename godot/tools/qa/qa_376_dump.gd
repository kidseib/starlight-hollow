extends "res://tools/qa/qa_base.gd"

## Piece 376: dumps the Meadow hub's static state (world children, MultiMesh
## dress instances with full transforms, new 376 nodes, colliders, pickups,
## finds, portals, pads, story) and a light overview of every other zone, so
## the clean 5d567b2 extract and the 376 tree can be diffed line for line.
## Run WINDOWED (headless reads MultiMesh transforms back as identity).
## The four shared market sway MultiMeshes are frozen at their t=0 pose before
## the dump (swing 0, pennant phase i*0.55) so old and new compare exactly
## without touching their code. Read-only; calls _complete() on its last line.
##
##   qa.ps1 -Out build/qa/376-dump-new -Scenario tools/qa/qa_376_dump.gd
## (the same probe is copied into the clean 5d567b2 extract for the old dump)

const NEW_NODES := ["FarGateWaystars"]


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
	await _seconds(0.6)
	var island: Node3D = game.island
	var world: Node3D = game.world
	# Freeze the shared market sway at its deterministic t=0 pose.
	world.set_process(false)
	world.set("_hang_swing", 0.0)
	world.set("_pennant_swing", 0.0)
	world.set("_hang_tick", 1)
	world.call("_process", 0.0)
	print("AUD376_ZONE zone=meadow_hub island=%s city=%s world=%s children=%d" % [
		island.id, str(world.get_class()), str(world.get_script().resource_path if world.get_script() != null else "-"), world.get_child_count()])
	# Every direct child of the Meadow world.
	var kw: Array[String] = []
	for child in world.get_children():
		var cname := String(child.name)
		if cname.begins_with("@"):
			cname = "@auto"
		kw.append("%s|%s|%d" % [cname, child.get_class(), child.get_child_count()])
	kw.sort()
	print("AUD376_WORLD_CHILDREN count=%d hash=%s" % [kw.size(), _hash_text("\n".join(kw))])
	for line in kw:
		print("AUD376_WORLD_CHILD " + line)
	# Every MultiMesh in the Meadow world with full transforms.
	var mms: Array[String] = []
	var mstack: Array = [world]
	while not mstack.is_empty():
		var n: Node = mstack.pop_back()
		if n is MultiMeshInstance3D:
			var mmn := n as MultiMeshInstance3D
			mms.append("%s|%s|%s|%s" % [String(world.get_path_to(n)), mmn.get_class(), _multimesh_hash(mmn, false), _multimesh_hash(mmn, true)])
		for c in n.get_children():
			mstack.append(c)
	mms.sort()
	print("AUD376_MULTIMESH count=%d hash=%s" % [mms.size(), _hash_text("\n".join(mms))])
	for line in mms:
		print("AUD376_MM " + line)
	# New 376 nodes.
	for nm: String in NEW_NODES:
		var node: Node = world.find_child(nm, false, false)
		if node == null:
			print("AUD376_NEW name=%s missing=true" % nm)
			continue
		var line2 := "AUD376_NEW name=%s class=%s" % [nm, node.get_class()]
		if node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh != null:
			line2 += " " + _multimesh_hash(node as MultiMeshInstance3D, false) + " " + _multimesh_hash(node as MultiMeshInstance3D, true)
		elif node is Node3D:
			line2 += " pos=%s scale=%s yaw=%.4f" % [_v((node as Node3D).global_position, 4), _v((node as Node3D).global_transform.basis.get_scale(), 4), (node as Node3D).rotation.y]
			var meshes := (node as Node3D).find_children("*", "MeshInstance3D", true, false)
			if node is MeshInstance3D:
				meshes.append(node)
			for m in meshes:
				var mi := m as MeshInstance3D
				if mi.mesh != null:
					var bb: AABB = mi.global_transform * mi.mesh.get_aabb()
					line2 += " aabb=[%s..%s] shadow=%d" % [_v(bb.position), _v(bb.end), mi.cast_shadow]
		print(line2)
	# Stage dressing: Star Tree, market, lanterns, finds, welcome arch.
	for nm in ["star_tree_alpha8", "MeadowWelcomeArch", "MarketBell", "MarketRead346", "MarketFocal334", "MeadowFoundStone", "MarketFoundDrop", "MeadowSunGate", "MeadowSunDaisies", "MarketLanternSpire", "MarketSpiceJars", "MarketHangingLanterns", "MarketHangingFruit", "MarketHangingStrips", "MarketPennants", "PondBridge", "PondBridgeDeck", "PondBridgeRead", "BridgeThreshold347", "BridgeCrestOrb", "BridgeGateBeam", "PondRimStones"]:
		var kn: Node = world.find_child(nm, true, false)
		if kn == null:
			kn = game.find_child(nm, true, false)
		if kn is Node3D:
			print("AUD376_HUB_NODE %s pos=%s children=%d" % [nm, _v((kn as Node3D).global_position, 4), kn.get_child_count()])
		else:
			print("AUD376_HUB_NODE %s missing=true" % nm)
	for nm in ["ReturnLantern", "ZoneLantern"]:
		var ln: Node = game.find_child(nm, true, false)
		if ln is Node3D:
			print("AUD376_LANTERN %s pos=%s" % [nm, _v((ln as Node3D).global_position, 4)])
		else:
			print("AUD376_LANTERN %s missing=true" % nm)
	# All colliders and areas under the whole game.
	var cols: Array[String] = []
	var areas: Array[String] = []
	var col_stack: Array = [game]
	while not col_stack.is_empty():
		var n2: Node = col_stack.pop_back()
		if n2 is CollisionShape3D:
			var cs: CollisionShape3D = n2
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
		elif n2 is Area3D:
			var ap := (n2 as Area3D).global_position
			areas.append("area=%s xz=(%s,%s) parent=%s" % [String(n2.name), _r(ap.x, 3), _r(ap.z, 3), String(n2.get_parent().name)])
		for c2 in n2.get_children():
			col_stack.append(c2)
	cols.sort()
	areas.sort()
	print("AUD376_COLLIDERS count=%d hash=%s" % [cols.size(), _hash_text("\n".join(cols))])
	for line in cols:
		print("AUD376_COL " + line)
	print("AUD376_AREAS count=%d hash=%s" % [areas.size(), _hash_text("\n".join(areas))])
	# Pickups, pads, pots, puffs, portals.
	var fun = island.get("fun_pass")
	if fun != null:
		var bases: Array[String] = []
		for p in fun.pickups:
			bases.append(_v(p.get("base"), 4) if p.get("base") != null else "?")
		print("AUD376_PICKUPS count=%d hash=%s" % [bases.size(), _hash_text("\n".join(bases))])
		for key in ["pads", "pots", "puffs"]:
			var rows: Array[String] = []
			for p in fun.get(key):
				var nd = p.get("node")
				if nd is Node3D:
					rows.append("%s@%s" % [String((nd as Node3D).name), _v((nd as Node3D).global_position, 4)])
			rows.sort()
			print("AUD376_FUN key=%s count=%d hash=%s" % [key, rows.size(), _hash_text("\n".join(rows))])
	else:
		print("AUD376_PICKUPS count=0 hash=%s" % _hash_text(""))
	var portals: Array[String] = []
	for portal in island.get("portals"):
		if portal is Node3D:
			portals.append("%s->%s@%s" % [String(portal.name), str(portal.get_meta("destination", "?")), _v((portal as Node3D).global_position, 4)])
	portals.sort()
	print("AUD376_PORTALS count=%d hash=%s" % [portals.size(), _hash_text("\n".join(portals))])
	var named: Array[String] = []
	var st2: Array = [game]
	while not st2.is_empty():
		var n3: Node = st2.pop_back()
		var low := String(n3.name).to_lower()
		if low.contains("found") or low.contains("find"):
			var pos_s := ""
			if n3 is Node3D:
				pos_s = _v((n3 as Node3D).global_position, 3)
			named.append("%s|%s|%s" % [str(n3.get_path()), n3.get_class(), pos_s])
		for c3 in n3.get_children():
			st2.append(c3)
	named.sort()
	print("AUD376_NAMED_FINDS count=%d hash=%s" % [named.size(), _hash_text("\n".join(named))])
	for h in named:
		print("AUD376_NAMED_FIND_LINE " + h)
	# Story and zone definition hash.
	if game.catalog != null:
		var zkeys: Array = game.catalog.zones.keys()
		zkeys.sort()
		for z in zkeys:
			var zd: Dictionary = game.catalog.zones[z]
			print("AUD376_DEF zone=%s hash=%s" % [String(z), _hash_text(JSON.stringify(zd))])
	var d: Dictionary = island.definition
	print("AUD376_STORY hash=%s landmark=%s" % [
		_hash_text(JSON.stringify(d.get("story", {})) + "|" + JSON.stringify(d.get("landmark", {})) + "|" + JSON.stringify(d.get("lantern_at", []))),
		str(d.get("landmark", null))])
	# Light overview of every other zone.
	var zones: Array = game.catalog.zones.keys()
	zones.sort()
	for z in zones:
		if String(z) == "meadow":
			continue
		if not await _go(String(z)):
			print("AUD376_OTHER zone=%s reach=false" % String(z))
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
				pb.append(_v(p.get("base"), 4) if p.get("base") != null else "?")
			pk_text = "%d:%s" % [pb.size(), _hash_text("\n".join(pb))]
		print("AUD376_OTHER zone=%s children=%d rng=%s child_hash=%s layers=%s pickups=%s" % [
			String(z), iz.get_child_count(), rng_text, _hash_text("\n".join(kids_parts)), layer_hash, pk_text,
		])
	_check(true, "376 dump printed")
	_complete()
