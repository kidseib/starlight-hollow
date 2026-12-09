class_name LedgeShelf
extends Node3D

## A stone shelf with one flat top, 2.1 m above the ground and one reachable
## lip. The top is above a jump's feet height, so the child cannot stand on it
## by jumping: they must jump into the lip and pull up. The grab is the only
## way onto it; the sides are straight, so there is no ramp to walk.

const LIP := 0.16

var top := 0.0
var face := Vector3(0, 0, 1)
var grab_reach := 1.05
var stand := Vector3.ZERO


func setup(at: Vector3, ground: float, height: float) -> void:
	position = Vector3(at.x, ground, at.z)
	top = ground + height
	stand = Vector3(at.x, top + 0.6, at.z)
	face = Vector3(0, 0, 1)
	var stone := Scenery.material(Color("#8d8574"), 0.08)
	var moss := Scenery.material(Color("#6f8f52"), 0.12)
	var warm := Scenery.material(Color("#c8b58a"), 0.1)
	# One block, slightly tapered, plus a mossy lip and a warm top face.
	var block := Scenery.box(self, Vector3(1.9, height, 1.7), Vector3(0, height * 0.5, 0.0), stone)
	block.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	Scenery.box(self, Vector3(2.05, LIP, 1.85), Vector3(0, height - LIP * 0.5, 0.0), warm)
	Scenery.box(self, Vector3(1.6, 0.06, 1.35), Vector3(0, height + 0.03, -0.1), moss)
	Scenery.box(self, Vector3(0.5, 0.5, 0.28), Vector3(-0.6, 0.25, 0.86), stone)
	Scenery.box(self, Vector3(0.62, 0.34, 0.3), Vector3(0.55, 0.17, 0.88), stone)
	Scenery.column(self, 0.09, 0.5, Vector3(0.72, 0.9, 0.9), moss, 7)
	for step in 3:
		Scenery.orb(self, 0.11 - step * 0.02, Vector3(0.9 - step * 0.35, height - 0.12, 0.9), moss)
	var body := StaticBody3D.new()
	body.name = "LedgeBody"
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(2.05, height, 1.85)
	shape.shape = box
	shape.position = Vector3(0, height * 0.5, 0)
	body.add_child(shape)
	add_child(body)
	add_to_group("ledge_shelves")
	print("LEDGE built at=%s ground=%.2f top=%.2f body=%s" % [str(at.round()), ground, top, str(box.size)])


## The hands (feet + 1.35 m) are at the lip, the child is outside the face and
## close enough to put both hands on it.
func can_grab(feet: Vector3) -> bool:
	if feet.y > top - 0.05 or feet.y < top - 1.60:
		return false
	var flat := Vector2(feet.x - position.x, feet.z - position.z)
	if flat.dot(Vector2(face.x, face.z)) < 0.45:
		return false
	if flat.length() > 2.35:
		return false
	var hands := feet.y + 1.35
	return absf(hands - top) < 0.95


func hang_point() -> Vector3:
	return Vector3(position.x, top - 1.32, position.z + 1.35)


func top_point() -> Vector3:
	return stand


func height_above_ground() -> float:
	return top - position.y
