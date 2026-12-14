extends SceneTree

## Piece 298: what the opening frame actually draws, by owner and by material.
##
##   "$GODOT" --headless --path godot --audio-driver Dummy \
##       --script res://tools/qa/qa_298_census.gd -- <out.txt>
##
## Headless, so no driver work is done and the counts are the world's own. It
## builds the shipped main scene, lets the island finish its deferred work, then
## walks every MeshInstance3D that is visible in the tree — the same population
## the first drawn frame submits — and groups them by the name of their ancestor
## two levels up (the group that owns them) and by their material key, using the
## project's own `QaDrawGroups.variant_report` key. Node names are printed with
## the counts, so the offenders are named, never guessed.
##
## It writes nothing unless a path is given.

const GAME := preload("res://world/meadow.tscn")
const DrawGroups := preload("res://world/qa_draw_groups.gd")

var frames := 0


func _initialize() -> void:
	var root_node = GAME.instantiate()
	get_root().add_child(root_node)
	current_scene = root_node
	_run.call_deferred()


func _run() -> void:
	for _i in 40:
		frames += 1
		await process_frame
	_report()
	quit(0)


func _owner_of(node: Node, scene_root: Node) -> String:
	# Two levels up is the authored group (a tree, a stall, a prop set, a zone
	# group). For a direct child of the scene root, use the child's own name.
	var chain: Array[String] = []
	var node_now: Node = node
	while node_now != null and node_now != scene_root:
		chain.push_front(String(node_now.name))
		node_now = node_now.get_parent()
	var owner := "(root)"
	if chain.size() >= 3:
		owner = chain[2]
	elif chain.size() == 2:
		owner = chain[1]
	elif chain.size() == 1:
		owner = chain[0]
	return owner


## A coarser key than the project's own variant key, because that one asks an
## ArrayMesh question of PrimitiveMesh. Class plus texture is enough to count
## how many meshes share a material.
func _material_key(item: MeshInstance3D) -> String:
	var material: Material = item.material_override
	if material == null and item.mesh is ArrayMesh and (item.mesh as ArrayMesh).get_surface_count() > 0:
		material = (item.mesh as ArrayMesh).surface_get_material(0)
	if material == null:
		return "none:%s" % item.mesh.get_class()
	var key := material.get_class()
	if material is BaseMaterial3D:
		var base := material as BaseMaterial3D
		if base.albedo_texture != null:
			key += ":tex" + base.albedo_texture.resource_path.get_file()
		else:
			key += ":col" + base.albedo_color.to_html(false)
	elif material is ShaderMaterial:
		var shader := (material as ShaderMaterial).shader
		key += ":" + (shader.resource_path.get_file() if shader != null else "?")
	return key


func _report() -> void:
	var scene_root := current_scene
	var by_owner := {}
	var by_material := {}
	var total := 0
	var merged := 0
	var scripts := 0
	for node: Node in scene_root.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item == null or item.mesh == null or not item.is_visible_in_tree():
			continue
		total += 1
		if item.is_in_group("cove_static_batch"):
			merged += 1
		if item.get_script() != null:
			scripts += 1
		var owner := _owner_of(item, scene_root)
		by_owner[owner] = int(by_owner.get(owner, 0)) + 1
		var key := _material_key(item)
		by_material[key] = int(by_material.get(key, 0)) + 1
	# Why a mesh is not in a batch today, by the project's own refusal rules in
	# `static_geometry_batch.gd`, so the blocker is named and not guessed.
	var reasons := {}
	for node: Node in scene_root.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item == null or item.mesh == null or not item.is_visible_in_tree():
			continue
		if item.is_in_group("cove_static_batch"):
			continue
		var why := "mergeable"
		if item.get_script() != null:
			why = "script"
		elif item.material_overlay != null:
			why = "overlay"
		elif item.visibility_range_end != 0.0:
			why = "visibility_range"
		elif item.top_level:
			why = "top_level"
		else:
			var material: Material = item.material_override
			if material == null and item.mesh is ArrayMesh and (item.mesh as ArrayMesh).get_surface_count() > 0:
				material = (item.mesh as ArrayMesh).surface_get_material(0)
			if material is ShaderMaterial:
				why = "shader_material"
			elif material is BaseMaterial3D and (material as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				why = "transparent"
			elif not (item.mesh is ArrayMesh or item.mesh is PrimitiveMesh):
				why = "other_mesh_type"
			else:
				var xform := item.global_transform
				var sx := xform.basis.x.length()
				var sy := xform.basis.y.length()
				var sz := xform.basis.z.length()
				if not (is_equal_approx(sx, sy) and is_equal_approx(sx, sz)):
					why = "non_uniform_scale"
				elif not item.visible:
					why = "hidden_node"
		reasons[why] = int(reasons.get(why, 0)) + 1
	for why in reasons:
		print("CENSUS298_REASON n=%d why=%s" % [int(reasons[why]), String(why)])
	var owners: Array = []
	for name in by_owner:
		owners.append([int(by_owner[name]), String(name)])
	owners.sort_custom(func(a: Array, b: Array) -> bool: return int(a[0]) > int(b[0]))
	var lines := PackedStringArray()
	lines.append("CENSUS298 visible_meshes=%d merged=%d scripted=%d owners=%d material_keys=%d" % [
		total, merged, scripts, owners.size(), by_material.size()])
	for row in owners.slice(0, 30):
		lines.append("CENSUS298_OWNER n=%d name=%s" % [int(row[0]), String(row[1])])
	var mats: Array = []
	for key in by_material:
		mats.append([int(by_material[key]), String(key)])
	mats.sort_custom(func(a: Array, b: Array) -> bool: return int(a[0]) > int(b[0]))
	for row in mats.slice(0, 12):
		lines.append("CENSUS298_MATERIAL n=%d key=%s" % [int(row[0]), String(row[1])])
	for line in lines:
		print(line)
	var args: Array = OS.get_cmdline_user_args()
	if args.size() > 0:
		var file := FileAccess.open(String(args[0]), FileAccess.WRITE)
		if file:
			for line in lines:
				file.store_line(line)
			file.close()
