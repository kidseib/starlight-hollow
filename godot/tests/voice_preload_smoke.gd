extends SceneTree

const CONTENT := preload("res://world/adventure/adventure_content.gd")
const PRELOAD_PATH := "res://assets/adventure_voice/preload.txt"
const HOLLOW_PRELOAD := [
	"hollow-prompt-lanterns", "hollow-hint-lanterns",
	"hollow-prompt-count", "hollow-hint-count",
	"hollow-prompt-moon-word", "hollow-hint-moon-word",
	"hollow-prompt-lantern-count", "hollow-hint-lantern-count",
	"hollow-prompt-bells", "hollow-hint-bells",
	"hollow-success-bells", "hollow-wrong-bells",
	"hollow-prompt-moth", "hollow-hint-moth",
	"hollow-success-moth", "hollow-wrong-moth",
	"hollow-found-starwell", "hollow-found-boat", "hollow-wonder-moon",
]

var errors := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var ids: Dictionary = {}
	var manifest := FileAccess.get_file_as_string(PRELOAD_PATH)
	_check(not manifest.is_empty(), "The startup manifest is readable")
	for id in manifest.split("\n", false):
		var clean := str(id).strip_edges()
		_check(not clean.is_empty(), "The startup manifest has no empty clip ids")
		_check(not ids.has(clean), "The startup manifest lists %s once" % clean)
		ids[clean] = true
		_check(FileAccess.file_exists("res://assets/adventure_voice/%s.ogg" % clean), "The startup manifest's %s has a shipped recording" % clean)

	var folder := DirAccess.open("res://assets/adventure_voice")
	_check(folder != null, "The voice folder is readable in the editor")
	var expected: Dictionary = {}
	if folder != null:
		for file in folder.get_files():
			if not file.ends_with(".ogg"):
				continue
			var id := file.get_basename()
			if id.begins_with("opening-") or id.begins_with("honey-"):
				expected[id] = true
	# The manifest used to contain only opening/Honey clips. It now also preloads
	# the authored Hollow chapter, so the contract is coverage, not equality: every
	# opening and Honey clip must be present, and the manifest may legitimately
	# contain more (the boot cache is larger still).
	var missing_opening_honey := 0
	for id in expected:
		if not ids.has(id):
			missing_opening_honey += 1
			push_error("The startup manifest is missing %s" % id)
	_check(missing_opening_honey == 0, "The startup manifest covers every opening and Honey clip (%d missing of %d)" % [missing_opening_honey, expected.size()])
	var missing_hollow := 0
	for id: String in HOLLOW_PRELOAD:
		if not ids.has(id):
			missing_hollow += 1
			push_error("The startup manifest is missing Hollow clip %s" % id)
	_check(missing_hollow == 0, "The startup manifest carries every authored Hollow clip (%d missing of %d)" % [missing_hollow, HOLLOW_PRELOAD.size()])

	var content = CONTENT.new()
	# The boot cache now also holds every Meadow line, so the total is larger
	# than the manifest by design. The contract is that every manifest clip is
	# already in the cache, not that the manifest is the whole cache.
	_check(content.voice_preloaded >= ids.size(), "The boot cache holds at least every manifest clip (%d / %d)" % [content.voice_preloaded, ids.size()])
	var manifest_cached := 0
	for id in ids:
		if content.recordings.has(id):
			manifest_cached += 1
	_check(manifest_cached == ids.size(), "Every manifest clip is cached at boot (%d / %d)" % [manifest_cached, ids.size()])
	_check(content.recordings.size() >= ids.size(), "The boot cache retains every manifest clip")
	for id in ids:
		_check(content.clip(id) != null, "The cached clip %s has a non-null stream" % id)
	_check(content.clip("opening-cinematic-one") != null, "The first cinematic line is already cached")

	print("Voice preload smoke: %d failure(s)" % errors)
	quit(1 if errors else 0)


func _check(result: bool, message: String) -> void:
	if result:
		print("PASS: ", message)
	else:
		errors += 1
		push_error(message)
