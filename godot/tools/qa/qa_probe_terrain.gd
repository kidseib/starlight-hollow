# Diagnostic: is the wide light/dark wedge banding on island ground caused by
# the sun hitting faceted normals, or by the baked vertex colours?
#
#   Godot_v4.7.2-stable_win64_console.exe --path godot --resolution 1280x720 \
#     --script res://tools/qa/qa_probe_terrain.gd -- build/qa/probe-terrain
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

	var terrain: Node3D = game.island.get_node_or_null("falls")
	_note("terrain=%s" % terrain)
	explorer.global_position = Vector3(0, 2.2, 28)
	_aim_at(Vector3(0, 0.6, -6))
	await _frames(8)
	await _capture("a-baseline")

	var surface := _terrain_mesh(terrain)
	if surface == null:
		_check(false, "Falls terrain mesh found")
		return
	_check(true, "Falls terrain mesh found")
	var arrays := surface.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	_note("verts=%d indices=%d normals=%d" % [vertices.size(), indices.size(), normals.size()])
	var shared := float(indices.size()) / 3.0
	_note("triangles=%.0f verts/triangle=%.2f (3.0 means every face owns its vertices)"
		% [shared, float(vertices.size()) / maxf(shared, 1.0)])

	# Hide the sun: if the wedges disappear, the cause is lighting on faceted
	# normals rather than the baked colours.
	var sun := _sun()
	if sun != null:
		sun.visible = false
		await _frames(6)
		await _capture("b-no-sun")
		sun.visible = true

	# Flat unshaded vertex colour: shows the baked colour field with no lighting.
	var flat := StandardMaterial3D.new()
	flat.vertex_color_use_as_albedo = true
	flat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	surface.material_override = flat
	await _frames(6)
	await _capture("c-unshaded-colour")
	surface.material_override = null
	_note("probe complete")


func _terrain_mesh(root: Node3D) -> MeshInstance3D:
	if root == null:
		return null
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item.mesh != null and item.get_aabb().size.x > 50.0:
			_note("terrain mesh node=%s size=%s" % [item.name, str(item.get_aabb().size)])
			return item
	return null


func _sun() -> DirectionalLight3D:
	for node in game.find_children("*", "DirectionalLight3D", true, false):
		return node as DirectionalLight3D
	return null
