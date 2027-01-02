extends Node3D

## Piece 688: the push-roll stand. One big round stone sits at the head of a
## shallow trough that points at a glowing ring of the same size. The child
## walks into the stone and it rolls ahead of her along the trough; at the ring
## it seats, the ring lights and a stone gate beside the ring sinks to open a
## small nook. No button, no prompt, no text.
##
## Rules (docs/qa/690a-push-roll-fix.md, docs/qa/688-push-roll.md):
## - The ball has a real body (StaticBody3D, sphere, layer 1) that moves with
##   it; its centre is also clamped to the trough line in code, so it cannot
##   leave the trough, fall or be lost.
## - It moves only while the child's body touches it (flat gap < BALL_R +
##   CHILD_R + PUSH_EXTRA) and her own movement along the trough axis points
##   into it. Sideways contact along the trough axis is zero: no push, and she
##   is held on the surface (never through it). A diagonal push rolls it and
##   holds her on the surface.
## - Push speed is capped at MAX_PUSH (2.6 m/s). With no contact it coasts to a
##   stop in under 0.2 s and stays where it stopped. Pushing from the ring side
##   rolls it back toward the head (clamped at 0).
## - At the ring (s >= length - SEAT_R) it seats: ring lights (bright gold,
##   larger), a soft chime plays, the save flag is written, then the gate sinks
##   fully under the ground over GATE_TIME (one step under reduced motion).
## - First touch plays a soft creak from the existing sound bank.
## - The save keeps ONE thing: story["roll-grove"] = true (the homed flag). The
##   ball's resting spot between the start and the ring is not saved.
## - Tick work happens only within TICK_RANGE (25 m) of the stand; after the
##   gate is open the stand still holds the child off the seated ball.

signal seated
signal touched

const BALL_R := 0.55
## The stone's body sphere is the visible ball (r 0.55, shape margin 0), so the
## child's capsule (r 0.33) touches it at 0.88 m. The stand's hold ring sits at
## 1.20 m (below): the child runs at 6.8 m/s (0.113 m per physics step), so from
## the 1.20 m ring her step ends at 1.087 m, still outside the 0.88 m contact.
## She never clips the body while pushing, so her speed is not zeroed by it and
## the stone rolls at the 2.6 m/s cap. (With the ring at 0.95 m the body capped
## the step and the stone rolled at only 2.31 m/s: see 690a record.) 695b: the
## hold ring moved from 1.00 m to 1.20 m so the seated, lit hoop clears her
## capsule: her nearest surface is 1.20 - 0.33 = 0.87 m from the ball centre,
## and the lit hoop outer is 0.68 * 1.22 = 0.83 m, so 0.04 m clear on every
## side. At 1.00 m the 695 lit hoop (outer 1.098 m) crossed the capsule by
## 0.428 m.
const BODY_R := BALL_R
const CHILD_R := 0.33
const PUSH_EXTRA := 0.04
## Hold radius: r_sum + PUSH_EXTRA + HOLD_EXTRA = 1.20 m (0.88 + 0.04 + 0.28).
## Touch radius: hold radius plus TOUCH_BAND = 1.26 m, so a walk into the stone,
## a diagonal or a side approach are caught while touching stays true (no
## flicker) and the child is pressed onto the 1.20 m ring.
const TOUCH_BAND := 0.06
const HOLD_EXTRA := 0.28
const MAX_PUSH := 2.6
const COAST := 12.0
const SIDE_MIN := 0.30
const SEAT_R := 0.25
const GATE_TIME := 0.9
const TICK_RANGE := 25.0

const NOOK_HALF := 1.0
const WALL_T := 0.25
const NOOK_H := 1.9
const OPEN_HALF := 0.86
const GATE_H := 1.75
## 690a: GATE_SINK is GATE_H + 0.05, so the open gate top sits 0.05 m below the
## nook floor and no 0.10 m slab lip stays across the open doorway.
const GATE_SINK := GATE_H + 0.05

