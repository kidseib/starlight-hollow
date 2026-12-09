class_name VillageStalls
extends RefCounted

## One owner for the Meadow village stalls: the four stall places and the props
## people left on the ground. The world builder, the probe and the notes read
## these numbers instead of repeating them. Positions are metres on the Meadow
## ground; the row runs along the main path's east shoulder so a child walks past
## every front. `yaw` turns the stall's counter toward the path.
##
## The recorded W-09 row sat at z 12.5 from x -6.5 to 3.0. That line crosses
## path 0 at x 1.35, so the row is placed parallel to the path on the same
## village ground: the recorded line would have put a stall in the walk.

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
	{"at": Vector2(5.55, 17.85), "yaw": -1.52, "scale": 1.06, "cloth": Color("#cf872f"), "special": false, "lit": false},
	{"at": Vector2(5.35, 15.25), "yaw": -1.61, "scale": 0.97, "cloth": Color("#a83f28"), "special": false, "lit": false},
	{"at": Vector2(5.75, 12.70), "yaw": -1.44, "scale": 1.02, "cloth": Color("#c9a13a"), "special": false, "lit": false},
	{"at": Vector2(5.45, 10.60), "yaw": -1.56, "scale": 1.12, "cloth": Color("#41508f"), "special": true, "lit": true},
]

## Props set down as if people had just left them. Kept out of every stall's
## counter line and off the path.
const PROPS := [
	{"kind": "crate", "at": Vector2(6.95, 16.65), "yaw": 0.42, "scale": 1.05},
	{"kind": "basket", "at": Vector2(7.00, 14.00), "yaw": -0.30, "scale": 1.0},
	{"kind": "pot", "at": Vector2(6.90, 15.95), "yaw": 0.10, "scale": 1.0},
	{"kind": "sack", "at": Vector2(7.30, 19.05), "yaw": 0.9, "scale": 1.0},
	{"kind": "bucket", "at": Vector2(6.95, 11.70), "yaw": 0.55, "scale": 0.95},
	{"kind": "cloth", "at": Vector2(6.90, 10.80), "yaw": 0.68, "scale": 1.0},
	{"kind": "crate", "at": Vector2(4.35, 12.00), "yaw": -0.25, "scale": 0.85},
	{"kind": "basket", "at": Vector2(4.25, 18.40), "yaw": 0.5, "scale": 0.9},
]

const CLOTH_SURFACE := "Cloth"
const SPECIAL_HEIGHT := 3.42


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


## The approximate ground footprint radius, used by the probe for clearance.
static func reach(stall: Dictionary) -> float:
	return 1.30 * float(stall["scale"])
