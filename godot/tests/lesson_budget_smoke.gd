extends SceneTree

## The lesson budget is read from the shipped content, never a hand list.
##
## 10.9 converted Meadow and Grove to physical verbs. This gate keeps the rest
## of the campaign honest: the quiz-shaped count may only fall between
## milestones, and a lesson that claims to be physical must carry a baked
## prompt and a real kind.

const QUIZ_KINDS := ["pick", "sequence", "pattern", "memory", "pages", "rhythm"]
const PHYSICAL_KINDS := ["carry", "step"]
## 11.16: Peaks and Storysong Glade converted eight station rows. Four station
## lessons remain quiz-shaped and all four are deliberate memory demonstrations.
## Lower this number when a later milestone converts more; never raise it.
const STATION_QUIZ_BUDGET := 4
## 11.16 converts the word/pattern/sound stage rows whose choices survive a
## body verb. Five rows remain: the four Falls bridge mechanisms and the bridge
## length choice, whose rising surfaces are the physical crossing itself.
const PUZZLE_ROW_KINDS := ["pick", "sequence"]
const PUZZLE_QUIZ_BUDGET := 5

var errors := 0
var stations := 0
var station_quiz := 0
var puzzles := 0
var puzzle_quiz := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var raw := FileAccess.get_file_as_string("res://world/adventure/content.json")
	var parser := JSON.new()
	_check(parser.parse(raw) == OK, "content.json parses")
	if parser.data is not Dictionary:
		_finish()
		return
	var zones: Dictionary = parser.data.get("zones", {})
	_check(zones.has("meadow") and zones.has("grove"), "Meadow and Grove are present")
	for zone_id: String in zones:
		var zone: Dictionary = zones[zone_id]
		for spec: Dictionary in zone.get("stations", []):
			stations += 1
			var kind := str(spec.get("kind", ""))
			var quiz := kind in QUIZ_KINDS
			if quiz:
				station_quiz += 1
			if spec.has("physical"):
				_check(str(spec.physical) in PHYSICAL_KINDS, "%s declares a real physical verb" % spec.get("id", "?"))
				_check(kind in PHYSICAL_KINDS, "%s uses a physical kind, not %s" % [spec.get("id", "?"), kind])
				_check(not (kind in QUIZ_KINDS), "%s moved out of the quiz kinds" % spec.get("id", "?"))
			if zone_id in ["meadow", "grove"]:
				_check(not quiz, "%s / %s teaches by doing" % [zone_id, spec.get("id", "?")])
				_check(spec.has("physical"), "%s / %s carries a physical definition" % [zone_id, spec.get("id", "?")])
			if spec.has("prompt") and spec.prompt is Array and not spec.prompt.is_empty():
				var clip := "res://assets/adventure_voice/%s.ogg" % spec.prompt[0]
				_check(FileAccess.file_exists(clip), "%s prompt has a spoken clip" % spec.get("id", "?"))
			if spec.has("hint") and spec.hint is Array and not spec.hint.is_empty():
				var clip := "res://assets/adventure_voice/%s.ogg" % spec.hint[0]
				_check(FileAccess.file_exists(clip), "%s hint has a spoken clip" % spec.get("id", "?"))
		for spec: Dictionary in zone.get("puzzles", []):
			puzzles += 1
			if str(spec.get("kind", "")) in PUZZLE_ROW_KINDS:
				puzzle_quiz += 1
	_check(stations == 29, "All 29 station lessons are still present (%d)" % stations)
	_check(station_quiz <= STATION_QUIZ_BUDGET,
		"Station quiz lessons are at or below the 10.9 budget (%d <= %d)" % [station_quiz, STATION_QUIZ_BUDGET])
	_check(puzzle_quiz <= PUZZLE_QUIZ_BUDGET,
		"Staged quiz puzzles are at or below the 10.9 budget (%d <= %d)" % [puzzle_quiz, PUZZLE_QUIZ_BUDGET])
	var physical := 0
	for zone_id: String in zones:
		for spec: Dictionary in zones[zone_id].get("stations", []):
			if spec.has("physical"):
				physical += 1
	_check(physical == 25, "Twenty-five station lessons teach a physical verb (%d)" % physical)
	# The shape tutorial is a separate .tres scene, while the budget reads the
	# JSON. They must not drift: the lesson's choices, answer and spoken caption
	# have to be the same object the content describes.
	var shape: ShapeLesson = load("res://world/meadow_shape.tres") as ShapeLesson
	var shape_spec: Dictionary = {}
	for spec: Dictionary in zones["meadow"].get("stations", []):
		if str(spec.get("id", "")) == "meadow-shape":
			shape_spec = spec
	_check(shape != null and not shape_spec.is_empty(), "The shape tutorial and its content entry both load")
	if shape != null and not shape_spec.is_empty():
		var spec_choices: Array = shape_spec.get("choices", [])
		var same_choices := shape.choices.size() == spec_choices.size()
		for i in mini(shape.choices.size(), spec_choices.size()):
			same_choices = same_choices and shape.choices[i] == str(spec_choices[i].get("key", ""))
		_check(same_choices, "The shape tutorial's choices match content.json")
		_check(shape.answer == str(shape_spec.get("answers", [""])[0]), "The shape tutorial's answer matches content.json")
		var prompt: Array = shape_spec.get("prompt", [])
		_check(not prompt.is_empty() and shape.prompt_caption == str(prompt[1]), "The shape tutorial's caption matches content.json")
		_check(shape.prompt != null and shape.prompt.resource_path.ends_with(str(prompt[0]) + ".ogg"), "The shape tutorial plays the content's prompt clip")
	print("Lesson budget: %d stations (%d quiz, %d physical), %d staged puzzles (%d quiz)" % [
		stations, station_quiz, physical, puzzles, puzzle_quiz])
	_finish()


func _finish() -> void:
	print("Lesson budget smoke: %d failure(s)" % errors)
	quit(1 if errors else 0)


func _check(condition: bool, description: String) -> void:
	if condition:
		print("PASS: ", description)
	else:
		errors += 1
		push_error(description)
