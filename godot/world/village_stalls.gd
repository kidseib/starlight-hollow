class_name VillageStalls
extends RefCounted

## One owner for the Meadow village stalls: the three stall places, the props
## people left on the ground, and the solid-part sizes the colliders use. The
## world builder, the probe and the notes read these numbers instead of
## repeating them. Positions are metres on the Meadow ground; the market is a
## square of three stalls south-east of path 0 plus one stall up the trail.
## `yaw` turns the stall's counter toward the path.
##
## The recorded W-09 row sat at z 12.5 from x -6.5 to 3.0. That line crosses
## path 0 at x 1.35, so the row cannot sit there. The opening sparkle trail also
## crosses the village on four different lines (measured from the pickup chain),
## and a stall collider on any of them took the route from 31 to 6-11 touches a
## minute. The market ground is therefore the open clearing south-east of path 0
## (the path the child walks south past the Star Tree) where no walked line
## runs: three stalls in a square at z 0-7 and one more up the trail at z 17.4.
## Every footprint was checked against every walked segment before it was set.

## 441: the fourth stall that stood up the trail at (6.2, 17.4) is gone, so the
## arrival centre is empty and the market is one square of three.
const STALL_SCENE := preload("res://assets/models/meadow-village-stall.glb")
const SPECIAL_SCENE := preload("res://assets/models/meadow-village-stall-special.glb")

const PROP_SCENES := {
	"crate": preload("res://assets/models/meadow-village-crate.glb"),
	"basket": preload("res://assets/models/meadow-village-basket.glb"),
	"pot": preload("res://assets/models/meadow-village-pot.glb"),
	"sack": preload("res://assets/models/meadow-village-sack.glb"),
	"bucket": preload("res://assets/models/meadow-village-bucket.glb"),
	"cloth": preload("res://assets/models/meadow-village-cloth.glb"),
}

## at: stall centre on the ground. yaw: facing. scale: overall size. cloth: the
## awning colour, applied to the model's "Cloth" surface at build time. special:
## the one a child should notice. lit: hangs a lamp and a light.
const STALLS := [
	# 192: the square moved 3.6 m east and 1.8 m north, out of the Star Tree's
	# shadow. From the path at z 12 the tree now stands at the left edge of the
	# square instead of across it, and the counters face the walking line.
	{"at": Vector2(5.60, 3.40), "yaw": -1.15, "scale": 1.04, "cloth": Color("#a8322a"), "special": false, "lit": false},
	{"at": Vector2(7.00, 4.60), "yaw": -1.15, "scale": 1.00, "cloth": Color("#c98a1e"), "special": false, "lit": false},
	{"at": Vector2(10.30, 7.60), "yaw": -1.15, "scale": 1.05, "cloth": Color("#3a3f8f"), "special": true, "lit": true},
]

## Props set down as if people had just left them. Kept out of every stall's
## counter line and off the path.
const PROPS := [
	{"kind": "crate", "at": Vector2(7.30, 3.80), "yaw": 0.42, "scale": 1.05},
	{"kind": "basket", "at": Vector2(5.00, 3.00), "yaw": -0.30, "scale": 1.0},
	{"kind": "pot", "at": Vector2(6.20, 2.60), "yaw": 0.10, "scale": 1.0},
	{"kind": "sack", "at": Vector2(7.70, 6.30), "yaw": 0.9, "scale": 1.0},
	{"kind": "bucket", "at": Vector2(5.00, 7.10), "yaw": 0.55, "scale": 0.95},
	{"kind": "cloth", "at": Vector2(5.30, 8.70), "yaw": 0.68, "scale": 1.0},
	{"kind": "crate", "at": Vector2(6.60, 7.10), "yaw": -0.25, "scale": 0.85},
	{"kind": "basket", "at": Vector2(7.30, 2.50), "yaw": 0.5, "scale": 0.9},
]

const CLOTH_SURFACE := "Cloth"


static func count() -> int:
	return STALLS.size()


static func special_index() -> int:
	for i in STALLS.size():
		if STALLS[i]["special"]:
			return i
	return -1


static func special_count() -> int:
	var n := 0
	for stall in STALLS:
		if stall["special"]:
			n += 1
	return n


static func lit_count() -> int:
	var n := 0
	for stall in STALLS:
		if stall["lit"]:
			n += 1
	return n


static func prop_count() -> int:
	return PROPS.size()


