class_name AdventureContent
extends RefCounted

const DATA := "res://world/adventure/content.json"
const QUESTS := "res://world/adventure/quests.json"
const TILE := 192
const PAGE_SIZE := 64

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
		recordings[id] = load("res://assets/adventure_voice/%s.ogg" % id)
	return recordings[id]


static func vec(items: Array) -> Vector3:
	return Vector3(items[0], items[1], items[2])


static func color(rgb: int) -> Color:
	return Color.hex((rgb << 8) | 255)
