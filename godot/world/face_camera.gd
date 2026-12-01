class_name FaceCamera
extends Node3D

## Yaw-only camera-facing pivot for signs, labels and answer assemblies.


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	var offset: Vector3 = camera.global_position - global_position
	if offset.length_squared() > 0.04:
		global_rotation = Vector3(0, atan2(offset.x, offset.z), 0)