const GOLD_COLOR := Color("#ffd489")
## 690c: pale champagne gold; at dusk the warm ambient turns a saturated gold
## into a dim rust arc, a pale, cooler gold still reads as a gold hoop.
const GOLD_OFF := Color("#efdfb4")
const GOLD_GLOW := 1.6
## 695: the unlit ring read as a thin sliver at 21 m (about 33 x 6 px on a
## 1920 frame, eye level 38 x 5 px). 695b: 695's wider hoop (outer 0.90, lit
## 1.098) passed through the child capsule (nearest surface 0.67 m at the old
## 1.00 m hold ring) and the tube dipped 0.075 m into the rail tops (0.14 m).
## 695b shrank the hoop to outer 0.68 / tube 0.18 at centre y 0.27 so it cleared
## the capsule at the 1.20 m hold ring, but that cancelled 695's enlargement
## (33 x 7 px at 21.8 m) and the held-W frame-end drift still overlapped the
## lit hoop (697 audit: -0.020 to -0.050 m).
## 698: the hoop is raised above the child capsule and made wide again. The
## real Explorer capsule is 1.500 m high at node y 0.730, so its top is 1.48 m
## above her feet. With centre y 1.74 and the lit tube radius 0.14 * 1.22 =
## 0.1708, the lowest lit tube point is 1.569 m above the ring origin, clear of
## her capsule on all four sides at rest and while W is held (no child can
## stand in the hoop; the stone rolls under it). Outer 0.92 / tube 0.28 gives
## the old wide hoop (unlit outer 0.92, lit 1.122) and clears the 0.14 m rails
## and the 0.20 m far end stop by more than 1.3 m. The hole clears the seated
## stone. Same torus mesh, 1 draw, 384 tris, same gold material, lit scale 1.22.
const RING_R := 0.92
const RING_TUBE := 0.28
const RING_Y := 1.74
## 695: one short soft pale-champagne glow at the ring so the stand reads from
## the path (no shadow, no mesh, no extra draw). Quiet: small energy and short
## range, and it is the same absolute light at every hour.
const GLOW_ENERGY := 0.30
const GLOW_RANGE := 5.0
## 703: the lit gold gets a deeper warm emission colour (was the cream #ffe1ad
## on Forward+), which clipped to a flat near-white slab at night (hoop core
## 249/255; the nook gold bars and gate seam also went white). Energy stays
## 1.376. The hoop gets its own material with this colour and a tube-UV gradient
## (bright top ridge, softer outer and inner, dim underside), so it reads as a
## shaped glowing ring with a visible edge. Unlit, the hoop still shares
## gold_mat with the nook gold and nothing changes when off.
const LIT_GOLD_COLOR := Color("#ab8d59")
const RING_SHADE_RIDGE := 1.0
const RING_SHADE_OUTER := 0.70
const RING_SHADE_INNER := 0.62
const RING_SHADE_UNDER := 0.34
## 703: dim stone contact for the raised hoop: a low base ring resting on the
## trough end and two slim posts from it up into the hoop rim (visual only, no
## collider, no light). Outer 0.84 keeps 0.03 m clear of the child's capsule at
## the 1.20 m hold ring (nearest capsule surface 0.87 m from the ring centre).
const BASE_RING_INNER := 0.68
const BASE_RING_OUTER := 0.84
const BASE_RING_Y := 0.22
const POST_R := 0.78
const POST_TOP := 1.70
const POST_W := 0.06

## Two shared surfaces for every push-roll stand: Grove stone and moss. The gold
## is per stand, so one stand's lit state never lights another stand's gold.
static var _stone: StandardMaterial3D
static var _moss: StandardMaterial3D
static var _unit_box: BoxMesh

var save
var spec: Dictionary = {}
var flag := ""
var length := 9.0
var from_at := Vector3.ZERO
var dir := Vector3(0, 0, -1)
var ring_at := Vector3.ZERO
var nook_at := Vector3.ZERO
var homed := false
var lit := false
var s := 0.0
var ball_vel := 0.0
var gate_open := 0.0
var gate_closed_y := 0.0
var ball: Node3D
var ball_body: StaticBody3D
var ring_node: Node3D
var ring_mesh: MeshInstance3D
var gate: Node3D
var gate_body: StaticBody3D
var gate_seam: MeshInstance3D
var nook_gold: MultiMeshInstance3D
var walls_body: StaticBody3D
## 742: the hoop, its two posts and the base ring are solid. One layer-1 body
## under Ring: two post boxes, a base-band ring (7 of 12 boxes since 744) and a
## 24-box ring for the hoop (unlit and lit size, one set enabled at a time). In
## camera_ignored_solids so the chase arm never catches on the hoop; a sightline
## rule in Explorer stops the boom on the near side of the hoop when it sits
## between the camera and the child.
## 744: the base band had all 12 boxes, which made the ring a cage: a running
## jump from the east could land inside the 0.68 m inner radius and the child
## could not get out (743 audit). Boxes 4..8 are removed (the west half, toward
## the nook): the band is open from 108.14 to 251.86 deg at its inner corners, a
## 143.72 deg opening with the west post standing free in it. Every walk-in from
## north, south, east and north-east still meets a solid base box; from inside
## the child walks and jumps out on either side of the west post (measured end
## 8.94 m from the axis). The visible base ring is unchanged.
const RING_BOX_SEG := 24
const BASE_BOX_SEG := 12
const BASE_BOX_OPEN := [4, 5, 6, 7, 8]
## 742: top of the base-ring collider. The visible band tops at 0.30 m above
## the ring origin; the capsule's vertical side starts about 0.30 m above the
## ring origin, so a 0.30 m top edge met the bottom sphere and let it ride up on
## a diagonal approach (measured lift 0.19 m). 0.50 m meets the vertical side.
const BASE_COL_TOP := 0.50
## 754: the seven unlit hoop boxes that face the closed nook gate (135..225 deg,
## indices 9..15).  They keep their inner face on the art inner radius (0.64 m)
## but stop at radial 0.66 m on the outside: a child capsule flush against the
## closed gate face (x 32.55) has its core at x 32.88, and with the full 0.92 m
## outer radius the nearest box corners sat 0.33..0.38 m from her core and
## pinched her (capsule 0.33 + box margin 0.04).  At 0.66 m the nearest corner
## is 0.453 m from that core line.  The other 17 hoop boxes, the 24 lit-hoop
## boxes, the posts and the base boxes are unchanged; the art is unchanged.
const HOOP_GATE_BOXES := [9, 10, 11, 12, 13, 14, 15]
const HOOP_GATE_OUTER := 0.66
var ring_body: StaticBody3D
var hoop_boxes: Array[CollisionShape3D] = []
var hoop_boxes_lit: Array[CollisionShape3D] = []
var gold_mat: StandardMaterial3D
var ring_lit_mat: StandardMaterial3D
var lit_count := 0
var lit_msec := -1
var gate_start_msec := -1
var seat_distance := 99.0
var gate_started_at := -1.0
var sound_events: Array[String] = []
var _prev_child := Vector3.ZERO
var _child_known := false
var _was_touching := false
var _mid := Vector3.ZERO
var _yaw_nook := 0.0
var explorer_ref: Explorer


