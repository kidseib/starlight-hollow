class_name IslandKeepsake
extends Node3D

## One small, authored reason to come back after an island's star. The prop is
## only built when the zone's star was already in the save when the island
## loaded, so a child who earns the star on this visit has to leave and return
## to find it. Zapping it gives the character a staged moment and earns one
## Story page; a second zap retells the moment without paying twice.

signal narrated(line: Array)
signal earned(page_id: String)

const PAGES := {
	"falls": AdventureSave.STORY_PAGE_FALLS_FLIGHT,
	"cove": AdventureSave.STORY_PAGE_COVE_REVIEW,
}
const TITLES := {
	"falls": "TEST FLIGHT No. 5",
	"cove": "THE ADMIRAL'S VERDICT",
}
const LINES := {
	"falls": [
		"story-falls-test-flight",
		"Wick's fifth test flight clears the mill roof. He calls that mostly down.",
	],
	"cove": [
		"story-cove-review-stand",
		"Admiral Pinch reviews the new stand. Good height. Excellent opinions. Nine out of ten.",
	],
}
const REPEATS := {
	"falls": [
		"story-falls-test-flight-repeat",
		"The rocket is still mostly down. Wick is calling it a landing.",
	],
	"cove": [
		"story-cove-review-stand-repeat",
		"The Admiral has reviewed the stand again. The score has not changed.",
	],
}
const MODELS := {
	"falls": "res://assets/models/falls-test-flight.glb",
	"cove": "res://assets/models/cove-review-stand.glb",
}


## Render both return props once under the loading veil. A starred return is the
## first time either GLB is drawn; without this, its materials and pipelines
## compile on the first frame the child sees the new prop. The holder sits far
## below the island, so it is never in a normal camera.
static func warm_preview(host: Node3D) -> Node3D:
	var holder := Node3D.new()
	holder.name = "KeepsakeWarmupPreview"
	holder.position = Vector3(0, -80, 0)
	host.add_child(holder)
	for key: String in MODELS:
		var packed := load(MODELS[key]) as PackedScene
		if packed == null:
			continue
		var model := packed.instantiate() as Node3D
		if model != null:
			holder.add_child(model)
	return holder

var zone := ""
var page_id := ""
var already_earned := false
var target: ZapTarget
var sign: Label3D
var rocket: Node3D
var windsock: Node3D
var bell: Node3D
var flag: Node3D
var time := 0.0
var fired := 0.0


func setup(zone_id: String, earned_before: bool) -> void:
	zone = zone_id
	page_id = str(PAGES.get(zone, ""))
	already_earned = earned_before


func _ready() -> void:
	var packed := load(MODELS.get(zone, "")) as PackedScene
	if packed == null:
		push_error("IslandKeepsake: missing model for " + zone)
		return
	var model := packed.instantiate() as Node3D
	model.name = "KeepsakeModel"
	add_child(model)
	# The Blender helper authors in (x, height, depth); the baked GLB can carry a
	# small below-ground fringe from depth pieces. Settle the lowest mesh on the
	# chosen ground point so the booth can never sink into a slope.
	var lowest := INF
	for child in model.find_children("*", "MeshInstance3D", true, false):
		var mesh := child as MeshInstance3D
		if mesh == null:
			continue
		var bounds := mesh.global_transform * mesh.get_aabb()
		lowest = minf(lowest, bounds.position.y)
	if lowest != INF:
		model.position.y += global_position.y - lowest
	rocket = model.find_child("FlightRocket", true, false) as Node3D
	windsock = model.find_child("FlightWindsock", true, false) as Node3D
	bell = model.find_child("ReviewBellPivot", true, false) as Node3D
	flag = model.find_child("ReviewFlag", true, false) as Node3D

	var warm := OmniLight3D.new()
	warm.light_color = Color("#ffd28a")
	warm.light_energy = 0.65
	warm.omni_range = 4.8
	warm.position = Vector3(0, 2.35, 0.75)
	add_child(warm)

	sign = Label3D.new()
	sign.name = "KeepsakeSign"
	sign.text = TITLES.get(zone, "")
	sign.font_size = 34
	sign.outline_size = 6
	sign.modulate = Color("#fff0bd")
	sign.outline_modulate = Color("#35251e")
	sign.pixel_size = 0.0026
	sign.position = Vector3(0, 2.68, 0.55)
	add_child(sign)

	target = ZapTarget.new(Vector3(3.4, 2.3, 2.2))
	target.name = "KeepsakeTarget"
	target.position = Vector3(0, 1.35, 0.2)
	add_child(target)
	target.zapped.connect(_on_zap)

	# A persistent victory mark. The page stays visible after the moment, so a
	# return visit can still see what changed rather than only hearing it.
	if already_earned:
		sign.text = "STORY KEPT"
		sign.modulate = Color("#c8ffb0")


func _on_zap() -> void:
	if already_earned:
		narrated.emit(REPEATS.get(zone, LINES.get(zone, [])))
		return
	already_earned = true
	sign.text = "STORY KEPT"
	sign.modulate = Color("#c8ffb0")
	earned.emit(page_id)
	narrated.emit(LINES.get(zone, []))
	_stage_moment()


func _stage_moment() -> void:
	fired = 2.4
	if is_instance_valid(rocket):
		var home := rocket.position
		var tween := create_tween()
		tween.tween_property(rocket, "position", home + Vector3(0, 3.4, 1.3), 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(rocket, "position", home, 0.62).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	if is_instance_valid(bell):
		var tween := create_tween()
		tween.tween_property(bell, "rotation:z", 0.34, 0.12)
		tween.tween_property(bell, "rotation:z", -0.28, 0.18)
		tween.tween_property(bell, "rotation:z", 0.0, 0.30)


func _process(delta: float) -> void:
	time += delta
	fired = maxf(0.0, fired - delta)
	if is_instance_valid(windsock):
		windsock.rotation.y = sin(time * 1.7) * 0.38 + (0.22 if fired > 0.0 else 0.0)
	if is_instance_valid(flag):
		flag.rotation.y = sin(time * 2.0) * 0.10
	if is_instance_valid(bell) and fired <= 0.0:
		bell.rotation.z = sin(time * 1.3) * 0.025
