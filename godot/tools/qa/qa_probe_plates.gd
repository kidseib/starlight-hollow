# Lists every thin decorative plate in the Falls stage art with its real size
# and world position, so a plate stack that survives StageDressing can be
# identified by numbers instead of guessed at from a screenshot.
#
#   Godot_v4.7.2-stable_win64_console.exe --path godot --resolution 1280x720 \
#     --script res://tools/qa/qa_probe_plates.gd -- build/qa/probe-plates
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
	var found := 0
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item == null or item.mesh == null or not item.is_visible_in_tree():
			continue
		var box: AABB = item.global_transform * item.get_aabb()
		var width := maxf(box.size.x, box.size.z)
		if box.size.y > 0.6 or width < 0.15:
			continue
		var ratio := minf(box.size.x, box.size.z) / maxf(box.size.x, box.size.z)
		if ratio < 0.5:
			continue
		found += 1
		var albedo := Color.WHITE
		var material := item.get_active_material(0) as StandardMaterial3D
		if material:
			albedo = material.albedo_color
		var lum := albedo.r * 0.299 + albedo.g * 0.587 + albedo.b * 0.114
		var sat := albedo.s
		print("PLATE %-22s size=(%.2f,%.2f,%.2f) at=(%.1f,%.2f,%.1f) ratio=%.2f albedo=%.2f/%.2f parent=%s" % [
			item.name, box.size.x, box.size.y, box.size.z,
			box.get_center().x, box.get_center().y, box.get_center().z,
			ratio, lum, sat, str(item.get_parent().name),
		])
	print("PLATE total=%d" % found)
	_check(found >= 0, "listed %d plate candidate(s)" % found)