static func _surfaces() -> void:
	if _stone != null:
		return
	_stone = Scenery.material(Color("#8a7658"), 0.02)
	_moss = Scenery.material(Color("#6f9a52"), 0.06)
	_unit_box = BoxMesh.new()
	_unit_box.size = Vector3.ONE


func setup(owner_save, what: Dictionary) -> void:
	save = owner_save
	spec = what
	flag = String(what.get("flag", ""))
	length = float(what.get("length", 9.0))
	var at: Array = what.get("at", [0, 0, 0])
	var d: Array = what.get("dir", [0, -1])
	from_at = Vector3(float(at[0]), float(at[1]), float(at[2]))
	dir = Vector3(float(d[0]), 0.0, float(d[1])).normalized()
	var nk: Array = what.get("nook", [0, 0, 0])
	nook_at = Vector3(float(nk[0]), float(nk[1]), float(nk[2]))


func _ready() -> void:
	_surfaces()
	gold_mat = Scenery.material(GOLD_OFF, 0.0)
	ring_lit_mat = _ring_lit_material()
	add_to_group("roll_stands")
	ground_at_points()
	# The stand node sits at the trough head; everything below is local to it.
	position = Vector3(from_at.x, from_at.y, from_at.z)
	ring_at = from_at + dir * length
	_mid = from_at + dir * (length * 0.5)
	homed = is_instance_valid(save) and bool(save.story.get(flag, false))
	# 752: open the seat journal handle now (build time), so the sit frame only
	# appends a line. A stand that is already homed can never seat again.
	if not homed and is_instance_valid(save) and save.has_method("prepare_story_journal"):
		save.prepare_story_journal()
	s = length if homed else 0.0
	lit = homed
	gate_open = 1.0 if homed else 0.0
	_build()
	_place_ball(0.0, false)
	_apply_gate()
	_apply_lit_look()
	seated.connect(_on_seated)
	touched.connect(_on_touched)
	_warm_lit_gold()


## 690d: pre-warm the lit gold look (emission on, the lit albedo) during the
## level's first frames, before the seat window samples: a 0.02 m quad in the
## stand's own lit gold, 0.4 m under the ground, drawn for three frames and then
## freed. The first lit frame then pays no shader or material setup.
## 703: the quad wears the hoop's own lit material (a gold_mat duplicate with the
## emission gradient texture), so the texture and the emission shader are both
## warm before the seat frame swaps it onto the hoop.
func _warm_lit_gold() -> void:
	if lit or ring_lit_mat == null:
		return
	var q := QuadMesh.new()
	q.size = Vector2(0.02, 0.02)
	var w := MeshInstance3D.new()
	w.mesh = q
	w.material_override = ring_lit_mat
	w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.position = Vector3(0.0, -0.4, 0.0)
	add_child(w)
	for i in 3:
		await get_tree().process_frame
	if is_instance_valid(w):
		w.queue_free()


## Drop the three anchor points onto the ground (the ground the terrain has).
func ground_at_points() -> void:
	from_at.y = GroundProbe.height(self, from_at.x, from_at.z, from_at.y)
	ring_at = from_at + dir * length
	ring_at.y = GroundProbe.height(self, ring_at.x, ring_at.z, from_at.y)
	nook_at.y = GroundProbe.height(self, nook_at.x, nook_at.z, from_at.y)
	_mid = from_at + dir * (length * 0.5)
	_mid.y = (from_at.y + ring_at.y) * 0.5


# --- geometry -----------------------------------------------------------------


func _box(parent: Node3D, size: Vector3, at: Vector3, mat: Material) -> MeshInstance3D:
	return Scenery.box(parent, size, at, mat)


## One MultiMesh from [size, at] or [size, at, yaw] entries. The yaw turns the
## box with the nook (the walls and posts are built in nook-local axes).
func _multimesh(parent: Node3D, mat: Material, boxes: Array, name_text: String) -> MultiMeshInstance3D:
	var mmi := MultiMeshInstance3D.new()
	mmi.name = name_text
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _unit_box
	mm.instance_count = boxes.size()
	for i in boxes.size():
		var b: Array = boxes[i]
		var size: Vector3 = b[0]
		var at: Vector3 = b[1]
		var yaw := float(b[2]) if b.size() > 2 else 0.0
		var basis := Basis(Vector3.UP, yaw) * Basis.from_scale(size)
		mm.set_instance_transform(i, Transform3D(basis, at))
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mmi)
	return mmi


