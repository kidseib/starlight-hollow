extends "res://tools/qa/qa_base.gd"

## Piece 454 / 456 scratch capture: before/after stills of the Grove, Cove,
## Falls and Peaks Puffs
## (third-person in-zone frame at a fixed stand in front of each Puff), the
## fixed-stand draw/primitives read per zone, and the live runtime model read
## (tris, surfaces, materials, textured surfaces) per Puff. Windowed D3D12
## 1280x720, HUD hidden, 12 warm frames per read. Not guarded and not in the
## suite; evidence only. Run once on the old GLBs (swapped in from
## 454-work/old) into before/ and once on the new GLBs into after/.
##
## Run: godot --path godot --audio-driver Dummy --resolution 1280x720 \
##   --script res://tools/qa/qa_454_views.gd -- <out dir>

const STAND_DIST := 3.0
const PUFFS := {
	"grove": ["Friend0", "Friend1", "Friend2", "Friend3"],
	"cove": ["Friend0", "Friend1", "Friend2", "Friend3"],
	"falls": ["Friend0", "Friend1", "Friend2"],
	"peaks": ["Friend0", "Friend1", "Friend2"],
}


func _scenario() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	root.size = Vector2i(1280, 720)
	await _skip_cinematic()
	await _wait_control()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.6)
	_ensure_playing()
	if is_instance_valid(game.hud):
		game.hud.visible = false
	print("V454_ENV adapter=%s api=%s window=%s warm=12" % [
		RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_api_version(), str(root.size)])
	for zone in ["grove", "cove", "falls", "peaks"]:
		if not await _go(zone):
			print("V454_FAIL zone=%s" % zone)
			continue
		await _seconds(1.4)
		var island = game.island
		explorer.set_active(true)
		explorer.third_person = true
		explorer._apply_view()
		for i in PUFFS[zone].size():
			var fid: String = PUFFS[zone][i]
			var friend: Node3D = island.friends_by_id.get(fid)
			if friend == null:
				print("V454_FAIL missing %s %s" % [zone, fid])
				continue
			var fp := friend.global_position
			var sx := fp.x + 0.35
			var sz := fp.z + STAND_DIST
			var g: float = island._ground_at(sx, sz)
			explorer.global_position = Vector3(sx, g + 0.12, sz)
			explorer.velocity = Vector3.ZERO
			explorer.third_person = true
			explorer._apply_view()
			var target := Vector3(fp.x, fp.y + 0.62, fp.z)
			_aim_at(target)
			await _seconds(0.7)
			_aim_at(target)
			explorer.camera.make_current()
			await _frames(12)
			_aim_at(target)
			await _frames(12)
			await _capture("%s-%s" % [zone, fid])
			var cam: Camera3D = explorer.camera
			var draws := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
			var prims := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
			var objs := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)
			print("V454_STILL %s %s soldier=(%.2f,%.2f) puff=(%.2f,%.2f) cam=(%.2f,%.2f,%.2f) draws=%d prims=%d objects=%d" % [
				zone, fid, sx, sz, fp.x, fp.z, cam.global_position.x, cam.global_position.y, cam.global_position.z, draws, prims, objs])
			if i == 0:
				print("V454_FIXED %s stand=(%.2f,%.2f) look_at=(%.2f,%.2f) draws=%d prims=%d objects=%d" % [
					zone, sx, sz, fp.x, fp.z, draws, prims, objs])
			# Model read from the live runtime node.
			var meshes := 0
			var tris := 0
			var surfaces := 0
			var mats := {}
			var textured := 0
			for node in friend.find_children("*", "MeshInstance3D", true, false):
				var mi := node as MeshInstance3D
				if mi.mesh == null:
					continue
				meshes += 1
				if mi.name.begins_with("ContactShadow"):
					continue
				for s in mi.mesh.get_surface_count():
					surfaces += 1
					var arrays: Array = mi.mesh.surface_get_arrays(s)
					var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
					tris += idx.size() / 3
					var mat: Material = mi.mesh.surface_get_material(s)
					if mat != null:
						mats[mat.get_instance_id()] = true
						if mat is BaseMaterial3D and (mat as BaseMaterial3D).albedo_texture != null:
							textured += 1
			print("V454_MODEL %s %s mesh_nodes=%d tris=%d surfaces=%d materials=%d textured=%d" % [
				zone, fid, meshes, tris, surfaces, mats.size(), textured])
	print("V454_DONE")
	_complete()


func _snap(tag: String) -> void:
	var png: String = out_dir.path_join(tag + ".png")
	for i in 4:
		await RenderingServer.frame_post_draw
	var result := root.get_texture().get_image().save_png(png)
	if result != OK:
		push_error("snap failed: " + png)
		errors += 1
