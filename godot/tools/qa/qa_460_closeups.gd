extends "res://tools/qa/qa_base.gd"

## Piece 460 scratch capture: close-up stills of the six new zone Puffs
## (Meadow Bumble Puff; Words Song, Page and Comma Puffs; Hollow Lantern Moth
## and Dewdrop Puff). Windowed D3D12 1280x720, HUD hidden, first person,
## 12 warm frames per read. Evidence only; not guarded, not in the suite.
##
## Run: godot --path godot --audio-driver Dummy --resolution 1280x720 \
##   --script res://tools/qa/qa_460_closeups.gd -- <out dir>

const SHOTS := {
	"meadow": [["Friend1", "BumblePuff"]],
	"words": [["Friend0", "SongPuff"], ["Friend1", "PagePuff"], ["Friend2", "CommaPuff"]],
	"hollow": [["Friend0", "LanternMoth"], ["Friend1", "DewdropPuff"]],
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
	print("V460_ENV adapter=%s api=%s window=%s warm=12 renderer=%s" % [
		RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_api_version(), str(root.size),
		str(ProjectSettings.get_setting("rendering/renderer/rendering_method", ""))])
	for zone in SHOTS:
		if not await _go(zone):
			print("V460_FAIL zone=%s" % zone)
			continue
		await _seconds(1.4)
		var island = game.island
		explorer.set_active(true)
		explorer.third_person = false
		explorer._apply_view()
		for row in SHOTS[zone]:
			var fid: String = row[0]
			var puff_name: String = row[1]
			var friend: Node3D = island.friends_by_id.get(fid)
			if friend == null:
				print("V460_FAIL missing %s %s" % [zone, fid])
				continue
			var fp := friend.global_position
			var sx := fp.x + 0.22
			var sz := fp.z + 2.15
			var g: float = island._ground_at(sx, sz)
			explorer.global_position = Vector3(sx, g + 0.12, sz)
			explorer.velocity = Vector3.ZERO
			explorer.third_person = false
			explorer._apply_view()
			var target := Vector3(fp.x, fp.y + 0.66, fp.z)
			_aim_at(target)
			await _seconds(0.5)
			explorer.global_position = Vector3(sx, g + 0.12, sz)
			explorer.velocity = Vector3.ZERO
			_aim_at(target)
			explorer.camera.make_current()
			await _frames(12)
			_aim_at(target)
			await _frames(12)
			await _capture("closeup-%s-%s" % [zone, fid])
			var cam: Camera3D = explorer.camera
			print("V460_CLOSEUP %s %s %s stand=(%.2f,%.2f,%.2f) target=(%.2f,%.2f,%.2f) cam=(%.2f,%.2f,%.2f) fov=%.1f" % [
				zone, fid, puff_name, sx, g + 0.12, sz, target.x, target.y, target.z,
				cam.global_position.x, cam.global_position.y, cam.global_position.z, cam.fov])
	print("V460_DONE")
	_complete()