## Every fixed block of the stand, in stand-local coordinates (origin at the
## trough start on the ground, -Z along the trough toward the ring).
func _build() -> void:
	var gy := 0.0
	# Trough: two low rails, a bed strip and two end stops, 1.5 m between rails.
	var stone_boxes: Array = []
	var moss_boxes: Array = []
	var half := 0.75
	stone_boxes.append([Vector3(0.16, 0.14, length + 0.5), Vector3(-half - 0.08, 0.07, -length * 0.5)])
	stone_boxes.append([Vector3(0.16, 0.14, length + 0.5), Vector3(half + 0.08, 0.07, -length * 0.5)])
	stone_boxes.append([Vector3(1.66, 0.20, 0.22), Vector3(0.0, 0.10, 0.28)])
	stone_boxes.append([Vector3(1.66, 0.20, 0.22), Vector3(0.0, 0.10, -length - 0.28)])
	moss_boxes.append([Vector3(1.42, 0.05, length), Vector3(0.0, 0.025, -length * 0.5)])
	# The nook beside the ring: back wall, two side walls, a roof, two posts.
	# The nook node is turned so its local -Z faces the ring; the wall boxes and
	# their colliders carry the same yaw, so the opening faces the ring and the
	# solid walls close the back and the two sides.
	var to_ring := Vector3(ring_at.x - nook_at.x, 0.0, ring_at.z - nook_at.z)
	if to_ring.length() > 0.01:
		to_ring = to_ring.normalized()
	else:
		to_ring = Vector3(1, 0, 0)
	_yaw_nook = atan2(-to_ring.x, -to_ring.z)
	var nook := Node3D.new()
	nook.name = "Nook"
	nook.position = Vector3(nook_at.x - from_at.x, nook_at.y - from_at.y, nook_at.z - from_at.z)
	nook.rotation.y = _yaw_nook
	add_child(nook)
	var nb := Basis(Vector3.UP, _yaw_nook)
	# Local -Z of the nook faces the ring (the opening); +Z is the back wall.
	var span := NOOK_HALF + WALL_T * 0.5
	stone_boxes.append([Vector3(2.0 + WALL_T * 2.0, NOOK_H, WALL_T), nook.position + (nb * Vector3(0.0, NOOK_H * 0.5, span)), _yaw_nook])
	for side in [-1.0, 1.0]:
		stone_boxes.append([Vector3(WALL_T, NOOK_H, 2.0 + WALL_T), nook.position + (nb * Vector3(side * span, NOOK_H * 0.5, 0.0)), _yaw_nook])
		stone_boxes.append([Vector3(0.26, 1.95, 0.34), nook.position + (nb * Vector3(side * (OPEN_HALF + 0.13), 0.975, -NOOK_HALF - 0.06)), _yaw_nook])
	# 690a: the roof covers the back half only (an awning), so the chase camera
	# behind the child looks down into the open nook at the pedestal and floor
	# ring; a slim lintel across the doorway keeps the doorway frame.
	stone_boxes.append([Vector3(2.0 + WALL_T * 2.0 + 0.3, 0.22, 1.05), nook.position + (nb * Vector3(0.0, NOOK_H + 0.11, 0.55)), _yaw_nook])
	stone_boxes.append([Vector3(2.0 + WALL_T * 2.0, 0.16, 0.22), nook.position + (nb * Vector3(0.0, NOOK_H + 0.06, -NOOK_HALF - 0.06)), _yaw_nook])
	# A pedestal in the nook's middle, so the opened nook is never an empty box.
	stone_boxes.append([Vector3(0.42, 0.52, 0.42), nook.position + Vector3(0.0, 0.26, 0.0)])
	moss_boxes.append([Vector3(2.0, 0.04, 2.0), nook.position + Vector3(0.0, 0.02, 0.0)])
	# 703: two slim stone posts from the base ring up into the hoop rim, so the
	# raised hoop reads as held by the stand from the side (same multimesh, same
	# stone surface, 2 boxes = 24 tris, no collider).
	var ring_local := Vector3(ring_at.x - from_at.x, ring_at.y - from_at.y, ring_at.z - from_at.z)
	for side in [-1.0, 1.0]:
		stone_boxes.append([Vector3(POST_W, POST_TOP - BASE_RING_Y, POST_W), ring_local + Vector3(side * POST_R, (POST_TOP + BASE_RING_Y) * 0.5, 0.0)])
	_multimesh(self, _stone, stone_boxes, "StandStone")
	_multimesh(self, _moss, moss_boxes, "StandMoss")
	# The nook wears a warm floor ring (four gold bars turned to make a ring) and
	# a small gold seed on its pedestal, so the opened nook is never an empty box.
	var gold_boxes: Array = []
	for k in 4:
		var ang := float(k) * PI * 0.5 + PI * 0.25
		gold_boxes.append([Vector3(0.80, 0.05, 0.07), nook.position + Vector3(cos(ang), 0.05, sin(ang)) * 0.56, -(ang + PI * 0.5)])
	gold_boxes.append([Vector3(0.22, 0.22, 0.22), nook.position + Vector3(0.0, 0.63, 0.0)])
	nook_gold = _multimesh(self, gold_mat, gold_boxes, "NookGold")
	# The gate: one slab with a gold seam on the face toward the ring. It slides
	# straight down into the ground when the ring lights.
	gate = Node3D.new()
	gate.name = "Gate"
	nook.add_child(gate)
	gate_closed_y = GATE_H * 0.5
	gate.position = Vector3(0.0, gate_closed_y, -NOOK_HALF - 0.02)
	var slab := _box(gate, Vector3(OPEN_HALF * 2.0 + 0.06, GATE_H, 0.22), Vector3.ZERO, _stone)
	slab.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gate_seam = _box(gate, Vector3(OPEN_HALF * 2.0 - 0.22, 0.07, 0.04), Vector3(0.0, 0.16, -0.13), gold_mat)
	gate_seam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gate_body = StaticBody3D.new()
	gate_body.name = "GateBody"
	gate_body.collision_layer = 1
	gate_body.collision_mask = 0
	var gcol := CollisionShape3D.new()
	var gbox := BoxShape3D.new()
	gbox.size = Vector3(OPEN_HALF * 2.0 + 0.3, GATE_H, 0.26)
	gcol.shape = gbox
	gate_body.add_child(gcol)
	gate.add_child(gate_body)
	# Nook walls are solid: one body with three wall boxes, each turned with the
	# nook so the back and sides close the nook and the ring side stays open.
	walls_body = StaticBody3D.new()
	walls_body.name = "NookWalls"
	walls_body.collision_layer = 1
	walls_body.collision_mask = 0
	for w in [[Vector3(2.0 + WALL_T * 2.0, NOOK_H, WALL_T), Vector3(0.0, NOOK_H * 0.5, span)],
			[Vector3(WALL_T, NOOK_H, 2.0 + WALL_T), Vector3(-span, NOOK_H * 0.5, 0.0)],
			[Vector3(WALL_T, NOOK_H, 2.0 + WALL_T), Vector3(span, NOOK_H * 0.5, 0.0)]]:
		var cs := CollisionShape3D.new()
		var sb := BoxShape3D.new()
		sb.size = w[0]
		cs.shape = sb
		cs.position = nook.position + nb * w[1]
		cs.rotation.y = _yaw_nook
		walls_body.add_child(cs)
	add_child(walls_body)
	# The ball: a mossy root-ball with a real body (sphere, layer 1) that moves
	# with it, so nothing can walk through it from the side or after the gate.
	ball = Node3D.new()
	ball.name = "Ball"
	add_child(ball)
	var sphere := Scenery.orb(ball, BALL_R, Vector3.ZERO, _stone)
	sphere.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var band := Scenery.ring(ball, BALL_R - 0.03, 0.075, Vector3.ZERO, _moss)
	band.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ball_body = StaticBody3D.new()
	ball_body.name = "BallBody"
	ball_body.collision_layer = 1
	ball_body.collision_mask = 0
	var bcol := CollisionShape3D.new()
	bcol.name = "BallShape"
	var bshape := SphereShape3D.new()
	bshape.radius = BODY_R
	# Zero shape margin: the contact is set by the radius (BALL_R + CHILD_R =
	# 0.88 m), not by a default 0.04 m skin.
	bshape.margin = 0.0
	bcol.shape = bshape
	ball_body.add_child(bcol)
	ball.add_child(ball_body)
	# The ring the ball seats in, at the far end of the trough.
	ring_node = Node3D.new()
	ring_node.name = "Ring"
	ring_node.position = ring_local
	add_child(ring_node)
	# 690a: a wider, thicker gold ring (radius 0.67, tube 0.10, raised to y 0.06)
	# so the unlit ring reads as gold from the trail-side arrival spot ~9 m away.
	# 690c: raised rim so its face catches the light from afar at both hours;
	# lit is still emission on + 1.22x. 695: wider rim (0.90) and thicker,
	# raised tube (0.26, centre y 0.18) so the hoop reads at 21 m on the path.
	# 695b: 0.68 outer, 0.18 tube, centre y 0.27 (clear of the capsule, but small).
	# 698: wide rim again (0.92 outer, 0.28 tube) lifted to centre y 1.74, above
	# the 1.48 m capsule top, so it clears the child at rest and while W is held
	# and clears the rails and far end stop.
	ring_mesh = Scenery.ring(ring_node, RING_R, RING_TUBE, Vector3(0.0, RING_Y, 0.0), gold_mat)
	ring_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# 703: a dim stone base ring on the trough end carries the two posts (shared
	# stone surface, 1 draw, 16 x 4 torus = 128 tris, no collider, no light).
	var base_ring := MeshInstance3D.new()
	base_ring.name = "BaseRing"
	var base_mesh := TorusMesh.new()
	base_mesh.inner_radius = BASE_RING_INNER
	base_mesh.outer_radius = BASE_RING_OUTER
	base_mesh.rings = 16
	base_mesh.ring_segments = 4
	base_ring.mesh = base_mesh
	base_ring.material_override = _stone
	base_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	base_ring.position = Vector3(0.0, BASE_RING_Y, 0.0)
	ring_node.add_child(base_ring)
	# 742: collision shaped to the visible hoop, posts and base ring (same torus
	# faces, same tube, same posts). Collision only: no mesh, no draw, no pin.
	ring_body = StaticBody3D.new()
	ring_body.name = "StandRing"
	ring_body.collision_layer = 1
	ring_body.collision_mask = 0
	ring_body.add_to_group("camera_ignored_solids")
	ring_node.add_child(ring_body)
	for side: float in [-1.0, 1.0]:
		var post_col := CollisionShape3D.new()
		post_col.name = "PostShape"
		var post_box := BoxShape3D.new()
		post_box.size = Vector3(POST_W, POST_TOP - BASE_RING_Y, POST_W)
		post_col.shape = post_box
		post_col.position = Vector3(side * POST_R, (POST_TOP + BASE_RING_Y) * 0.5, 0.0)
		ring_body.add_child(post_col)
	# The base band: visible radial 0.68..0.84 m, y 0.14..0.30 m, collider up to
	# BASE_COL_TOP. 744: boxes 4..8 are left out (open west side, no cage).
	_ring_boxes(ring_body, "BaseBox", BASE_BOX_SEG, (BASE_RING_INNER + BASE_RING_OUTER) * 0.5,
		BASE_RING_OUTER - BASE_RING_INNER, BASE_COL_TOP - 0.14, (BASE_COL_TOP + 0.14) * 0.5, 1.0, [], BASE_BOX_OPEN)
	# The hoop: same tube centre radius 0.78 m, radial 0.64..0.92 m and height
	# 1.60..1.88 m as the visible torus (unlit), scaled 1.22 about the ring
	# origin when lit (the visible lit scale).
	var hoop_inner: float = RING_R - RING_TUBE
	var hoop_centre_r: float = (RING_R + hoop_inner) * 0.5
	var hoop_radial: float = RING_R - hoop_inner
	_ring_boxes(ring_body, "HoopBox", RING_BOX_SEG, hoop_centre_r, hoop_radial, hoop_radial, RING_Y, 1.0, hoop_boxes)
	for gi: int in HOOP_GATE_BOXES:
		var gcs: CollisionShape3D = hoop_boxes[gi]
		var gshape: BoxShape3D = gcs.shape
		gshape.size = Vector3(HOOP_GATE_OUTER - hoop_inner, hoop_radial, gshape.size.z)
		var ga: float = TAU * float(gi) / float(RING_BOX_SEG)
		var gcr: float = (hoop_inner + HOOP_GATE_OUTER) * 0.5
		gcs.position = Vector3(cos(ga) * gcr, RING_Y, sin(ga) * gcr)
	_ring_boxes(ring_body, "HoopBoxLit", RING_BOX_SEG, hoop_centre_r * 1.22, hoop_radial * 1.22, hoop_radial * 1.22,
		RING_Y * 1.22, 1.0, hoop_boxes_lit)
	for c in hoop_boxes_lit:
		c.disabled = true
	# 695: the short soft glow (light and colour only, never a marker or UI).
	var glow := OmniLight3D.new()
	glow.name = "RingGlow"
	glow.light_color = GOLD_OFF
	glow.light_energy = GLOW_ENERGY
	glow.omni_range = GLOW_RANGE
	glow.omni_attenuation = 1.6
	glow.shadow_enabled = false
	glow.position = Vector3(0.0, 0.45, 0.0)
	ring_node.add_child(glow)


