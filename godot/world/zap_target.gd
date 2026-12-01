class_name ZapTarget
extends StaticBody3D

signal zapped


func _init(size := Vector3.ONE) -> void:
	collision_layer = 2
	collision_mask = 0
	var collider := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	collider.shape = box
	add_child(collider)


func zap() -> void:
	zapped.emit()
