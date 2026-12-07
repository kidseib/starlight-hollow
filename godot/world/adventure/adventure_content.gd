class_name AdventureContent
extends RefCounted

const DATA := "res://world/adventure/content.json"
const QUESTS := "res://world/adventure/quests.json"
const TILE := 192
const PAGE_SIZE := 64
const VOICE_PRELOAD_PATH := "res://assets/adventure_voice/preload.txt"

var zones: Dictionary
var lines: Dictionary
var star_order: Array
var sun_clock: Dictionary
var garden: Dictionary
var hub: Dictionary
var sky_writer: Dictionary
var quests: Dictionary
var finale: Dictionary
var hours: Dictionary
var hour_hint: Array = []
var cinematic: Array = []
var cinematic_at: Array = []
var pages: Dictionary = {}
var recordings: Dictionary = {}
var voice_preloaded := 0


func _init() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	zones = data.zones
	finale = data.finale
	hours = data.get("hours", {})
	hour_hint = data.get("hour_hint", [])
	lines = data.lines
	star_order = data.star_order
	sun_clock = data.sun_clock
	garden = data.garden
	hub = data.hub
	sky_writer = data.sky_writer
	quests = JSON.parse_string(FileAccess.get_file_as_string(QUESTS))
	var opening: Dictionary = zones.get("meadow", {}).get("opening", {})
	cinematic = opening.get("cinematic", [])
	cinematic_at = opening.get("cinematic_at", [])
	_preload_voice()


func glyph(index: int) -> AtlasTexture:
	@warning_ignore("integer_division")
	var page := index / PAGE_SIZE
	var cell := index % PAGE_SIZE
	if not pages.has(page):
		pages[page] = load("res://assets/glyphs/page-%d.png" % page)
	var texture := AtlasTexture.new()
	texture.atlas = pages[page]
	@warning_ignore("integer_division")
	texture.region = Rect2(cell % 8 * TILE, cell / 8 * TILE, TILE, TILE)
	texture.filter_clip = true
	return texture


func clip(id: String) -> AudioStream:
	if not recordings.has(id):
		var stream: AudioStream = load("res://assets/adventure_voice/%s.ogg" % id)
		if stream == null:
			push_error("Missing adventure voice clip: %s" % id)
			return null
		recordings[id] = stream
	return recordings[id]


## The cold open and Honey's guide lines are the first clips a child hears.
## Loading them at boot removes a first-use Ogg hitch from the opening and the
## idle guidance that follows it. Exported PCKs do not expose the imported
## audio folder as a directory and can strip custom resource properties, so
## the list is a text manifest included explicitly by the export preset.
func _preload_voice() -> void:
	var text := FileAccess.get_file_as_string(VOICE_PRELOAD_PATH)
	var loaded := 0
	for line in text.split("\n", false):
		var id := line.strip_edges()
		if not id.is_empty() and clip(id) != null:
			loaded += 1
	# The manifest covers the cold open and Honey. The first-five-minutes route
	# also speaks the opening's found lines, the Grove-arch line and the lesson
	# prompts/praise, and each one used to decode on the frame the beat fired.
	# Every clip the Meadow can speak is decoded here, at boot, instead.
	var referenced := {}
	_collect_voice_ids(zones.get("meadow", {}), referenced)
	_collect_voice_ids(lines, referenced)
	for id: String in referenced:
		if not recordings.has(id) and clip(id) != null:
			loaded += 1
	voice_preloaded = loaded


func _collect_voice_ids(value: Variant, out: Dictionary) -> void:
	if value is String:
		var id := str(value)
		if not id.is_empty() and not out.has(id) and ResourceLoader.exists("res://assets/adventure_voice/%s.ogg" % id):
			out[id] = true
	elif value is Dictionary:
		for key: Variant in value:
			_collect_voice_ids(value[key], out)
	elif value is Array:
		for item: Variant in value:
			_collect_voice_ids(item, out)


static func vec(items: Array) -> Vector3:
	return Vector3(items[0], items[1], items[2])


static func color(rgb: int) -> Color:
	return Color.hex((rgb << 8) | 255)