## 742: one ring of small boxes that hugs a torus tube: each box is `radial`
## wide along the radius and `height` tall at centre y `at_y`, `segs` around a
## circle of radius `centre_r`. 12% tangential overlap closes the corners.
## 744: indices in `skip` are left out (the base band's open west side).
func _ring_boxes(body: StaticBody3D, prefix: String, segs: int, centre_r: float, radial: float, height: float, at_y: float, grow: float, out: Array[CollisionShape3D], skip: Array = []) -> void:
	var tan_len: float = TAU * centre_r / float(segs) * 1.12
	for i in segs:
		if skip.has(i):
			continue
		var ang := TAU * float(i) / float(segs)
		var cs := CollisionShape3D.new()
		cs.name = "%s%d" % [prefix, i]
		var box := BoxShape3D.new()
		box.size = Vector3(radial, height, tan_len) * grow
		cs.shape = box
		cs.position = Vector3(cos(ang) * centre_r, at_y, sin(ang) * centre_r) * grow
		cs.rotation.y = -ang
		body.add_child(cs)
		out.append(cs)


# --- state --------------------------------------------------------------------


func ball_pos() -> Vector3:
	var t := clampf(s / length, 0.0, 1.0) if length > 0.0 else 0.0
	var p := from_at + dir * s
	p.y = lerpf(from_at.y, ring_at.y, t) + BALL_R
	return p


