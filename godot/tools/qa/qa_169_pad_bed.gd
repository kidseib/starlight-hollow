extends "res://tools/qa/qa_base.gd"

## The Falls pads' landing beds (169), measured on the merged tree.
##
## The pad merge (168) moved `pad-shelf-north` from (4.2, 21.65) to (7.0, 20.2),
## but the Falls ground dressing still cleared the old spot, so a boulder stood on
## the new bed. This probe measures what the dress actually puts on each bed: for
## every piece whose footprint reaches inside 1.6 m of a pad's centre, the top of
## that piece over the pad's ground. Nothing taller than 0.25 m may stand there.
##
## The footprint is the world box of the instance's mesh, so a wide piece that
## leans in is caught even when its centre is outside the bed. Two stills are
## saved from the child's own camera: the north pad, and the north pad with the
## boulder that used to stand on it.
##
## Run windowed: the engine grab needs a real frame.

const OUT := "docs/qa/169-falls-pad-bed"
const BED_RADIUS := 1.6
const BED_TALL := 0.25


func _scenario() -> void:
	if DisplayServer.get_name() == "headless":
		_check(false, "the stills probe needs a window")
		return
	await _wait_control()
	if not await _go("falls", true):
		_check(false, "the probe reaches the Falls")
		return
	var island = game.island
	var ex = game.explorer
	await _seconds(1.6)
	var dress: Node3D = island.falls_dress
	_check(is_instance_valid(dress), "the Falls carries its ground dressing")
	var pads: Array = island.bounce_pads
	_check(pads.size() == 3, "the Falls carries three leaf pads (%d)" % pads.size())
	if not is_instance_valid(dress) or pads.size() != 3:
		return
	for pad in pads:
		print("BED_PAD id=%s at=%s ground=%.2f" % [pad.id, str(pad.position), pad.ground])
	# 1. The measurement, before anything else in the frame touches the pads.
	_measure_beds(dress, pads)

	# 2. The two stills. The chase camera stands 4 m behind her, so she faces the
	#    pad and the frame holds it at the size a child sees it.
	await _stand(Vector2(7.0, 22.3))
	await _aim_at(Vector3(7.0, 0.55, 20.2))
	await _seconds(1.0)
	await _capture("169-01-north-pad")
	print("BED_SHOT 169-01 stand=%s cam=%s third=%s blocked=%s" % [
		str(ex.global_position.round()), str(ex.camera.global_position.round()),
		str(ex.third_person), str(ex.camera_blocked),
	])
	#    From the north-west, so the pad and the boulder beside it share a frame.
	await _stand(Vector2(4.9, 21.6))
	await _aim_at(Vector3(6.7, 0.70, 19.6))
	await _seconds(1.0)
	await _capture("169-02-north-pad-boulder")
	print("BED_SHOT 169-02 stand=%s cam=%s" % [
		str(ex.global_position.round()), str(ex.camera.global_position.round()),
	])
	print("BED_STILLS out=%s shots=2" % OUT)
	_complete()


## For each pad, walk every instance of every Falls dress batch and read the
## piece's own vertices, not its box: a grass clump's box is square, and the
## corner of that square is empty air where no blade stands. A vertex inside the
## bed that is 0.25 m over the pad's ground is a real piece of ground standing in
## the place the child has to land.
func _measure_beds(dress: Node3D, pads: Array) -> void:
	for pad in pads:
		var centre := Vector2(pad.position.x, pad.position.z)
		var floor_y: float = float(pad.ground)
		var tall := 0
		var near := 0
		var worst := -999.0
		var worst_name := ""
		var worst_gap := 99.0
		for child in dress.get_children():
			var batch := child as MultiMeshInstance3D
			if batch == null or batch.multimesh == null:
				continue
			var mesh: Mesh = batch.multimesh.mesh
			if mesh == null:
				continue
			var to_world := batch.global_transform
			for i in batch.multimesh.instance_count:
				var xform := to_world * batch.multimesh.get_instance_transform(i)
				for surface in mesh.get_surface_count():
					var arrays := mesh.surface_get_arrays(surface)
					var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
					for point in points:
						var world: Vector3 = xform * point
						var gap := Vector2(world.x, world.z).distance_to(centre)
						if gap >= BED_RADIUS:
							continue
						near += 1
						var top: float = world.y - floor_y
						if top > worst:
							worst = top
							worst_name = batch.name
						if top > BED_TALL:
							tall += 1
							worst_gap = minf(worst_gap, gap)
		print("BED_MEASURE pad=%s near_verts=%d tall_verts=%d tallest=%.2f at=%s closest=%.2f" % [
			pad.id, near, tall, worst, worst_name, worst_gap,
		])
		_check(tall == 0, "%s: nothing taller than %.2f m within %.1f m of the pad centre (%d vertices, tallest %.2f m at %.2f m)" % [
			pad.id, BED_TALL, BED_RADIUS, tall, worst, worst_gap,
		])


## Put her on the ground at a spot and clear the velocity, so the chase camera
## settles behind her before the frame is saved.
func _stand(at: Vector2) -> void:
	var ex = game.explorer
	ex.global_position = Vector3(at.x, game.island._ground_at(at.x, at.y) + 0.10, at.y)
	ex.velocity = Vector3.ZERO
	await _frames(6)
