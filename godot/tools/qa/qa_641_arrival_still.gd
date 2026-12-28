extends "res://tools/qa/qa_base.gd"

## 641b: the PATH5 arrival view, the same stand, look and camera that
## qa_372_market_check measures its spire occlusion from (ARRIVAL (15.0,
## -4.666667), look (5.6, height+5.2, 1.0), chase camera 12 frames after the
## stand). One still plus the pad and pickup screen positions, to judge whether
## pad2 is really hidden on arrival.

const ARRIVAL := Vector2(15.0, -4.666667)


func _scenario() -> void:
	await _skip_cinematic()
	await _seconds(0.6)
	_ensure_playing()
	await _seconds(4.0)
	var world = game.world
	var island = game.island
	explorer.third_person = true
	explorer.set_active(true)
	var arr_g: float = float(island._ground_at(ARRIVAL.x, ARRIVAL.y))
	var look_arr := Vector3(5.6, float(world.height_at(5.6, 1.0)) + 5.2, 1.0)
	explorer.global_position = Vector3(ARRIVAL.x, arr_g + 0.12, ARRIVAL.y)
	explorer.velocity = Vector3.ZERO
	_aim_at(look_arr)
	await _seconds(0.8)
	explorer.camera.make_current()
	await _frames(12)
	var cam: Camera3D = explorer.camera
	var fun = island.get("fun_pass")
	var pads: Array = []
	var pickups: Array = []
	if fun != null:
		for p in fun.pads:
			var n = p.get("node") if p is Dictionary else p
			if n is Node3D:
				pads.append((n as Node3D).global_position)
		for p in fun.pickups:
			if p is Dictionary:
				var b = p.get("base")
				if b is Vector3:
					pickups.append(b)
			elif p is Node3D:
				pickups.append((p as Node3D).global_position)
	print("ARR641 cam=%s child=%s look=%s fov=%.1f" % [str(cam.global_position), str(explorer.global_position), str(look_arr.round()), cam.fov])
	for i in pads.size():
		var pp: Vector3 = pads[i] + Vector3(0, 0.5, 0)
		var sp := cam.unproject_position(pp)
		print("ARR641 pad%d pos=%s screen=(%.0f,%.0f) in_frustum=%s in_view=%s" % [
			i, str(pads[i].round()), sp.x, sp.y, str(cam.is_position_in_frustum(pp)), str(not cam.is_position_behind(pp))])
	if pickups.size() > 27:
		var p27: Vector3 = pickups[27] + Vector3(0, 0.45, 0)
		var sp27 := cam.unproject_position(p27)
		print("ARR641 pickup27 pos=%s screen=(%.0f,%.0f) in_frustum=%s" % [
			str(pickups[27]), sp27.x, sp27.y, str(cam.is_position_in_frustum(p27))])
	await _capture("641-arrival-path5")
	_complete()
