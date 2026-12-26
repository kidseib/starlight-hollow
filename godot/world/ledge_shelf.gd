class_name LedgeShelf
extends Node3D

## A stone shelf with one flat top 3.19 m over the ground (a 2.9 m block on a
## 0.29 m base) and one reachable lip.
## The top is above a jump's feet height plus the floor snap, so the child
## cannot stand on it by jumping: they must run at the lip and pull up. The
## grab is the only way onto it; the sides are straight, so there is no ramp
## to walk.

## The catch and the reach share these numbers, so they cannot disagree.
const HANDS := 1.35
const HANDS_SLOP := 0.95
const CATCH_OUT_MAX := 1.45
const CATCH_SIDE_MAX := 1.55
const GRAB_OUT_MIN := 0.05
const GRAB_OUT_MAX := 2.35
const GRAB_SIDE_MAX := 2.35
const QA_LOG := "STARLIGHT_QA_LEDGE_LOG"

var top := 0.0
var face := Vector3(0, 0, 1)
var stand := Vector3.ZERO


## `rock` lets a zone pass its own stone (dark, stone, pale, moss, warm), so the
## shelf belongs to the band it stands in. Empty keeps the grey defaults.
func setup(at: Vector3, ground: float, height: float, rock: Array = []) -> void:
	position = Vector3(at.x, ground, at.z)
	top = ground + height
	stand = Vector3(at.x, top + 0.6, at.z)
	face = Vector3(0, 0, 1)
	# Four stone tints so the stack reads as rock, not a painted box.
	var dark := Scenery.material(Color("#5f5849") if rock.is_empty() else rock[0], 0.06)
	var stone := Scenery.material(Color("#8d8574") if rock.is_empty() else rock[1], 0.08)
	var pale := Scenery.material(Color("#b4a88e") if rock.is_empty() else rock[2], 0.08)
	var moss := Scenery.material(Color("#6f8f52") if rock.is_empty() else rock[3], 0.12)
	var warm := Scenery.material(Color("#e8cf95") if rock.is_empty() else rock[4], 0.22)
	# The collision block never changes: 2.05 x height x 1.85, top = ground +
	# height. Every piece below sits outside it and carries no collision.
	# 464: the stone block's top sat on the warm lip's top at 0.00 mm (32,300
	# cm2) and its front face on upright 0's back at 0.00 mm (14,508 cm2).
	# The block top now stands 5 mm below the lip top (hidden under the lip);
	# the collision block below still uses `height` unchanged.
	# 503: the block ran up through the lip and band: its top sat 5 mm under the
	# lip top (coplanar 32300 cm2) and its sides cut the lip and band bottom
	# caps (8 + 8 crossings). Stack now: block 0..height-0.37, band
	# height-0.35..height-0.30, lip height-0.28..height, 20 mm gaps between.
	# Block bottom sits 20 mm into the ground so it does not share the upright 0
	# bottom plane at 0.00 mm (458 guard, 0.50 cm2). Top 2.53, 20 mm under the
	# band bottom at height-0.35 (2.55).
	var block := Scenery.box(self, Vector3(1.9, height - 0.35, 1.7), Vector3(0, (height - 0.35) * 0.5 - 0.02, 0.0), stone)
	block.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	# A fractured trail-side face: four uprights of different widths and
	# heights, each set a little further out than the last, with a dark gap
	# between the second and third that reads at 8 m.
	# 464: the uprights and chunks shared side faces (1,117.99 cm2 at 0.00 mm),
	# touched the lip (580 cm2) and shared bottom faces in the ground (38.5 to
	# 126 cm2). Upright 0 now reaches 4 mm into the block, upright 2 is 4 mm
	# narrower at its hidden inner edge and reaches 5 mm up into the lip, and
	# each foot sits at its own small depth (-6 to -20 mm) so no two bottom
	# faces are coplanar. Visible outer faces and heights stay the same where
	# they show.
	var uprights := [
		[Vector3(0.62, 2.34, 0.10), Vector3(-0.63, 1.17, 0.896), pale],
		[Vector3(0.74, 1.726, 0.09), Vector3(-0.02, 0.857, 0.94), dark],
		[Vector3(0.58, 2.538, 0.10), Vector3(0.644, 1.261, 0.91), stone],
		[Vector3(0.40, 0.972, 0.09), Vector3(0.34, 0.474, 0.97), pale],
	]
	for u in uprights:
		Scenery.box(self, u[0], u[1], u[2])
	# Two fallen chunks at the foot and a low rounded one, all below the reach
	# of a jump and none of them a step to the top.
	Scenery.box(self, Vector3(0.56, 0.476, 0.5), Vector3(-0.55, 0.222, 1.12), dark)
	Scenery.box(self, Vector3(0.5, 0.34, 0.42), Vector3(0.58, 0.15, 1.18), stone)
	Scenery.orb(self, 0.24, Vector3(0.06, 0.12, 1.28), stone)
	# The warm lip: thicker than the face, a hand's width proud, with a second
	# pale band under it so the eye finds the one line the hands can catch.
	Scenery.box(self, Vector3(2.18, 0.28, 1.98), Vector3(0, height - 0.14, 0.0), warm)
	# 503: pale band sits 20 mm under the lip (2.55..2.60 local) and 20 mm over
	# the block top, so no bottom cap cuts another piece.
	Scenery.box(self, Vector3(2.24, 0.05, 2.04), Vector3(0, height - 0.325, 0.0), pale)
	# Moss on the lip and running down the joints of the face.
	# 464: the moss back face sat on the block back face at 0.00 mm (946 cm2);
	# it now reaches 4 mm into the block.
	Scenery.box(self, Vector3(1.72, 0.07, 1.5), Vector3(0, height - 0.02, -0.096), moss)
	# 503: the top patch drops 120 mm (height - 0.46) so it clears the pale band
	# bottom cap at height - 0.35 (2 crossings, 0.45 m).
	for spot in [Vector3(-0.42, height - 0.46, 0.93), Vector3(0.5, height - 0.62, 0.94), Vector3(-0.1, height - 1.1, 0.9), Vector3(0.72, height - 1.55, 0.92)]:
		var patch := Scenery.box(self, Vector3(0.3, 0.08, 0.03), spot, moss)
		patch.rotation.z = 0.18 if spot.x < 0.0 else -0.12
	# A worn way in from the trail: flat stones on the ground, no collision.
	for step in 5:
		Scenery.column(self, 0.26 - step * 0.02, 0.03, Vector3(0.1 * sin(step * 1.3), 0.02, 1.55 + step * 0.62), pale, 7)
	# The worn way continues back toward the Falls trail (the trail runs at x=0,
	# this shelf at x=6.5), so the eye has a line to follow from the arch.
	for step in 4:
		Scenery.column(self, 0.24 - step * 0.02, 0.03, Vector3(-1.3 - step * 0.95, 0.02, 3.9 + step * 0.55), pale, 7)
	# Moss tufts at the lip ends, so the warm line has two anchors.
	Scenery.orb(self, 0.11, Vector3(-1.0, height - 0.16, 0.96), moss)
	Scenery.orb(self, 0.08, Vector3(0.98, height - 0.18, 0.95), moss)
	# A broken rock band around the shelf. From the worn way the 1.9 x 2.9 m face
	# read as one flat grey slab; eight broken stones at its sides and back, one
	# hip stone on the top rear edge and two fallen at the foot give it an
	# irregular outline and a warm stone value against the green. Every piece is
	# outside the 2.05 x 1.85 m collision box and carries no body of its own, so
	# the top, the lip line and the reach onto it are exactly as they were.
	var rock_ring := [
		[-1.34, 0.34, 0.36, 0.62, 0.52], [-1.30, 1.10, 0.30, 0.46, 0.44],
		[1.33, 0.26, 0.40, 0.58, 0.50], [1.31, 0.98, 0.28, 0.42, 0.40],
		[-1.36, 1.80, 0.22, 0.34, 0.32], [1.35, 1.74, 0.20, 0.32, 0.30],
		[-0.60, -1.24, 0.16, 0.54, 0.48], [0.62, -1.26, 0.14, 0.48, 0.42],
		[-0.72, -0.72, height - 0.26, 0.40, 0.34], [0.68, -0.74, height - 0.22, 0.36, 0.30],
	]
	var rock_rng := RandomNumberGenerator.new()
	rock_rng.seed = 0x1841
	var band := MultiMesh.new()
	band.transform_format = MultiMesh.TRANSFORM_3D
	band.mesh = Scenery.boulder_mesh(rock_rng)
	band.instance_count = rock_ring.size()
	for i in rock_ring.size():
		var p: Array = rock_ring[i]
		var s: float = float(p[3])
		var basis := Basis(Vector3.UP, rock_rng.randf() * TAU)
		basis = basis.scaled(Vector3(s, s * float(p[4]), s))
		band.set_instance_transform(i, Transform3D(basis, Vector3(float(p[0]), float(p[1]), float(p[2]))))
	var band_node := MultiMeshInstance3D.new()
	band_node.name = "LedgeRockBand"
	band_node.multimesh = band
	band_node.material_override = stone
	add_child(band_node)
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
	if OS.get_environment(QA_LOG) == "1":
		print("LEDGE built at=%s ground=%.2f top=%.2f body=%s verts=%d" % [str(at.round()), ground, top, str(box.size), uprights.size()])

