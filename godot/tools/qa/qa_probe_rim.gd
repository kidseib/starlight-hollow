# Diagnostic: enumerate every mesh on the Falls island with its world AABB and
# material colour, so a rim/ground defect can be traced to an owning node
# instead of being guessed at.
#
#   Godot_v4.7.2-stable_win64_console.exe --path godot --resolution 1280x720 \
#     --script res://tools/qa/qa_probe_rim.gd -- build/qa/probe-rim
extends "res://tools/qa/qa_base.gd"


func _scenario() -> void:
	await _press_play()
	await _frames(14)
	await _skip_cinematic()
	await _frames(8)
	_unlock_all()
	game.island.unlock_hollow()
	_cross_arch("falls")
	await _frames(30)

	var island: Node3D = game.island
	var origin := island.global_position
	var rows: Array = []
	for node in island.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item.mesh == null or not item.is_visible_in_tree():
			continue
		var box: AABB = item.global_transform * item.get_aabb()
		var center := box.get_center() - origin
		var radius := Vector2(center.x, center.z).length()
		var instances := 0
		var multi := node as MultiMeshInstance3D
		if multi != null and multi.multimesh != null:
			instances = multi.multimesh.instance_count
		rows.append({
			"path": String(island.get_path_to(item)),
			"size": box.size,
			"center": center,
			"radius": radius,
			"albedo": _albedo(item),
			"instances": instances,
		})
	rows.sort_custom(func(a, b): return a.radius > b.radius)
	for row: Dictionary in rows:
		_note("r=%5.1f y=%6.1f size=%s albedo=%s n=%d %s" % [
			row.radius, row.center.y, str(row.size), row.albedo, row.instances, row.path])

	# Look along the rim from the landmark toward the horizon.
	explorer.global_position = origin + Vector3(0, 2.0, 26)
	_aim_at(origin + Vector3(0, 4.0, -50))
	await _frames(8)
	await _capture("rim-from-path")

	explorer.global_position = origin + Vector3(-30, 2.0, -20)
	_aim_at(origin + Vector3(40, -4.0, 30))
	await _frames(8)
	await _capture("rim-across")

	explorer.global_position = origin + Vector3(6, 2.0, 30)
	_aim_at(origin + Vector3(0, 0.4, 8))
	await _frames(8)
	await _capture("ground-props")

	_note("probe complete with %d visible meshes" % rows.size())


func _albedo(item: MeshInstance3D) -> String:
	var surface := item.material_override
	if surface == null and item.mesh.get_surface_count() > 0:
		surface = item.mesh.surface_get_material(0)
	var plain := surface as StandardMaterial3D
	if plain != null:
		return str(plain.albedo_color)
	return "shader" if surface is ShaderMaterial else "none"
