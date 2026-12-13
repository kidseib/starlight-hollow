class_name PaperSail
extends Node3D

## The paper-boat sail the child opens in her free left hand while she glides.
##
## Built here from engine primitives, the same way the paper boat the Words find
## uses: a short stick, one triangular sail and a small pennant. No new art,
## texture, shader or animation file ships with it, and the three materials are
## minted once and shared by every child in the game.
##
## The stick runs up the node's own +Y from its origin, so holding the node's
## own frame upright over her hand stands the sail up the way a paper boat's
## mast does. The explorer seats it, because the hand bone's pose turns with the
## arm and would lay the sail flat.

const STICK_H := 0.44
const STICK_R := 0.012
const SAIL_W := 0.34
const SAIL_H := 0.28

## Shared, so a second child in the same run adds no material to the frame.
## `Scenery.material()` mints a new one on every call, which is why these are
## held here instead of asked for in `_init`.
static var _paper: StandardMaterial3D
static var _stick_mat: StandardMaterial3D
static var _pennant_mat: StandardMaterial3D


static func paper_material() -> StandardMaterial3D:
	if _paper == null:
		_paper = Scenery.material(Color("#fff4de"), 0.26)
	return _paper


static func stick_material() -> StandardMaterial3D:
	if _stick_mat == null:
		_stick_mat = Scenery.material(Color("#b0895c"), 0.0)
	return _stick_mat


static func pennant_material() -> StandardMaterial3D:
	if _pennant_mat == null:
		_pennant_mat = Scenery.material(Color("#ffd489"), 0.85)
	return _pennant_mat


func _init() -> void:
	name = "PaperSail"
	# The stick: 6 sides, the cheapest cylinder this renderer draws, and the same
	# primitive the world's lantern posts share.
	Scenery.column(self, STICK_R, STICK_H, Vector3(0.0, STICK_H * 0.5, 0.0), stick_material(), 6)
	# The sail is the paper boat's own triangle, a hair thinner so it reads as
	# folded paper and not as a slab.
	var paper := PrismMesh.new()
	paper.size = Vector3(SAIL_W, SAIL_H, 0.012)
	var sail := Scenery.place(self, paper, Vector3(0.0, STICK_H * 0.62, 0.0), paper_material())
	sail.rotation.z = -0.10
	# A pennant at the head, the one warm note, so the sail reads at eight steps
	# against grass, sky and stone alike.
	var flag := PrismMesh.new()
	flag.size = Vector3(0.105, 0.05, 0.008)
	var pennant := Scenery.place(self, flag, Vector3(0.055, STICK_H - 0.01, 0.0), pennant_material())
	pennant.rotation.z = -0.16
	for part: Node in find_children("*", "MeshInstance3D", true, false):
		var mesh := part as MeshInstance3D
		if mesh != null:
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visible = false