func ring_distance() -> float:
	return Vector2(ball_pos().x - ring_at.x, ball_pos().z - ring_at.z).length()


func gate_fraction() -> float:
	return gate_open


func gate_world_y() -> float:
	return gate.global_position.y if is_instance_valid(gate) else 0.0


func nook_centre() -> Vector3:
	return Vector3(nook_at.x, nook_at.y, nook_at.z)


## Flat unit vector from the nook to the ring (the nook's doorway faces it).
func nook_to_ring() -> Vector3:
	var v := Vector3(ring_at.x - nook_at.x, 0.0, ring_at.z - nook_at.z)
	return v.normalized() if v.length() > 0.01 else Vector3(1, 0, 0)


## Flat distance from a world point to the trough line segment.
func line_distance(at: Vector3) -> float:
	var rel := Vector3(at.x - from_at.x, 0.0, at.z - from_at.z)
	var t := clampf(rel.dot(dir), 0.0, length)
	var p := from_at + dir * t
	return Vector2(at.x - p.x, at.z - p.z).length()


func _place_ball(delta: float, calm: bool) -> void:
	if not is_instance_valid(ball):
		return
	var p := ball_pos()
	ball.global_position = p
	# Roll spin: the ball turns about the lateral axis as it travels. Under
	# reduced motion the travel stays and the spin is a slide (no rotation).
	if homed and delta == 0.0:
		ball.rotation = Vector3.ZERO
		return
	var side := Vector3.UP.cross(dir).normalized()
	ball.rotation = Vector3.ZERO if calm else side * (s / BALL_R)


func _apply_gate() -> void:
	if not is_instance_valid(gate):
		return
	var eased := gate_open * gate_open * (3.0 - 2.0 * gate_open)
	gate.position.y = gate_closed_y - GATE_SINK * eased
	if is_instance_valid(gate_body):
		var want_layer := 0 if gate_open > 0.5 else 1
		if gate_body.collision_layer != want_layer:
			gate_body.set_deferred("collision_layer", want_layer)


