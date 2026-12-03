# Diagnostic: list the meshes that make up the Star Tree silhouette.
#
#   tools/qa/qa_run.sh res://tools/qa/qa_probe_tree_meshes.gd build/qa/probe
#
# Prints name, world position, world size and albedo for every mesh within
# 14 m of the tree so a stray white blob can be traced to its owner.
extends "res://tools/qa/qa_base.gd"


func _scenario() -> void:
	await _press_play()
	await _frames(10)
	await _skip_cinematic()
	await _frames(8)
	var tree := Vector3(0, 6.0, 4.0)
	var found: Array = []
	for node in game.find_children("*", "MeshInstance3D", true, false):
		var mesh_node := node as MeshInstance3D
		if not is_instance_valid(mesh_node) or not mesh_node.is_visible_in_tree():
			continue
		var at := mesh_node.global_position
		if at.distance_to(tree) > 14.0:
			continue
		var albedo := "-"
		var material := mesh_node.material_override
		if material == null and mesh_node.mesh != null and mesh_node.mesh.get_surface_count() > 0:
			material = mesh_node.mesh.surface_get_material(0)
		if material is BaseMaterial3D:
			albedo = str((material as BaseMaterial3D).albedo_color)
		found.append([at.distance_to(tree), mesh_node.name, at, mesh_node.global_transform.basis.get_scale(), albedo])
	found.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	_note("%d meshes within 14 m of the tree" % found.size())
	for row in found.slice(0, 45):
		print("MESH d=%.1f %s at %s scale %s albedo %s" % [row[0], row[1], row[2], row[3], row[4]])
	var hidden: Array[String] = []
	for node in game.find_children("*", "MeshInstance3D", true, false):
		var mesh_node := node as MeshInstance3D
		if mesh_node.mesh == null:
			continue
		var box: AABB = mesh_node.global_transform * mesh_node.mesh.get_aabb()
		var centre := box.get_center()
		if centre.y > 3.6 and centre.y < 7.2 and Vector2(centre.x, centre.z - 4.0).length() < 3.4:
			hidden.append("%s y=%.1f size=%s" % [mesh_node.name, centre.y, box.size])
			if String(mesh_node.name).begins_with("wish"):
				_note("path=%s visible=%s" % [game.get_path_to(mesh_node), mesh_node.is_visible_in_tree()])
			mesh_node.visible = false
	_note("hidden near crown: %s" % ", ".join(hidden.slice(0, 14)))
	_capture("probe-hidden")
	var best: Node = null
	for node in game.find_children("*", "Node3D", true, false):
		if best == null or node.get_child_count() > best.get_child_count():
			best = node
	if best != null:
		var names: Array[String] = []
		for child in best.get_children():
			names.append(child.name)
		_note("tree=%s children(%d): %s" % [best.name, best.get_child_count(), ", ".join(names.slice(0, 40))])
	_capture("probe-tree")
