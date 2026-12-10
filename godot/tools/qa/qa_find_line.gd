extends "res://tools/qa/qa_base.gd"

## Does a find's line survive another line already speaking?
##
## For each of the three second-run finds the probe starts a real narration
## line, proves the voice channel is busy, then walks the child into the find.
## The find's own clip must end up on the channel and its caption on the HUD,
## whichever policy wins; the check reads the actual stream, the narration log
## and the caption, not an assumption about which policy runs.

const FINDS := {
	"grove": {"id": "grove-tin-kettle", "from": Vector3(17.6, -0.15, 21.4), "word": "tin kettle"},
	"words": {"id": "words-paper-boat", "from": Vector3(2.4, 0.12, 31.4), "word": "paper boat"},
	"cove": {"id": "cove-brass-button", "from": Vector3(-6.4, 0.6, 15.1), "word": "brass button"},
}
const BUSY := {
	"grove": ["return-grove-7e2b4c11", "A paper lantern in the grove. It is keeping the arch company."],
	"words": ["return-words-5a9f2d33", "A little lantern by the gate. The words glow on its glass."],
	"cove": ["landmark-cove", "This lighthouse has kept every boat safe. Its light still remembers the way home."],
}

var captions: Array[String] = []
var watching := false


func _scenario() -> void:
	await _wait_control()
	_watch()
	for zone: String in FINDS:
		game.progress.stars[zone] = true
	game.progress.write()
	await _frames(6)
	for zone: String in FINDS:
		await _one(zone)
	await _forced_caption()


func _one(zone: String) -> void:
	var spec: Dictionary = FINDS[zone]
	await _go(zone)
	_check(game.island.secrets.has(spec.id), "%s find is in the world" % zone)
	var treasure := game.island.secrets.get(spec.id) as Node3D
	if treasure == null:
		_check(false, "%s find has a node" % zone)
		return
	game._record(BUSY[zone])
	await _frames(10)
	_check(game.voice.playing, "%s: another line speaks before the find" % zone)
	print("FIND zone=%s busy=%s" % [zone, _playing_path().get_file()])

	var from: Vector3 = spec.from
	explorer.global_position = Vector3(from.x, game.island._ground_at(from.x, from.z) + 0.05, from.z)
	explorer.velocity = Vector3.ZERO
	_aim_at(treasure.global_position)
	await _frames(4)
	var walked := await _walk_to(Vector3(treasure.global_position.x, treasure.global_position.y - 0.6, treasure.global_position.z), 1.2, 20.0)
	var paid: bool = game.progress.discoveries.has(spec.id)
	var after := _playing_path()
	print("FIND zone=%s walked=%s paid=%s path=%s" % [zone, str(walked), str(paid), after.get_file()])
	_check(walked, "%s: the child walks into the find" % zone)
	_check(paid, "%s: the find pays" % zone)
	_check(await _played_within(spec.id, 4.0), "%s: the find's clip reaches the voice channel" % zone)
	_check(await _heard_soon(spec.word, 4.0), "%s: the find's caption reaches the HUD" % zone)


## A find with no baked clip must still be heard: the caption forces the channel
## instead of waiting in a queue that another line can empty.
func _forced_caption() -> void:
	game._record(BUSY["grove"])
	await _frames(8)
	var busy: bool = game.voice.playing
	game._speak(null, "A quiet find with no recording still reaches you.", true)
	await _frames(6)
	print("FIND forced busy=%s caption=%s" % [str(busy), game.hud.caption.text])
	_check(busy, "A line is speaking before the forced caption")
	_check(not game.voice.playing, "The forced caption takes the channel")
	_check(game.hud.caption.text.contains("no recording"), "The forced caption reaches the HUD")


func _playing_path() -> String:
	if not is_instance_valid(game) or game.voice.stream == null:
		return ""
	return str(game.voice.stream.resource_path)


func _played_within(id: String, seconds: float) -> bool:
	var deadline := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < deadline:
		if _playing_path().contains(id):
			return true
		for event in NarrationLog.events:
			if String(event.status) == "playing" and String(event.id).contains(id):
				return true
		await physics_frame
	return false


func _go(zone: String) -> bool:
	if game.island.id == zone:
		return true
	if game.island.id != "meadow":
		game._travel("meadow")
		await _seconds(1.4)
		await _frames(8)
	game._travel(zone)
	await _seconds(1.6)
	await _frames(10)
	for i in 120:
		if game.island.id == zone:
			return true
		await physics_frame
	return false


func _wait_control() -> void:
	var waited := 0
	while not game.explorer.active and waited < 3600:
		await physics_frame
		waited += 1


func _watch() -> void:
	watching = true
	while watching:
		if is_instance_valid(game) and is_instance_valid(game.hud):
			var text: String = game.hud.caption.text
			if text != "" and (captions.is_empty() or captions[-1] != text):
				captions.append(text)
		await physics_frame


func _heard_soon(text: String, seconds: float) -> bool:
	var deadline := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < deadline:
		for seen in captions:
			if seen.to_lower().contains(text):
				return true
		await physics_frame
	print("FIND caption_missing=%s seen=%s" % [text, str(captions)])
	return false