## Lit look: the gold (ring, gate seam, nook floor ring and seed) goes from a
## dull unlit brass to a bright emissive gold, and the ring grows 1.22x. Unlit
## gold has no emission at all, so "lit" is a real change of light and size.
func _apply_lit_look() -> void:
	if is_instance_valid(ring_mesh):
		ring_mesh.scale = Vector3.ONE * (1.22 if lit else 1.0)
		ring_mesh.material_override = ring_lit_mat if lit else gold_mat
	# 742: the hoop collider follows the visible hoop: lit size only when lit.
	for c in hoop_boxes:
		c.set_deferred("disabled", lit)
	for c2 in hoop_boxes_lit:
		c2.set_deferred("disabled", not lit)
	if gold_mat == null:
		return
	if lit:
		_lit_gold_with(gold_mat)
	else:
		gold_mat.albedo_color = GOLD_OFF
		gold_mat.emission_enabled = false


## 703: the hoop's own lit material: the lit gold albedo and the same energy as
## before, a deeper warm emission colour, and the tube-UV shade gradient.
func _ring_lit_material() -> StandardMaterial3D:
	var m: StandardMaterial3D = gold_mat.duplicate()
	m.albedo_color = GOLD_COLOR.lightened(0.12)
	m.emission_enabled = true
	m.emission = LIT_GOLD_COLOR
	if RenderStyle.is_forward_plus() and GOLD_COLOR.r >= GOLD_COLOR.b:
		m.emission_energy_multiplier = GOLD_GLOW * RenderStyle.FP_LAMP_ENERGY
	else:
		m.emission_energy_multiplier = GOLD_GLOW
	m.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
	m.emission_texture = _ring_shade()
	return m


## 703: grey gradient across TorusMesh tube UV.y (layout checked by
## docs/qa/703/scripts/check_torus_uv.gd: 0.0 inner, 0.25 top ridge, 0.50
## outer, 0.75 underside, 1.0 inner). It multiplies the hoop's emission.
func _ring_shade() -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.25, 0.5, 0.75, 1.0])
	g.colors = PackedColorArray([
		Color(RING_SHADE_INNER, RING_SHADE_INNER, RING_SHADE_INNER),
		Color(RING_SHADE_RIDGE, RING_SHADE_RIDGE, RING_SHADE_RIDGE),
		Color(RING_SHADE_OUTER, RING_SHADE_OUTER, RING_SHADE_OUTER),
		Color(RING_SHADE_UNDER, RING_SHADE_UNDER, RING_SHADE_UNDER),
		Color(RING_SHADE_INNER, RING_SHADE_INNER, RING_SHADE_INNER)])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 1
	t.height = 64
	t.fill = GradientTexture2D.FILL_LINEAR
	t.fill_from = Vector2(0.0, 0.0)
	t.fill_to = Vector2(0.0, 1.0)
	return t


func _lit_gold_with(m: StandardMaterial3D) -> void:
	m.albedo_color = GOLD_COLOR.lightened(0.12)
	m.emission_enabled = true
	m.emission = LIT_GOLD_COLOR
	if RenderStyle.is_forward_plus() and GOLD_COLOR.r >= GOLD_COLOR.b:
		m.emission_energy_multiplier = GOLD_GLOW * RenderStyle.FP_LAMP_ENERGY
	else:
		m.emission_energy_multiplier = GOLD_GLOW


func _sound(key: String) -> void:
	var node := get_tree().get_first_node_in_group("adventure_sound") if is_inside_tree() else null
	if node == null or not node.has_method("effect"):
		return
	node.effect(key)
	sound_events.append(key)


func _on_seated() -> void:
	# A soft rising chime from the existing bank (not a sharp hit).
	_sound("place")


func _on_touched() -> void:
	# A soft scuff/creak from the existing bank on the first touch of a push.
	_sound("rustle")


func _seat() -> void:
	if homed:
		return
	homed = true
	lit = true
	s = length
	ball_vel = 0.0
	lit_count += 1
	lit_msec = Time.get_ticks_msec()
	gate_start_msec = lit_msec
	seat_distance = ring_distance()
	if is_instance_valid(save):
		# 752: the flag goes into the seat journal on this frame (one line
		# appended to an already open file: 0.12-0.25 ms first line, 0.02 ms
		# later, measured), so a hard kill inside
		# the delay cannot lose it. The full checkpoint still follows 1.5 s
		# later on the timer (690d), so the frame that lights the gold does no
		# file open, close or rename.
		if save.has_method("write_story_now"):
			save.write_story_now(flag)
		else:
			save.story[flag] = true
		if save.has_method("write_delayed"):
			save.write_delayed(1.5)
		else:
			save.write()
	_apply_lit_look()
	_place_ball(0.0, false)
	seated.emit()


func _advance_gate(delta: float, calm: bool) -> void:
	if not homed or gate_open >= 1.0:
		return
	if calm:
		gate_open = 1.0
	else:
		gate_open = minf(1.0, gate_open + delta / GATE_TIME)
	_apply_gate()


# --- the tick -------------------------------------------------------------------