## Outward distance from the face and the sideways distance beside it, in one
## place so the catch and the reach share the same face.
func face_out(feet: Vector3) -> Vector2:
	var flat := Vector2(feet.x - position.x, feet.z - position.z)
	var out := flat.dot(Vector2(face.x, face.z))
	return Vector2(out, absf(flat.x * face.z - flat.y * face.x))


## The hands (feet + HANDS) are at the lip, the child is outside the face and
## close enough to put both hands on it.
func can_grab(feet: Vector3) -> bool:
	if feet.y > top - 0.05 or feet.y < top - 1.60:
		return false
	var f := face_out(feet)
	if f.x < GRAB_OUT_MIN or f.x > GRAB_OUT_MAX or f.y > GRAB_SIDE_MAX:
		return false
	return absf(feet.y + HANDS - top) < HANDS_SLOP


## At the press: the child stands at the wall, close enough to put both hands
## up on the lip as the jump starts. Narrow on purpose: the far catch stays the
## airborne one, and CATCH_OUT_MAX is under half of GRAB_SIDE_MAX.
func can_reach(feet: Vector3) -> bool:
	if feet.y > top - 1.55 or feet.y < position.y - 0.2:
		return false
	var f := face_out(feet)
	return f.x > GRAB_OUT_MIN and f.x < CATCH_OUT_MAX and f.y < CATCH_SIDE_MAX


func hang_point() -> Vector3:
	return Vector3(position.x, top - 1.32, position.z + 1.35)


func top_point() -> Vector3:
	return stand