func tick(delta: float, explorer: Explorer) -> void:
	if not is_instance_valid(explorer):
		return
	explorer_ref = explorer
	_advance_gate(delta, explorer.reduced_motion)
	var child: Vector3 = explorer.global_position
	var dx := child.x - _mid.x
	var dz := child.z - _mid.z
	if dx * dx + dz * dz > TICK_RANGE * TICK_RANGE:
		_child_known = false
		_was_touching = false
		return
	var rel := Vector3(child.x - from_at.x, 0.0, child.z - from_at.z)
	var c_s := rel.dot(dir)
	var lat := (rel - dir * c_s).length()
	var r_sum := BALL_R + CHILD_R
	var side := s - c_s  # + : the ball's centre is ahead of the child along dir
	var ball_flat := ball_pos()
	var on_level := absf(child.y - (ball_flat.y - BALL_R)) < 1.6
	var touch_r := r_sum + PUSH_EXTRA + HOLD_EXTRA + TOUCH_BAND
	var touching := (side * side + lat * lat) < touch_r * touch_r and on_level
	if touching and not _was_touching and not homed:
		touched.emit()
	_was_touching = touching
	if touching and _child_known and delta > 0.0:
		var moved := child - _prev_child
		var push := clampf(moved.dot(dir) / delta, -MAX_PUSH, MAX_PUSH)
		if not homed and push > 0.02 and side > SIDE_MIN:
			ball_vel = push
			child = _press_back(child, lat, r_sum, -1.0)
		elif not homed and push < -0.02 and side < -SIDE_MIN:
			ball_vel = push
			child = _press_back(child, lat, r_sum, 1.0)
		else:
			ball_vel = move_toward(ball_vel, 0.0, COAST * delta)
			child = _hold_radial(child, ball_flat, r_sum)
	else:
		ball_vel = move_toward(ball_vel, 0.0, COAST * delta)
	_prev_child = child
	_child_known = true
	if not homed and ball_vel != 0.0:
		var before := s
		s = clampf(s + ball_vel * delta, 0.0, length)
		if is_equal_approx(s, before):
			ball_vel = 0.0
		if s >= length - SEAT_R:
			_seat()
		else:
			_place_ball(delta, explorer.reduced_motion)


## Keep the child on the pushing face of the stone: the stone holds her at its
## back face while it moves ahead of her (sign -1), or at its front face while
## she pushes it back (sign +1). Her sideways motion stays free: she slides off
## the face and walks round the stone.
func _press_back(child: Vector3, lat: float, r_sum: float, sign: float) -> Vector3:
	# Hold her on the 1.20 m ring: a slow walk-in (pad stick) or a diagonal
	# approach that enters the touch band is set on the ring at most 0.06 m
	# away, so the gap stays on the ring for the whole push.
	r_sum += PUSH_EXTRA + HOLD_EXTRA
	if lat >= r_sum:
		return child
	var reach := sqrt(maxf(r_sum * r_sum - lat * lat, 0.0))
	var c_s := Vector3(child.x - from_at.x, 0.0, child.z - from_at.z).dot(dir)
	var want := s + sign * reach
	if absf(c_s - want) < 0.0001:
		return child
	var shift := want - c_s
	var fixed := Vector3(child.x + dir.x * shift, child.y, child.z + dir.z * shift)
	if is_instance_valid(explorer_ref):
		explorer_ref.global_position = fixed
	return fixed


## Side, diagonal and seated contact: keep the child outside the ball's flat
## surface, pushed straight out along the line from the ball's centre to her.
func _hold_radial(child: Vector3, ball_flat: Vector3, r_sum: float) -> Vector3:
	var want := r_sum + PUSH_EXTRA + HOLD_EXTRA
	var dx := child.x - ball_flat.x
	var dz := child.z - ball_flat.z
	var d := sqrt(dx * dx + dz * dz)
	if d >= want:
		return child
	var ux := -dir.x
	var uz := -dir.z
	if d > 0.001:
		ux = dx / d
		uz = dz / d
	var fixed := Vector3(ball_flat.x + ux * want, child.y, ball_flat.z + uz * want)
	if is_instance_valid(explorer_ref):
		explorer_ref.global_position = fixed
	return fixed


## One-off measurement for the QA probe: `n` calls of tick() at the fixed
## physics delta, timed in real time with no frame waits in between. This
## measures the stand's own tick work, not the host's presentation rate.
func bench_tick(delta: float, explorer: Explorer, n: int) -> Dictionary:
	var total := 0.0
	var worst := 0.0
	for i in n:
		var t0 := Time.get_ticks_usec()
		tick(delta, explorer)
		var dt := float(Time.get_ticks_usec() - t0)
		total += dt
		worst = maxf(worst, dt)
	return {"n": n, "mean": total / float(maxi(n, 1)), "worst": worst}


## Draw and triangle count of the stand's own meshes (the probe reads this).
func mesh_cost() -> Dictionary:
	var draws := 0
	var tris := 0
	var stack: Array[Node] = [self]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for ch in n.get_children():
			stack.append(ch)
		var mmi := n as MultiMeshInstance3D
		if mmi != null and mmi.is_visible_in_tree() and mmi.multimesh != null and mmi.multimesh.mesh != null:
			var faces: PackedVector3Array = mmi.multimesh.mesh.get_faces()
			draws += 1
			tris += (faces.size() / 3) * mmi.multimesh.instance_count
			continue
		var mi := n as MeshInstance3D
		if mi != null and mi.is_visible_in_tree() and mi.mesh != null:
			var f: PackedVector3Array = mi.mesh.get_faces()
			draws += 1
			tris += f.size() / 3
	return {"draws": draws, "tris": tris}
