class_name IslandRuntime
extends Node3D

const StaticBatch = preload("res://world/static_geometry_batch.gd")

signal narrated(line: Array)
## 331: a FunPass orb was taken. The meadow forwards this to the HUD so a star
## can fly to the tally and the tally can bump.
signal prize_taken(at: Vector3, big: bool, streak: int, total: int)
## 634: every fifth FunPass pickup of a visit, forwarded for the HUD pulse and
## the soft two-note answer.
signal milestone(count: int)
## 331: the zone lantern was lit; `opened` lists destinations whose arch opened
## in this island, and `hold` is true only for the real aim-and-hold path so
## direct QA calls keep their framing.
signal relit_beat(zone: String, lantern_at: Vector3, opened: Array, hold: bool)
signal lesson_completed(lesson: LessonStation)
signal portal_reached(destination: String)
signal berry_collected
signal discovery_found(id: String)
signal sparkle_found(id: String)
signal bundle_gathered(kind: String)
signal shard_found(line: Array)
signal lantern_lit(id: String)
## 238: a find was taken. The meadow answers with the chime; the zone says
## nothing, because a find has no line (see `found_secret.gd`).
signal find_taken(at: Vector3)
## True while the zone's story lantern is dark: the Eater's hum runs under the
## wind, and stops when the child lights it.
signal lantern_state(dark: bool)
signal hour_hinted(line: Array)
signal quest_completed(quest: IslandQuest)

const WishingLights = preload("res://world/adventure/wishing_lights.gd")
const RegionalEnding = preload("res://world/adventure/regional_ending.gd")
const FallsSluice = preload("res://world/adventure/falls_sluice.gd")
const BouncePadScript := preload("res://world/bounce_pad.gd")
const WindColumnScript := preload("res://world/wind_column.gd")
const IslandPathsScript := preload("res://world/adventure/island_paths.gd")
const LandmarkArtBuilder := preload("res://world/adventure/landmark_art.gd")
const ZoneLanternScript := preload("res://world/adventure/zone_lantern.gd")
## 474: Moss's visible presence beside the story lantern (one mesh, one
## material, one 128 atlas). Visual only: no collider, prompt, glyph target,
## save key, voice trigger or light. 476 adds Grove and Hollow and moves each
## keeper clear of the worn trail; the numbers are in
## docs/qa/476-keeper-placement.md.
const MOSS_KEEPER := preload("res://assets/models/moss-keeper.glb")
## 476: one keeper beside the lantern in every zone where Moss speaks.
## `lateral` is the signed distance along the lantern's `side` vector; each
## keeper also sits KEEPER_TOWARD metres toward the arriving child. Meadow and
## Grove use the negative side, Hollow the positive side (measured against the
## real IslandPaths ribbon for that zone).
const MOSS_KEEPER_SPOTS := {
	"meadow": {"lateral": -1.35},
	"grove": {"lateral": -1.35},
	"hollow": {"lateral": 1.35},
}
const KEEPER_TOWARD := 0.35
const KEEPER_TURN := 0.35
## Collision layer reserved for walkable terrain, used by the trail builder.
const TERRAIN_LAYER := 4

var id: String
var catalog: AdventureContent
var checkpoint: AdventureSave
var definition: Dictionary
var lessons: Array[LessonStation] = []
var portals: Array[Node3D] = []
## 331: portal-opening pulse counters for the focused feel probe.
var portal_open_events := 0
var portal_pulses_done := 0
var opening_lamp
var ledge: Node3D = null
## The two new ways to move (162). Both live in the Falls.
var bounce_pads: Array[Node3D] = []
var wind: Node3D = null
var wind_perch: Node3D = null
## The Falls ground dressing (165): every piece of it is decoration and every
## piece hangs under this one node, so a probe can hide the lot in one call.
var falls_dress: Node3D = null
## The Peaks field dressing (166) and the perch's own dressing, both decoration
## under one node each, so a cost probe can hide either in one call.
var peaks_dress: Node3D = null
var perch_dress: Node3D = null
var words_dress: Node3D = null

## One small standing lantern per opening zone, just off the path, asleep
## until the Star Lantern wakes. The point of it is the second visit.
const OPENING_LAMP_SPOTS := {
	"meadow": Vector3(-8.5, 0.0, 10.5),
	"grove": Vector3(-2.4, 0.0, 24.0),
	"words": Vector3(-2.2, 0.0, 24.5),
}
const OPENING_LAMP_LINES := {
	"meadow": ["return-meadow-3d1f8a55", "A small lantern by the path. It woke when the big light did."],
	"grove": ["return-grove-7e2b4c11", "A paper lantern in the grove. It is keeping the arch company."],
	"words": ["return-words-5a9f2d33", "A little lantern by the flags. The words glow on its glass."],
}
## The story's one job per zone: one dark standing lantern beside the way out.
## Its light opens the next zone's arch in the Meadow; `next` names that zone.
## Every line is spoken through the same one channel as the rest of the game.
const ZONE_LANTERNS := {
	"meadow": {
		"next": "grove",
		"light": ["moss-light-meadow", "One lantern back. The Grove way is open now."],
		"leave": ["moss-leave-meadow", "Go on. The Grove is listening."],
	},
	"grove": {
		"next": "falls",
		"light": ["moss-light-grove", "The Grove is brighter. Tally will pretend she did not notice."],
		"leave": ["moss-leave-grove", "The trees will tell the next one you came."],
	},
	"falls": {
		"next": "peaks",
		"light": ["tally-light-falls", "You lit it. Hm. The mill can turn tonight."],
		"leave": ["tally-leave-falls", "The wheel is turning. That is thanks, from the mill."],
	},
	"peaks": {
		"next": "words",
		"light": ["tally-light-peaks", "Up here too. Do not look down. I looked down."],
		"leave": ["tally-leave-peaks", "Down you go. I will watch the sky."],
	},
	"words": {
		"next": "cove",
		"light": ["boat-light-words", "You read the dark. The Cove door knows you now."],
		"leave": ["boat-leave-words", "Say the door's name on your way out."],
	},
	"cove": {
		"next": "hollow",
		"light": ["boat-light-cove", "The tide left a light. Take the last one too."],
		"leave": ["boat-leave-cove", "The tide keeps what you leave. Bring nothing."],
	},
	"hollow": {
		"next": "",
		"light": ["moss-light-hollow", "The Hollow is lit. Listen. The wind has a hum in it."],
		"leave": ["moss-leave-hollow", "Go home the long way. The wind will walk with you."],
	},
}
## 213: the zone's own light. 189's island-wide cool fill lifted every shadow on
## the island, and this is the one zone whose hour is dusk, so it lost the most:
## 0.137 -> 0.126 on the look measure, and it read as one flat olive field. The
## fill is right for the other four zones and is not touched. Here the zone takes
## its own shadow side back: an ambient darker and warmer than the shared fill
## gives it, and one warm key light low in the sky on the sun's own side, so the
## lit faces are warm and the faces turned away go dark. `ambient_energy` is a
## multiplier on the hour's own value, `ambient_warmth` is how far the colour
## comes back from the cool fill, and the key never casts: the project keeps
## directional shadow maps off.
##
## 649 (the colour pass): the same block now carries each place's own air. Every
## zone lerps the shared hour's fog colour, ambient colour, sky colours and sun
## colour toward its own palette, and may scale the ambient, the sun and the fog
## density (clamped to the look ceiling), so each island reads as its own place
## the moment it loads. The hero, the Star Tree and the lanterns keep their own
## materials and are not touched here. Numbers are in the 649 record.
##   ambient_energy   multiplier on the hour's ambient energy (existing)
##   ambient_warmth   lerp back from the cool fill toward the hour's ambient (existing)
##   ambient_color, ambient_mix   lerp the ambient toward the zone colour
##   fog_color, fog_mix           lerp the fog light colour toward the zone colour
##   fog_density_mul              multiplier on the fog density, clamped to the ceiling
##   sky_top, sky_horizon, sky_mix  lerp the sky colours toward the zone's
##   sun_color, sun_mix           lerp the sun light colour toward the zone's
##   sun_energy_mul               multiplier on the hour's sun energy
##   sun_angle                    [pitch, yaw] the sun is moved to (and the fill follows)
##   key_energy, key_color, key_pitch, key_swing  the optional zone key (off at 0)
const ZONE_LIGHT := {
	"meadow": {
		"ambient_energy": 1.08,
		"ambient_warmth": 0.0,
		"ambient_color": 0xfff0d6,
		"ambient_mix": 0.60,
		"fog_color": 0xe8f6ff,
		"fog_mix": 0.60,
		"sky_top": 0x4aa6e0,
		"sky_horizon": 0xffedc4,
		"sky_mix": 0.70,
		"sun_color": 0xffeeae,
		"sun_mix": 0.70,
		"sun_energy_mul": 1.12,
		"key_energy": 0.0,
	},
	"grove": {
		"ambient_energy": 0.62,
		"ambient_warmth": 0.55,
		"ambient_color": 0x2e5a44,
		"ambient_mix": 0.60,
		"fog_color": 0xcfe8c8,
		"fog_mix": 0.60,
		"fog_density_mul": 1.25,
		"sky_top": 0x2c6e58,
		"sky_horizon": 0xb9d9a0,
		"sky_mix": 0.72,
		"sun_color": 0xffd68a,
		"sun_mix": 0.70,
		"sun_energy_mul": 0.82,
		"sun_angle": [-38.0, -22.0],
		"key_energy": 0.0,
		# 678: each hour gets its own air from the same keys; the green-noon row
		# repeats the zone row above exactly, so the zone's own hour is unchanged.
		"by_hour": {
			"dawn": {"ambient_energy": 0.70, "ambient_warmth": 0.35, "ambient_color": 0x40675a, "ambient_mix": 0.55, "fog_color": 0xc8dccb, "fog_mix": 0.65, "fog_density_mul": 1.35, "sky_top": 0x3a6f5c, "sky_horizon": 0xc2dcc4, "sky_mix": 0.70, "sun_color": 0xd6e3c4, "sun_mix": 0.55, "sun_energy_mul": 0.90, "sun_angle": [-14.0, -58.0]},
			"green-noon": {"ambient_energy": 0.62, "ambient_warmth": 0.55, "ambient_color": 0x2e5a44, "ambient_mix": 0.60, "fog_color": 0xcfe8c8, "fog_mix": 0.60, "fog_density_mul": 1.25, "sky_top": 0x2c6e58, "sky_horizon": 0xb9d9a0, "sky_mix": 0.72, "sun_color": 0xffd68a, "sun_mix": 0.70, "sun_energy_mul": 0.82, "sun_angle": [-38.0, -22.0]},
			"mist": {"ambient_energy": 0.62, "ambient_warmth": 0.40, "ambient_color": 0x4a6b5c, "ambient_mix": 0.70, "fog_color": 0xcfdccc, "fog_mix": 0.80, "fog_density_mul": 1.45, "sky_top": 0x4a7568, "sky_horizon": 0xc8d4c4, "sky_mix": 0.78, "sun_color": 0xd9e2d2, "sun_mix": 0.65, "sun_energy_mul": 0.55, "sun_angle": [-30.0, -100.0]},
			"golden": {"ambient_energy": 0.66, "ambient_warmth": 0.45, "ambient_color": 0x6a6a44, "ambient_mix": 0.55, "fog_color": 0xe4d9a8, "fog_mix": 0.65, "fog_density_mul": 1.15, "sky_top": 0x5a7a4a, "sky_horizon": 0xe6d79c, "sky_mix": 0.72, "sun_color": 0xffc46a, "sun_mix": 0.75, "sun_energy_mul": 0.95, "sun_angle": [-12.0, -70.0]},
			"dusk": {"ambient_energy": 0.50, "ambient_warmth": 0.35, "ambient_color": 0x5a5482, "ambient_mix": 0.60, "fog_color": 0xb9a8cf, "fog_mix": 0.70, "fog_density_mul": 1.30, "sky_top": 0x4a4f8a, "sky_horizon": 0xc9a8d8, "sky_mix": 0.80, "sun_color": 0xff9e9c, "sun_mix": 0.70, "sun_energy_mul": 0.65, "sun_angle": [-6.0, -28.0]},
			"low-tide": {"ambient_energy": 0.80, "ambient_warmth": 0.50, "ambient_color": 0x7fa898, "ambient_mix": 0.50, "fog_color": 0xdff0e2, "fog_mix": 0.60, "fog_density_mul": 1.05, "sky_top": 0x3f8a86, "sky_horizon": 0xdff0e0, "sky_mix": 0.68, "sun_color": 0xfff3d6, "sun_mix": 0.55, "sun_energy_mul": 1.05, "sun_angle": [-55.0, -15.0]},
			"night": {"ambient_energy": 0.55, "ambient_warmth": 0.20, "ambient_color": 0x243d5c, "ambient_mix": 0.75, "fog_color": 0x4a6888, "fog_mix": 0.75, "fog_density_mul": 1.15, "sky_top": 0x1b3550, "sky_horizon": 0x3e6280, "sky_mix": 0.82, "sun_color": 0xa9c2ff, "sun_mix": 0.80, "sun_energy_mul": 0.85, "sun_angle": [-24.0, 150.0]},
		},
	},
	"falls": {
		"ambient_energy": 1.15,
		"ambient_warmth": 0.0,
		"ambient_color": 0xd4f4ff,
		"ambient_mix": 0.45,
		"fog_color": 0xf4fbff,
		"fog_mix": 0.80,
		"sky_top": 0x2fa6d6,
		"sky_horizon": 0xeafcff,
		"sky_mix": 0.72,
		"sun_color": 0xf6fdff,
		"sun_mix": 0.60,
		"sun_energy_mul": 1.12,
		"sun_angle": [-34.0, -100.0],
		"key_energy": 0.0,
	},
	"peaks": {
		"ambient_energy": 1.15,
		"ambient_warmth": 0.0,
		"ambient_color": 0x9fabff,
		"ambient_mix": 0.80,
		"fog_color": 0xdfe6ff,
		"fog_mix": 0.80,
		"sky_top": 0x4f63c8,
		"sky_horizon": 0xe4ebff,
		"sky_mix": 0.78,
		"sun_color": 0xe6efff,
		"sun_mix": 0.80,
		"sun_energy_mul": 0.86,
		"sun_angle": [-42.0, -35.0],
		"key_energy": 0.0,
		# 678: the golden row repeats the zone row above exactly.
		"by_hour": {
			"dawn": {"ambient_energy": 0.95, "ambient_warmth": 0.15, "ambient_color": 0x8fa2e8, "ambient_mix": 0.75, "fog_color": 0xd6d8f5, "fog_mix": 0.75, "fog_density_mul": 1.10, "sky_top": 0x5a6ec8, "sky_horizon": 0xd9d6f2, "sky_mix": 0.78, "sun_color": 0xcfd8ff, "sun_mix": 0.70, "sun_energy_mul": 0.90, "sun_angle": [-14.0, -55.0]},
			"green-noon": {"ambient_energy": 1.20, "ambient_warmth": 0.20, "ambient_color": 0xa8c0ff, "ambient_mix": 0.70, "fog_color": 0xdfeaff, "fog_mix": 0.70, "fog_density_mul": 0.85, "sky_top": 0x3f7fd6, "sky_horizon": 0xd6ecff, "sky_mix": 0.70, "sun_color": 0xf2f3ff, "sun_mix": 0.60, "sun_energy_mul": 1.05, "sun_angle": [-66.0, -18.0]},
			"mist": {"ambient_energy": 1.05, "ambient_warmth": 0.20, "ambient_color": 0x99aab8, "ambient_mix": 0.75, "fog_color": 0xd2dcd8, "fog_mix": 0.82, "fog_density_mul": 1.20, "sky_top": 0x6f7f9a, "sky_horizon": 0xc6d0d2, "sky_mix": 0.82, "sun_color": 0xd3ddd8, "sun_mix": 0.70, "sun_energy_mul": 0.60, "sun_angle": [-26.0, -105.0]},
			"golden": {"ambient_energy": 1.15, "ambient_warmth": 0.0, "ambient_color": 0x9fabff, "ambient_mix": 0.80, "fog_color": 0xdfe6ff, "fog_mix": 0.80, "fog_density_mul": 1.0, "sky_top": 0x4f63c8, "sky_horizon": 0xe4ebff, "sky_mix": 0.78, "sun_color": 0xe6efff, "sun_mix": 0.80, "sun_energy_mul": 0.86, "sun_angle": [-42.0, -35.0]},
			"dusk": {"ambient_energy": 0.90, "ambient_warmth": 0.15, "ambient_color": 0x8a72c8, "ambient_mix": 0.75, "fog_color": 0xc9a8d8, "fog_mix": 0.78, "fog_density_mul": 1.15, "sky_top": 0x4a3d8f, "sky_horizon": 0xd9a4d4, "sky_mix": 0.82, "sun_color": 0xffa0c8, "sun_mix": 0.75, "sun_energy_mul": 0.70, "sun_angle": [-5.0, -24.0]},
			"low-tide": {"ambient_energy": 1.15, "ambient_warmth": 0.30, "ambient_color": 0xc4c4ee, "ambient_mix": 0.65, "fog_color": 0xeae6ec, "fog_mix": 0.70, "fog_density_mul": 0.90, "sky_top": 0x5a86c8, "sky_horizon": 0xf2ead8, "sky_mix": 0.72, "sun_color": 0xfff2dc, "sun_mix": 0.60, "sun_energy_mul": 1.00, "sun_angle": [-58.0, -8.0]},
			"night": {"ambient_energy": 0.85, "ambient_warmth": 0.0, "ambient_color": 0x4a5aa8, "ambient_mix": 0.80, "fog_color": 0x4a5a96, "fog_mix": 0.82, "fog_density_mul": 1.05, "sky_top": 0x1a2a5c, "sky_horizon": 0x34488a, "sky_mix": 0.85, "sun_color": 0x9cb4ff, "sun_mix": 0.80, "sun_energy_mul": 0.95, "sun_angle": [-24.0, 150.0]},
		},
	},
	"words": {
		"ambient_energy": 1.60,
		"ambient_warmth": 0.95,
		"ambient_color": 0xffe2b0,
		"ambient_mix": 0.55,
		"fog_color": 0xffe9c4,
		"fog_mix": 0.70,
		"sky_top": 0xb07840,
		"sky_horizon": 0xfff4dc,
		"sky_mix": 0.80,
		"sun_color": 0xffd489,
		"sun_mix": 0.85,
		"sun_energy_mul": 1.45,
		"sun_angle": [-24.0, -28.0],
		"key_energy": 0.0,
		# 678: Words started at dusk; its dusk row is now long and violet with an
		# amber horizon, the zone's own hue kept in the horizon, sun and ambient.
		"by_hour": {
			"dawn": {"ambient_energy": 0.95, "ambient_warmth": 0.50, "ambient_color": 0xc8b0b8, "ambient_mix": 0.55, "fog_color": 0xe6d2c8, "fog_mix": 0.70, "fog_density_mul": 1.10, "sky_top": 0x7a5a78, "sky_horizon": 0xf2dcd0, "sky_mix": 0.78, "sun_color": 0xe6d2c0, "sun_mix": 0.60, "sun_energy_mul": 0.85, "sun_angle": [-15.0, -55.0]},
			"green-noon": {"ambient_energy": 1.20, "ambient_warmth": 0.80, "ambient_color": 0xffe8be, "ambient_mix": 0.55, "fog_color": 0xf2ead8, "fog_mix": 0.70, "fog_density_mul": 0.90, "sky_top": 0x6f96b8, "sky_horizon": 0xfff0d2, "sky_mix": 0.78, "sun_color": 0xfff4d3, "sun_mix": 0.65, "sun_energy_mul": 1.05, "sun_angle": [-64.0, -20.0]},
			"mist": {"ambient_energy": 0.90, "ambient_warmth": 0.60, "ambient_color": 0xd8cfb8, "ambient_mix": 0.65, "fog_color": 0xe6e2d2, "fog_mix": 0.80, "fog_density_mul": 1.40, "sky_top": 0x8a8f80, "sky_horizon": 0xdcd9c8, "sky_mix": 0.80, "sun_color": 0xe2dcc8, "sun_mix": 0.65, "sun_energy_mul": 0.60, "sun_angle": [-24.0, -100.0]},
			"golden": {"ambient_energy": 1.15, "ambient_warmth": 0.85, "ambient_color": 0xffd49c, "ambient_mix": 0.60, "fog_color": 0xffdca8, "fog_mix": 0.72, "fog_density_mul": 1.05, "sky_top": 0x9a6a3c, "sky_horizon": 0xffd69c, "sky_mix": 0.80, "sun_color": 0xffc46e, "sun_mix": 0.80, "sun_energy_mul": 1.05, "sun_angle": [-11.0, -42.0]},
			"dusk": {"ambient_energy": 1.10, "ambient_warmth": 0.75, "ambient_color": 0xb48cb0, "ambient_mix": 0.55, "fog_color": 0xd6b0b8, "fog_mix": 0.70, "fog_density_mul": 1.15, "sky_top": 0x6a4a86, "sky_horizon": 0xffc9a8, "sky_mix": 0.80, "sun_color": 0xffab7a, "sun_mix": 0.78, "sun_energy_mul": 0.95, "sun_angle": [-7.0, -30.0]},
			"low-tide": {"ambient_energy": 1.30, "ambient_warmth": 0.90, "ambient_color": 0xffecc8, "ambient_mix": 0.50, "fog_color": 0xf6eedc, "fog_mix": 0.70, "fog_density_mul": 0.90, "sky_top": 0x8d9cb0, "sky_horizon": 0xfff6e2, "sky_mix": 0.76, "sun_color": 0xfff6e0, "sun_mix": 0.60, "sun_energy_mul": 1.05, "sun_angle": [-56.0, -12.0]},
			"night": {"ambient_energy": 0.95, "ambient_warmth": 0.30, "ambient_color": 0x5a5e92, "ambient_mix": 0.70, "fog_color": 0x586088, "fog_mix": 0.78, "fog_density_mul": 1.15, "sky_top": 0x1c2444, "sky_horizon": 0x3e4a78, "sky_mix": 0.85, "sun_color": 0xb9c7ff, "sun_mix": 0.80, "sun_energy_mul": 1.05, "sun_angle": [-24.0, 150.0]},
		},
	},
}
var zone_key: DirectionalLight3D = null
var zone_light_off := false
var zone_hour_ambient := Color.WHITE
var zone_lantern: ZoneLantern
var meadow_answer
## 686: the Grove glide gap (take-off ledge, 10 m gap, landing terrace, wind
## lantern). Preloaded: a new class_name needs an editor rescan to register.
const GlideGapScript := preload("res://world/glide_gap.gd")
var glide_gap: Node3D = null
var friends: Array[Node3D] = []
var friends_by_id: Dictionary = {}
var friend_hops: Array[float] = []
var secrets: Dictionary = {}
var secret_specs: Dictionary = {}
var accent: Color
var berry: Node3D
var time := 0.0
var enabled := false
var stage_art: Node3D
var terrain_root: Node3D
var stage_parts: Dictionary = {}
var stage_colliders: Dictionary = {}
var partial_stages := {}
var sparkles: MultiMeshInstance3D
var active_sparkles: Dictionary = {}
var fun_pass: FunPass
var curios: Array[Dictionary] = []
var gate_items: Dictionary = {}
var gather_target: Node3D
var gather_time := 0.0
var shard: Node3D
var shard_spec: Dictionary
var honey: Honey
var honey_idle := 0.0
## 680: the small life of the early islands (Grove, Falls); scenery only.
var ambient_life: AmbientLife
var landmark: Node3D
var landmark_beam: MeshInstance3D
var landmark_water: Node3D
var landmark_target: ZapTarget
var landmark_rotor: Node3D
var landmark_parts: LandmarkArtBuilder.Parts
var keepsake: IslandKeepsake
## 238: one small thing to find per zone. Four of the six live in an island;
## the meadow's stone and the market's honey drop are hub props.
var finds: Array[FoundSecret] = []
var find_ledge: Node3D = null
var storybook_leaves: Array[Node3D] = []
var wonder_line: Array = []
var wonder_cooldown := 0.0
var return_lantern: Node3D
var return_target: ZapTarget
var quest: IslandQuest
var grove_story: GroveStory
var wishing_lights: WishingLights
var sluice: FallsSluice
var regional_ending: RegionalEnding
var hour: IslandHour
var beacon_light: OmniLight3D
var beacon_lens: MeshInstance3D
var beacon_cold := Scenery.material(Color("#858ea0"))
var beacon_warm := Scenery.material(Color("#ffe09b"), 0.85)
var beacon_active := false


func setup(zone_id: String, data: AdventureContent, progress: AdventureSave) -> void:
	id = zone_id
	catalog = data
	checkpoint = progress
	definition = data.zones[id]
	accent = AdventureContent.color(int(definition.palette.accent))


func _ready() -> void:
	if id != "meadow":
		var landscape: Node3D = load("res://assets/models/%s.glb" % id).instantiate()
		add_child(landscape)
		terrain_root = landscape
		Scenery.restore_vertex_colors(landscape)
		# The rim tint needs the island's own footprint, so the walkable mesh is
		# located before the terrain shader is installed (QA-011).
		var walkable: Node = landscape.find_child("Walkable", true, false)
		var footprint: AABB = (walkable as Node3D).get_aabb() if walkable is Node3D else AABB()
		Scenery.pastel_imported_art(landscape, {
			"grassA": AdventureContent.color(int(definition.palette.grassA)),
			"grassB": AdventureContent.color(int(definition.palette.grassB)),
			"grassC": AdventureContent.color(int(definition.palette.grassC)),
			"edge": AdventureContent.color(int(definition.palette.get("edge", 0xe0c793))),
			# Ground layers are data: a zone that names no strength keeps the
			# flat surface it shipped with.
			"scree": float(definition.palette.get("scree", 0.0)),
			"runoff": float(definition.palette.get("runoff", 0.0)),
			"runoffDir": Vector2(float(definition.palette.get("runoffX", 0.55)), float(definition.palette.get("runoffZ", 0.83))),
		}, footprint.get_center(), maxf(footprint.size.x, footprint.size.z) * 0.5)
		walkable.create_trimesh_collision()
		for child in walkable.get_children():
			var body := child as StaticBody3D
			if body != null:
				body.collision_layer |= TERRAIN_LAYER
		if id in RIM_WALL_ZONES:
			_build_rim_wall(walkable as Node3D)
		var scenery := StorybookScenery.new()
		scenery.setup(id, definition, landscape, _scenery_exclusions())
		add_child(scenery)
		IslandPathsScript.build(self, definition, _terrain_height)
	if not definition.puzzles.is_empty():
		var art := load("res://assets/models/%s-puzzles.glb" % id) as PackedScene
		if art:
			stage_art = art.instantiate()
			add_child(stage_art)
	var cove_look := 0
	for spec: Dictionary in definition.stations + definition.puzzles:
		if spec.id == "meadow-shape":
			continue
		var lesson := LessonStation.new()
		lesson.name = spec.id
		lesson.help_after = checkpoint.help_after(spec.get("study", ""))
		lesson.setup(spec, catalog, accent, checkpoint.solved.has(spec.id), int(checkpoint.pages.get(spec.id, 0)))
		if id == "cove":
			# 445: the eight Cove booths take five harbour looks in order.
			lesson.harbour_look = cove_look % 5
			cove_look += 1
		if id == "meadow" and spec.id == "meadow-color":
			lesson.rotation.y = -0.92
		elif lesson.position.z > 8 and spec.has("subject") and not spec.has("reward"):
			var approach := Vector3(0, 0, 24) - lesson.position
			lesson.rotation.y = atan2(approach.x, approach.z)
		lesson.page_turned.connect(func(key: String, page: int) -> void:
			checkpoint.pages[key] = page
			checkpoint.write()
		)
		lesson.narrated.connect(func(line: Array) -> void: narrated.emit(line))
		lesson.completed.connect(func(item: LessonStation) -> void:
			if is_instance_valid(honey):
				honey.react("celebrate")
			lesson_completed.emit(item)
		)
		add_child(lesson)
		lessons.append(lesson)
		if stage_art and spec.has("art"):
			_attach_stage(spec)
			lesson.advanced.connect(_step_forward)
			lesson.completed.connect(func(item: LessonStation) -> void: _stage_state(item.definition.id, true))
	_hide_unused_stages()
	# Leftovers outside the attached mechanism groups (curios, decorations baked
	# into the island art) get the same treatment, but only what is on screen.
	StageDressing.sweep(stage_art, definition.palette, hash(id))
	# W-13: the Cove puzzle art ships hundreds of per-prop flat meshes. Merge
	# each static stage group after dressing so every authored plate, sign and
	# prop stays visible but the renderer sees a handful of shared draws. Exact
	# material sharing (rather than repainting) keeps authored rim lighting and
	# foliage colour identical; only the Cove is gated while this is proven.
	# 483: the authored puzzle stage art is merged per toggle group in every
	# zone, not only the Cove. Each mechanism's closed/open/step group keeps its
	# own visibility toggle (the batch nodes are parented inside the group); the
	# Peaks measure-bridge meshes stay authored and visible because the flicker
	# guard reads them by name.
	if stage_art != null:
		for keep in stage_art.find_children("measure-bridge-static*", "MeshInstance3D", true, false):
			(keep as MeshInstance3D).set_meta("static_batch_keep", true)
		var batch: Dictionary = StaticBatch.merge_children(stage_art)
		if OS.is_debug_build() and int(batch.groups) > 0:
			print("StageStaticBatch zone=%s: %d group(s), %d source mesh(es) -> %d draw(s)" % [id, int(batch.groups), int(batch.sources), int(batch.nodes)])
	for spec: Dictionary in definition.portals:
		_add_portal(spec)
	_add_zone_lantern()
	if id == "grove":
		_add_meadow_answer()
		_add_glide_gap()
	if OPENING_LAMP_SPOTS.has(id):
		_add_opening_lamp()
	if id == "falls":
		_add_ledge()
		_add_falls_edge()
		_add_falls_middle()
		# The pads stand first: the ground dressing reads each pad's bed off the
		# pad itself, so it cannot clear a spot the pad has left (169).
		_add_move_toys()
		_add_falls_dress()
		_add_perch_dress()
		_add_falls_read_366()
	if id == "peaks":
		_add_peaks_dress()
		_add_peaks_read_364()
	if id == "words":
		_add_words_dress()
		_add_words_trails()
		_add_words_read_362()
	if id == "grove":
		_add_grove_read_351()
	_add_landmark()
	_timed_build("island_hour", Callable(self, "_add_island_hour"))
	_add_watchers()
	_add_inventor()
	_add_oddities()
	_add_beachcomber()
	_add_keepsake()
	_timed_build("friends", Callable(self, "_add_friends"))
	_add_character_beat()
	_add_page_story()
	# Each Cove friend is one animated root: it hops and turns as a whole, but its
	# eyes, cheeks, shoes and tuft never move relative to it. Batching inside that
	# root keeps the hop and expression while collapsing its authored pieces.
	# 265: every zone, not only the Cove. A friend hops and turns as a whole and
	# its eyes, cheeks, shoes and tuft never move relative to it, so the batch
	# inside it changes nothing the child can see. The first-draw cost is paid per
	# object on this renderer (~3 ms), so 22 friend meshes in the Meadow are 22
	# objects the reveal frame had to prepare.
	for friend in friends:
		StaticBatch.merge_group(friend)
	_timed_build("curios", Callable(self, "_add_curios"))
	# 265: same for the curios in every zone. A curio is zapped and collected as a
	# whole prop; none of its child pieces is animated separately.
	for item in curios:
		StaticBatch.merge_group(item.model)
	for spec: Dictionary in definition.secrets:
		if checkpoint.discoveries.has(spec.id):
			continue
		# A second-run find waits for the zone's star. It is in the world for the
		# child who comes back, and it does not crowd the first walk or appear on
		# a sign; nothing points at it either way.
		if bool(spec.get("second_run", false)) and not checkpoint.stars.has(id):
			continue
		if spec.gate is Dictionary and not checkpoint.gates.has(spec.gate.id):
			_add_secret_gate(spec)
		else:
			_add_discovery(spec)
	_add_sparkles()
	_add_ambient_life()
	_timed_build("fun_pass", Callable(self, "_add_fun_pass"))
	_qa_hide_group()
	_qa_reveal_all()
	_add_shard()
	honey = Honey.new()
	# After the tree wakes she stops introducing herself by island and starts
	# being the bee who gave something back. Same voice, new subject.
	honey.region = "after" if checkpoint.ended else id
	add_child(honey)
	honey.spoke.connect(func(line: Array) -> void: narrated.emit(line))
	honey.petted.connect(func() -> void: narrated.emit(catalog.lines.praise))
	if catalog.quests.has(id):
		quest = IslandQuest.new()
		quest.setup(id, catalog, checkpoint, accent)
		quest.authored_rescues = id == "grove" and quest.kind == "letters"
		quest.narrated.connect(func(line: Array) -> void: narrated.emit(line))
		quest.honey_line.connect(func(line: Array) -> void:
			if is_instance_valid(honey):
				honey.say(line)
		)
		quest.changed.connect(func() -> void:
			if is_instance_valid(honey):
				honey.react("excited", 1.1)
		)
		quest.fumbled.connect(func() -> void:
			if is_instance_valid(honey):
				honey.react("curious", 1.4)
				# The retry help is already speaking, so the joke waits for it
				# instead of racing its cooldown and being dropped.
				honey.quip_later("mistake", 2.4)
		)
		quest.completed.connect(func(item: IslandQuest) -> void:
			if is_instance_valid(honey):
				honey.react("celebrate", 2.6)
				honey.perform("warm", 3.4)
			update_berry()
			quest_completed.emit(item)
		)
		add_child(quest)
		if quest.definition.has("sluice"):
			sluice = FallsSluice.new()
			sluice.name = "MillSluice"
			add_child(sluice)
			# 243: the ramps' feet come from the terrain, not from a prop's top.
			sluice.build(quest, _ground_at, _terrain_height)
			sluice.opened.connect(func() -> void:
				update_berry()
				honey.react("celebrate")
				quest.changed.emit()
			)
		if quest.definition.has("finale"):
			regional_ending = RegionalEnding.new()
			regional_ending.name = "RegionalEnding"
			add_child(regional_ending)
			regional_ending.setup(quest, _ground_at, landmark)
			regional_ending.finished.connect(func() -> void:
				_refresh_beacon()
				update_berry()
				quest.changed.emit()
				honey.react("celebrate")
			)
			_refresh_beacon()
		if id == "grove" and quest.kind == "letters":
			grove_story = GroveStory.new()
			grove_story.setup(quest, catalog, checkpoint, null, null)
			grove_story.narrated.connect(func(line: Array) -> void: narrated.emit(line))
			add_child(grove_story)
	if id == "hollow":
		wishing_lights = WishingLights.new()
		wishing_lights.name = "WishingLights"
		add_child(wishing_lights)
		wishing_lights.build(checkpoint, _ground_at)
		wishing_lights.narrated.connect(func(line: Array) -> void: narrated.emit(line))
		_add_hollow_dress_727()
	_add_finds()
	_add_roll_stands()
	if id == "cove":
		_add_cove_read_356()
	_add_return_lantern()
	update_berry()
	if id == "words":
		# 215: see `_warm_words_far_view`. Deferred so it runs after this frame's
		# build, when every node the far view draws exists.
		_warm_words_far_view.call_deferred()
	# Procedural characters build their meshes in their own _ready, which Godot
	# calls after this parent's _ready returns. Merge their static innards on the
	# next idle turn, when every authored piece exists but before play.
	call_deferred("_batch_static_art")
	_conform_contact_shadows_soon()


## 458: contact shadows are flat quads at the node origin + 18 mm (22 mm since
## 462, see RenderStyle.blob_shadow). On a slope the
## terrain rises through the quad (measured: 1.5 mm to 37 mm of ground above the
## quad under 76 of 86 shadows in the seven zones), so the shadow is cut by the
## ground and the cut line z-fights the walkable mesh. Each shadow is rebuilt as
## an 8 x 8 grid whose height follows the terrain: never below the old flat
## height, and 4 mm above the terrain where the terrain is higher. UVs stay 0..1
## so the soft radial falloff shader is unchanged.
func _conform_contact_shadows_soon() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	if is_inside_tree():
		_conform_contact_shadows()


func _conform_contact_shadows() -> void:
	var grid := 8
	for node in get_tree().get_nodes_in_group("contact_shadow"):
		var shadow := node as MeshInstance3D
		if shadow == null or not (shadow.mesh is PlaneMesh):
			continue
		var plane := shadow.mesh as PlaneMesh
		var r := plane.size.x * 0.5
		var xform := shadow.global_transform
		var inv_scale_y := 1.0 / maxf(0.0001, absf(xform.basis.y.y))
		var verts := PackedVector3Array()
		var normals := PackedVector3Array()
		var uvs := PackedVector2Array()
		var indices := PackedInt32Array()
		for j in grid + 1:
			for i in grid + 1:
				var u := float(i) / float(grid)
				var v := float(j) / float(grid)
				var local := Vector3(-r + 2.0 * r * u, 0.0, -r + 2.0 * r * v)
				var at: Vector3 = xform * local
				var h := _terrain_height(at.x, at.z)
				# Also take the highest floor within 0.5 m of the quad: the meadow's
				# ground, a stone pedestal, a platform or a batched floor a friend
				# stands on. A roof far above the quad is outside that window.
				var ray := PhysicsRayQueryParameters3D.create(Vector3(at.x, at.y + 0.5, at.z), Vector3(at.x, at.y - 0.5, at.z), 1)
				var hit := get_world_3d().direct_space_state.intersect_ray(ray)
				if not hit.is_empty():
					h = maxf(h if is_finite(h) else -INF, hit.position.y)
				var lift := 0.0
				# 462: 4 -> 10 mm clearance over the floor: the cove-tide shadow
				# support mesh sits 5.5 mm above the collider the ray finds, so the
				# old 4 mm left the shadow 1.5 mm inside that mesh.
				if is_finite(h):
					lift = maxf(0.0, h + 0.010 - at.y)
				verts.append(Vector3(local.x, lift * inv_scale_y, local.z))
				normals.append(Vector3.UP)
				uvs.append(Vector2(u, v))
				if i < grid and j < grid:
					var a := j * (grid + 1) + i
					var b := a + 1
					var c := a + grid + 1
					var d := c + 1
					indices.append_array([a, b, c, b, d, c])
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = verts
		arrays[Mesh.ARRAY_NORMAL] = normals
		arrays[Mesh.ARRAY_TEX_UV] = uvs
		arrays[Mesh.ARRAY_INDEX] = indices
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		shadow.mesh = mesh


## 263: the first look froze for about a second on the frame that first drew the
## lesson station's rune stones, board and cloth — 369 mesh nodes under one
## lesson on the `second_pass_bud` frame — because every lesson's props were
## separate draws. The Cove already batched its own; this runs it for every
## zone, and still leaves every part the lesson animates or picks up alone.
## `STARLIGHT_QA_NO_MERGE=1` turns it off for a same-world A/B.
func _batch_static_art() -> void:
	if not is_inside_tree():
		return
	if OS.get_environment("STARLIGHT_QA_NO_MERGE") == "1":
		return
	if id == "cove":
		_batch_cove_actor_static()
	if id == "hollow":
		_hollow_static_batch()
	for lesson in lessons:
		var moving: Array = []
		for part in [lesson.beacon, lesson.practice_ring]:
			if is_instance_valid(part):
				moving.append(part)
		moving.append_array(lesson.markers)
		moving.append_array(lesson.step_pads)
		var report := StaticBatch.merge_group(lesson, false, moving)
		var inside := {"sources": 0, "nodes": 0}
		# A carried stone or a socket is animated as a whole node, but its own
		# pieces never move relative to it, so each one batches internally and
		# keeps its pick-up. These are where the lesson's weight sits: 356 of the
		# 379 mesh nodes the first bud frame drew.
		for node in lesson.item_nodes + lesson.sockets:
			if not is_instance_valid(node) or not (node is Node3D):
				continue
			var inner := StaticBatch.merge_group(node as Node3D)
			inside.sources += int(inner.sources)
			inside.nodes += int(inner.nodes)
		if int(report.sources) + int(inside.sources) > 0:
			print("STATIC263 lesson=%s zone=%s sources=%d batches=%d items_sources=%d items_batches=%d" % [
				String(lesson.name), id, int(report.sources), int(report.nodes),
				int(inside.sources), int(inside.nodes)])
	# 299's flat pass across the island's authored groups was removed in 301: it
	# merged the trees and the crown-density check could no longer find them, and it
	# bought no time on the first-draw block.
	# 541: after all merging, so the occluders land on the final batch meshes, and
	# again over the next few frames so a batch a later pass touches is rebuilt.
	_refresh_camera_occluders_541.call_deferred()


func _batch_cove_actor_static() -> void:
	if not is_inside_tree() or id != "cove":
		return
	# Admiral Pinch's bucket, crab shell and eyestalk hat are each animated as a
	# whole node, but the pieces inside each one never move relative to it.
	if is_instance_valid(beachcomber):
		for part: Node3D in [beachcomber.body, beachcomber.crab, beachcomber.head, beachcomber.hat, beachcomber.claw]:
			StaticBatch.merge_group(part, true)
	# Booth bases are static wood and stone. Answer cards, the pulsing beacon,
	# marker pips and loose lesson stones stay separate because the lesson
	# animates each of those individually.
	for lesson in lessons:
		var moving: Array = [lesson.beacon]
		moving.append_array(lesson.markers)
		moving.append_array(lesson.step_pads)
		StaticBatch.merge_group(lesson, true, moving)


## 727: Lantern Hollow's own authored dress pass. 445 cut the shared scatter
## hardest here and the 445 guard pins those counts, so 727 adds a few large,
## deliberate stone pieces in the Hollow's own three colours (the court stone
## #bd9c9e, the bell-stone base #635371 and the court ember glow #ffcf90):
## a low stone apron and six tall moon stones on the open arc around the moon
## observatory, so it reads as a built place from the arrival lane; three flat
## flags leading to it from the lane; and a nine-stone kerb with six low moon
## lights around the WishingLights so the court reads as one ring, open where
## the path and the walk enter. No Light3D and no shadow casting;
## _hollow_static_batch merges the group into one draw per material and shares
## the court's materials. Nothing here is a target, a pickup, a safe key or a
## voiced line.
## 731: the six tall moon stones are solid. Each stands in a low stone foot
## (same base material, merged into the dress batch) and has one layer-1
## cylinder body in the sibling group HollowMoonSolids731 (6 bodies, 6 shapes,
## no occluder, no light, no shadow). The three flags are 2 cm slabs sunk to a
## 4 mm proud top, and the six court orbs sit 0.80 m up over their kerbs.
func _add_hollow_dress_727() -> void:
	if not is_inside_tree() or id != "hollow":
		return
	var group := Node3D.new()
	group.name = "HollowDress727"
	add_child(group)
	var stone := Scenery.material(Color("#bd9c9e"))
	var base := Scenery.material(Color("#635371"))
	var glow := Scenery.material(Color("#ffcf90"), 0.56)
	# Low stone apron around the base (radius 3.3 m, open on the lane side).
	var obs := Vector2(10.0, 23.0)
	var apron_angles: Array[float] = [230.0, 270.0, 310.0, 350.0, 30.0, 70.0, 110.0, 150.0]
	for i in apron_angles.size():
		var a := deg_to_rad(apron_angles[i])
		var p := obs + Vector2(cos(a), sin(a)) * 3.3
		var slab := Scenery.box(group, Vector3(1.25, 0.14, 0.62), Vector3(p.x, _ground_at(p.x, p.y) + 0.05, p.y), stone)
		slab.name = "Apron%d" % i
		slab.rotation.y = -a
		slab.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Six tall moon stones on the open arc of the observatory (radius 5.3 m).
	var moon_angles: Array[float] = [255.0, 300.0, 345.0, 30.0, 75.0, 120.0]
	var moon_heights: Array[float] = [2.2, 2.7, 3.0, 2.6, 2.2, 2.4]
	var moon_radii: Array[float] = [0.40, 0.46, 0.50, 0.44, 0.38, 0.42]
	# 731: the six tall stones are solid. Their bodies sit in a sibling group so
	# the dress group stays meshes only; each body is one layer-1 solid that
	# covers the foot and the stone (no occluder meta, no light). 737: two shapes
	# per body, sized to the visible stone and foot instead of one oversized one.
	var moon_solids := Node3D.new()
	moon_solids.name = "HollowMoonSolids731"
	add_child(moon_solids)
	for i in moon_angles.size():
		var a2 := deg_to_rad(moon_angles[i])
		var p2 := obs + Vector2(cos(a2), sin(a2)) * 5.3
		var gy := _ground_at(p2.x, p2.y)
		var h := moon_heights[i]
		var moon_stone := Scenery.column(group, moon_radii[i], h, Vector3(p2.x, gy + h * 0.5 - 0.06, p2.y), base, 7)
		moon_stone.name = "Moon%d" % i
		moon_stone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# 731: a 0.24 m foot that stands on the ground (7 sides, base material).
		var foot := Scenery.column(group, moon_radii[i] + 0.14, 0.24, Vector3(p2.x, gy + 0.12, p2.y), base, 7)
		foot.name = "MoonFoot%d" % i
		foot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var stone_body := StaticBody3D.new()
		stone_body.name = "MoonSolid%d" % i
		stone_body.collision_layer = 1
		stone_body.collision_mask = 0
		# 735/737: the chase arm ignores this solid; a sightline rule in Explorer
		# stops the boom on the near side of a stone that would sit between the
		# camera and the child. The child still hits it.
		stone_body.add_to_group("camera_ignored_solids")
		stone_body.position = Vector3(p2.x, gy + h * 0.5, p2.y)
		# 737: two shapes that match the visible stone and foot exactly, so the
		# third-person aim ray no longer hits an invisible oversized collar
		# (was radius +0.16 m and 6 cm taller than the mesh). The stone shape is
		# the visible column (centre 6 cm down, same radius and height); the foot
		# shape is the visible 0.24 m foot ring (radius +0.14 m) that still holds
		# the child's feet. Bodies stay 6.
		var stone_shape := CollisionShape3D.new()
		stone_shape.name = "StoneShape"
		var stone_cyl := CylinderShape3D.new()
		stone_cyl.radius = moon_radii[i]
		stone_cyl.height = h
		stone_shape.shape = stone_cyl
		stone_shape.position = Vector3(0, -0.06, 0)
		stone_body.add_child(stone_shape)
		var foot_shape := CollisionShape3D.new()
		foot_shape.name = "FootShape"
		var foot_cyl := CylinderShape3D.new()
		foot_cyl.radius = moon_radii[i] + 0.14
		foot_cyl.height = 0.24
		foot_shape.shape = foot_cyl
		foot_shape.position = Vector3(0, 0.12 - h * 0.5, 0)
		stone_body.add_child(foot_shape)
		moon_solids.add_child(stone_body)
		var orb := Scenery.orb(group, 0.11, Vector3(p2.x, gy + h - 0.02, p2.y), glow)
		orb.name = "GlowMoon%d" % i
		orb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Three flat flags from the arrival lane to the apron.
	var flag_spots: Array[Vector2] = [Vector2(1.7, 24.7), Vector2(3.6, 24.35), Vector2(5.5, 23.95)]
	for i in flag_spots.size():
		var f: Vector2 = flag_spots[i]
		# 731: a 2 cm slab sunk to a 4 mm proud top (was 8 cm thick and 8.5 cm
		# proud, which clipped the child's feet by 6.4-7.0 cm). Same material.
		var flag := Scenery.box(group, Vector3(1.5, 0.02, 0.9), Vector3(f.x, _ground_at(f.x, f.y) - 0.006, f.y), stone)
		flag.name = "Flag%d" % i
		flag.rotation.y = 0.18
		flag.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The court ring (radius 7.3 m around the wish), open toward the path and the walk.
	var wish := Vector2(0.0, 8.7)
	var kerb_angles: Array[float] = [0.0, 20.0, 40.0, 180.0, 200.0, 220.0, 300.0, 320.0, 340.0]
	var light_angles: Array[float] = [0.0, 40.0, 180.0, 220.0, 300.0, 340.0]
	for i in kerb_angles.size():
		var a3 := deg_to_rad(kerb_angles[i])
		var p3 := wish + Vector2(cos(a3), sin(a3)) * 7.3
		var gy3 := _ground_at(p3.x, p3.y)
		var kerb := Scenery.box(group, Vector3(1.10, 0.16, 0.55), Vector3(p3.x, gy3 + 0.06, p3.y), stone)
		kerb.name = "Kerb%d" % i
		kerb.rotation.y = -a3
		kerb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# 742: one layer-1 body for the six orb seats and stems (12 shapes, no
	# occluder, no light, no shadow caster, no mesh). A new body because no
	# existing Hollow body holds these pieces.
	var orb_solids := StaticBody3D.new()
	orb_solids.name = "HollowOrbSolids742"
	orb_solids.collision_layer = 1
	orb_solids.collision_mask = 0
	add_child(orb_solids)
	for i in light_angles.size():
		var a4 := deg_to_rad(light_angles[i])
		var p4 := wish + Vector2(cos(a4), sin(a4)) * 7.3
		var gy4 := _ground_at(p4.x, p4.y)
		# 731: raised to a 0.80 m centre (0.54 m above the 0.14 m kerb top) so it
		# reads as light over its stone instead of a ball hovering at knee height.
		# 735: the lift reads in play: a low stone seat on the kerb top and a thin
		# stem up into the orb bottom. Both reuse the dress group's court stone
		# material, so the batch count stays 3, the stone batch is already drawn
		# in every Hollow view and there is no new collider, light, shadow caster,
		# material or draw; the orb stays at 0.80 m.
		var seat := Scenery.column(group, 0.16, 0.05, Vector3(p4.x, gy4 + 0.165, p4.y), stone, 8)
		seat.name = "GlowSeat%d" % i
		seat.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var stem := Scenery.column(group, 0.035, 0.51, Vector3(p4.x, gy4 + 0.44, p4.y), stone, 6)
		stem.name = "GlowStem%d" % i
		stem.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# 742: the seat and its stem are solid (visible cylinder sizes, same
		# centres). They stay below 0.70 m, under every camera query, so this
		# body is not in camera_ignored_solids.
		var seat_col := CollisionShape3D.new()
		seat_col.name = "GlowSeatShape%d" % i
		var seat_cyl := CylinderShape3D.new()
		seat_cyl.radius = 0.16
		seat_cyl.height = 0.05
		seat_col.shape = seat_cyl
		seat_col.position = Vector3(p4.x, gy4 + 0.165, p4.y)
		orb_solids.add_child(seat_col)
		var stem_col := CollisionShape3D.new()
		stem_col.name = "GlowStemShape%d" % i
		var stem_cyl := CylinderShape3D.new()
		stem_cyl.radius = 0.035
		stem_cyl.height = 0.51
		stem_col.shape = stem_cyl
		stem_col.position = Vector3(p4.x, gy4 + 0.44, p4.y)
		orb_solids.add_child(stem_col)
		var orb2 := Scenery.orb(group, 0.12, Vector3(p4.x, gy4 + 0.80, p4.y), glow)
		orb2.name = "Glow%d" % i
		orb2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## 445: Hollow batches its static props and shares its plain base materials
## into one set so the same colour is one material instance across the zone.
## `STARLIGHT_QA_NO_MERGE=1` already skips this whole deferred pass.
func _hollow_static_batch() -> void:
	if not is_inside_tree() or id != "hollow":
		return
	if is_instance_valid(wishing_lights) and wishing_lights.has_method("batch_static"):
		wishing_lights.batch_static()
	# 727: merge the Hollow dress group into one batch per material. The batch
	# nodes are named HollowDressBatch* (not StaticBatch*) so the camera
	# occluder pass does not put invisible chase-camera bodies on them.
	var dress := find_child("HollowDress727", false, false) as Node3D
	if dress != null:
		var dress_sources: Array = []
		for node in dress.find_children("*", "MeshInstance3D", true, false):
			dress_sources.append(node)
		StaticBatch.merge_sources_into(dress, dress_sources, "HollowDressBatch")
	if is_instance_valid(landmark):
		var orbits := landmark.find_child("MoonOrbits", false, false) as Node3D
		if orbits != null:
			StaticBatch.merge_group(orbits)
	# Batch the imported island art by exact material (the terrain shader and
	# every animated or transparent piece is left alone by StaticBatch).
	if terrain_root != null:
		var report: Dictionary = StaticBatch.merge_group(terrain_root)
		print("HollowTerrainBatch sources=%d nodes=%d" % [int(report.sources), int(report.nodes)])
	# One shared instance per exact base material, so the roughly 200 base
	# materials of the Hollow collapse into one small shared set.
	var shared := {}
	for node in find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item == null or item.mesh == null:
			continue
		for s in item.mesh.get_surface_count():
			var mat: Material = item.get_surface_override_material(s)
			if mat == null:
				mat = item.get_active_material(s)
			if not (mat is BaseMaterial3D):
				continue
			var key := _material_key(mat)
			if not shared.has(key):
				shared[key] = mat
			elif shared[key] != mat:
				if item.material_override == mat:
					item.material_override = shared[key]
				else:
					item.set_surface_override_material(s, shared[key])
	var overrides := {}
	for node in find_children("*", "GeometryInstance3D", true, false):
		var gi := node as GeometryInstance3D
		if gi == null or gi.material_override == null:
			continue
		var om := gi.material_override
		if not (om is BaseMaterial3D):
			continue
		var okey := _material_key(om)
		if not shared.has(okey):
			shared[okey] = om
		elif shared[okey] != om:
			gi.material_override = shared[okey]
	print("HollowMaterials shared=%d" % shared.size())


func _material_key(material: Material) -> String:
	var key := material.get_class()
	for prop in material.get_property_list():
		if int(prop.usage) & PROPERTY_USAGE_STORAGE == 0:
			continue
		if prop.name in ["resource_name", "resource_path", "resource_local_to_scene", "script"]:
			continue
		key += "|%s=%s" % [prop.name, str(material.get(prop.name))]
	return key


## 215: the glade has one view a child reaches only by walking to the south-east
## rim and turning back toward the middle. Drawn for the first time on that walk,
## it cost **450.1 / 476.0 / 449.4 ms** in three runs of the Words route probe,
## once per run, at the same place (walk 69.4 m, x 16.0, z -30.3), on the frame
## the view first held 814 draws instead of 117. Nothing else about that frame
## changed: the node count stayed 4,589, static memory stayed 199.3 MB, the
## visible light count stayed 10, the zone's dusk ambient was applied at entry
## (logged before the walk), no shadow-casting light exists, and the script step
## read 10-13 ms. Hiding the 75 Sprite3D nodes did not move it, and drawing that
## view once before the walk removed it from the walk entirely (worst frame
## 450 -> 203 ms). So it is one-time draw work for a view the arrival never had,
## and the fix is to pay it where the zone is built instead of under a walking
## child's feet.
##
## The warm draws in a small off-screen render target that is never shown, so the
## arrival itself does not change: no camera is taken, no node is unhidden and
## the child's own view is untouched. `STARLIGHT_QA_NO_FAR_WARM=1` skips it, so a
## run can measure the cost against a zone that does not warm it.
const WORDS_FAR_FROM := Vector2(16.0, -30.3)
const WORDS_FAR_AT := Vector3(0.0, 1.0, 12.0)


func _warm_words_far_view() -> void:
	if DisplayServer.get_name() == "headless" or not is_inside_tree():
		return
	if OS.get_environment("STARLIGHT_QA_NO_FAR_WARM") == "1":
		print("WORDS_FARWARM skipped")
		return
	var started := Time.get_ticks_msec()
	var view := SubViewport.new()
	view.name = "WordsFarViewWarm"
	view.size = Vector2i(320, 180)
	view.own_world_3d = false
	view.world_3d = get_world_3d()
	view.render_target_clear_mode = SubViewport.CLEAR_MODE_ALWAYS
	var camera := Camera3D.new()
	camera.fov = 70.0
	camera.near = 0.05
	camera.far = 400.0
	view.add_child(camera)
	add_child(view)
	camera.current = true
	camera.global_position = Vector3(WORDS_FAR_FROM.x, _ground_at(WORDS_FAR_FROM.x, WORDS_FAR_FROM.y) + 1.45, WORDS_FAR_FROM.y)
	camera.look_at(WORDS_FAR_AT, Vector3.UP)
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	print("WORDS_FARWARM ms=%d from=(%.1f,%.1f)" % [Time.get_ticks_msec() - started, WORDS_FAR_FROM.x, WORDS_FAR_FROM.y])
	view.queue_free()


func _add_island_hour() -> void:
	hour = IslandHour.new()
	hour.name = "IslandHour"
	add_child(hour)
	hour.setup(catalog, self, id)
	hour.build(definition)
	hour.changed.connect(func(_key: String, line: Array) -> void:
		if is_instance_valid(honey):
			honey.cheer(1.1)
		narrated.emit(line)
	)
	hour.hinted.connect(func(line: Array) -> void: hour_hinted.emit(line))


func _scenery_exclusions() -> Array[Vector4]:
	# Keep a clear bubble around every place the camera can appear: props inside it
	# fill the whole arrival view.
	var out: Array[Vector4] = [Vector4(0, 0, 7, 0)]
	var hour_at := IslandHour.stand_position(definition)
	out.append(Vector4(hour_at.x, hour_at.z, 4.2, 0))
	if definition.has("spawn"):
		var spawn_at: Array = definition.spawn
		out.append(Vector4(float(spawn_at[0]), float(spawn_at[2]), 6.5, 0))
	# 611: the Falls' wind plaza. The perch, the wind column, the ledge shelf
	# and the three bounce pads teach the way up; the beacon marks it. Falls
	# scatter keeps clear of them and of the arrival sight line to the perch.
	if id == "falls":
		for keep: Array in [
			[14.0, 24.0, 4.4], [11.0, 24.0, 3.8], [4.2, 24.0, 3.4], [7.0, 24.0, 3.2],
			[7.0, 20.2, 3.0], [9.2, 28.4, 3.0], [16.55, 24.0, 2.8], [6.8, 28.4, 3.2],
		]:
			out.append(Vector4(float(keep[0]), float(keep[1]), float(keep[2]), 0))
	for spec: Dictionary in definition.stations + definition.puzzles:
		if spec.has("at"):
			out.append(Vector4(float(spec.at[0]), float(spec.at[2]), 7.5, 0))
	for spec: Dictionary in definition.portals:
		if spec.has("at"):
			out.append(Vector4(float(spec.at[0]), float(spec.at[2]), 6.5, 0))
	for spec: Dictionary in definition.friends:
		out.append(Vector4(float(spec.at[0]), float(spec.at[2]), 2.4, 0))
	var landmark_spec: Dictionary = definition.get("landmark", {})
	if landmark_spec.has("at"):
		out.append(Vector4(float(landmark_spec.at[0]), float(landmark_spec.at[2]), 12.0, 0))
	for spec: Dictionary in definition.secrets:
		out.append(Vector4(float(spec.at[0]), float(spec.at[2]), 1.8, 0))
	if catalog.quests.has(id):
		var quest_data: Dictionary = catalog.quests[id]
		var target: Dictionary = quest_data.get("target", {})
		if target.has("at"):
			out.append(Vector4(float(target.at[0]), float(target.at[2]), 5.0, 0))
		for item: Dictionary in quest_data.get("items", []):
			out.append(Vector4(float(item.at[0]), float(item.at[2]), 2.4, 0))
	return out


## Relayed from the meadow's one speaking channel: a line that is not part of a
## conversation just cut whatever was playing.
func note_line(id: String) -> void:
	if is_instance_valid(oddities):
		oddities.note_line(id)


func tick(delta: float, explorer: Explorer) -> void:
	if meadow_answer != null:
		meadow_answer.tick(delta, explorer)
	if opening_lamp != null:
		opening_lamp.wake(bool(checkpoint.story.get("star-lantern-lit", false)))
		opening_lamp.tick(delta, explorer)
	if zone_lantern != null:
		zone_lantern.tick(delta, explorer)
	if not enabled:
		return
	time += delta
	if not watchers.is_empty() and watchers[0].player == null:
		for watcher in watchers:
			watcher.watch(explorer)
	if is_instance_valid(inventor) and inventor.player == null:
		inventor.watch(explorer)
	if is_instance_valid(wick_bench):
		wick_bench.tick(delta, explorer.reduced_motion)
	if is_instance_valid(page_story):
		page_story.tick(delta, explorer.reduced_motion)
	if is_instance_valid(character_beat):
		character_beat.tick(delta, explorer.reduced_motion)
	if is_instance_valid(oddities):
		if oddities.player == null:
			oddities.watch(explorer)
		oddities.tick(delta, explorer)
	if is_instance_valid(beachcomber):
		if beachcomber.player == null:
			beachcomber.watch(explorer)
		beachcomber.tick(delta)
	if is_instance_valid(honey):
		if honey.target == null:
			honey.follow(explorer)
		if explorer.velocity.length() < 0.18:
			honey_idle += delta
		else:
			honey_idle = 0.0
		if honey_idle > 24.0:
			honey_idle = 0.0
			var hint_target := nearest_lesson(explorer.position)
			var regional_audio := is_instance_valid(regional_ending) and regional_ending.focuses_audio(explorer.position)
			var festival_audio := is_instance_valid(wishing_lights) and checkpoint.ended
			var duet_audio := is_instance_valid(oddities) and oddities.performing()
			if hint_target and not hint_target.solved and not regional_audio and not festival_audio and not duet_audio:
				honey.say(hint_target.definition.hint)
	for lesson in lessons:
		lesson.face_player(explorer, delta)
		if DisplayServer.get_name() != "headless":
			lesson.set_focus(explorer.position.distance_to(lesson.position) < 34.0)
	for i in friends.size():
		var friend := friends[i]
		friend_hops[i] = maxf(0, friend_hops[i] - delta * 1.45)
		friend.position.y = float(definition.friends[i].at[1]) + 0.07 * absf(sin(time * 2.2 + i)) + 0.7 * sin(PI * friend_hops[i])
		var look := Vector3(explorer.position.x, friend.position.y, explorer.position.z)
		if look.distance_squared_to(friend.position) > 0.02:
			friend.rotation.y = atan2(look.x - friend.position.x, look.z - friend.position.z)
	for portal in portals:
		var swirl: MeshInstance3D = portal.get_meta("swirl")
		var pulse_t := float(portal.get_meta("open_pulse", -1.0))
		if pulse_t >= 0.0:
			pulse_t += delta
			var k := clampf(pulse_t / 0.9, 0.0, 1.0)
			var swell := sin(k * PI)
			swirl.scale = Vector3.ONE * (1.0 + 1.15 * swell)
			var glow_mat = portal.get_meta("glow_mat", null)
			if glow_mat is StandardMaterial3D:
				glow_mat.emission_energy_multiplier = 0.42 + 1.9 * swell
			var veil_mat = portal.get_meta("veil_mat", null)
			if veil_mat is StandardMaterial3D:
				veil_mat.albedo_color = Color(veil_mat.albedo_color.r, veil_mat.albedo_color.g, veil_mat.albedo_color.b, 0.19 + 0.26 * swell)
			if k >= 1.0:
				swirl.scale = Vector3.ONE
				if glow_mat is StandardMaterial3D:
					glow_mat.emission_energy_multiplier = 0.42
				if veil_mat is StandardMaterial3D:
					veil_mat.albedo_color = Color(veil_mat.albedo_color.r, veil_mat.albedo_color.g, veil_mat.albedo_color.b, 0.19)
				portal.set_meta("open_pulse", -1.0)
				portal_pulses_done += 1
			else:
				portal.set_meta("open_pulse", pulse_t)
		swirl.rotate_y(delta * 0.45)
		var gap := explorer.position.distance_to(portal.position)
		if portal.get_meta("locked"):
			if gap < 4.5 and not portal.get_meta("told"):
				portal.set_meta("told", true)
				narrated.emit(catalog.lines.sleepy if portal.get_meta("destination") == "hollow" else catalog.lines.arches)
		elif gap < 2.35:
			portal_reached.emit(portal.get_meta("destination"))
			return
	_tick_landmark(delta, explorer.reduced_motion)
	for pad in bounce_pads:
		pad.tick(delta, explorer.reduced_motion)
	if is_instance_valid(wind):
		wind.tick(delta, explorer.reduced_motion)
	if is_instance_valid(ambient_life):
		ambient_life.tick(delta, explorer)
	if is_instance_valid(hour):
		# 560 (D35): the Hollow bell-stone card holds the hourglass hint off.
		if is_instance_valid(wishing_lights) and wishing_lights.hour_hint_hold() > 0.0:
			hour.hold_hint(wishing_lights.hour_hint_hold())
		hour.tick(delta, explorer)
	if is_instance_valid(wishing_lights):
		wishing_lights.tick(delta, explorer)
	if is_instance_valid(regional_ending):
		regional_ending.tick(delta, explorer.reduced_motion)
	if is_instance_valid(quest):
		quest.tick(delta, explorer)
	# A completed quest can cross its last berry gate on the same frame that
	# emits `completed`, before the completion callback has seen every item.
	# Retry the reveal while the island is live so a finished Falls wheel cannot
	# leave its Starberry invisible until a reload.
	if not is_instance_valid(berry) and checkpoint.adventure_berry_ready(id):
		update_berry()
	_tick_return_lantern(delta, explorer)
	_tick_curios(delta, explorer)
	_tick_finds(explorer)
	_tick_roll_stands(delta, explorer)
	if is_instance_valid(berry):
		berry.position.y = float(berry.get_meta("hover_y")) + sin(time * 2.4) * 0.21
		berry.rotation.y += delta * 0.85
		if explorer.position.distance_to(berry.position) < 2.3:
			_collect_berry()
	_tick_sparkles(explorer.position + Vector3.UP * 0.75, delta)
	if is_instance_valid(shard):
		shard.rotation.y = time
		if explorer.position.distance_to(shard.position) < 1.8:
			checkpoint.shards[shard_spec.id] = true
			checkpoint.write()
			shard.queue_free()
			shard = null
			shard_found.emit(shard_spec.collect)
	for key: String in secrets.keys():
		var treasure: Node3D = secrets[key]
		var spec: Dictionary = secret_specs.get(key, {})
		var hour_now := hour.hour_key if is_instance_valid(hour) else ""
		treasure.visible = HourRules.visible_at(spec, hour_now)
		if not treasure.visible:
			continue
		if not treasure.has_meta("fixed_front"):
			treasure.rotation.y += delta * 0.48
		if explorer.position.distance_to(treasure.position) < 1.85:
			# Hide before the deferred free: a found treasure must not remain on
			# screen for a frame after its save entry has already gone.
			treasure.visible = false
			treasure.queue_free()
			secrets.erase(key)
			secret_specs.erase(key)
			if is_instance_valid(honey):
				honey.cheer()
			discovery_found.emit(key)


## Wordless world personality: stones with eyes that watch from a distance and
## sink out of sight when a child turns to look. No prompt, no collision, no
## line of dialogue, so it can never become a tutorial or a scare.
const WATCHERS := {
	"grove": [Vector3(-7.5, 0, 3.5), Vector3(8.0, 0, -5.0)],
	"hollow": [Vector3(-9.0, 0, 5.5), Vector3(6.5, 0, -8.0)],
}
var watchers: Array[Watcher] = []
var inventor: FallsInventor
var wick_bench: WickBench
var wick_bench_target: ZapTarget
var page_story: PagePuffStory
var page_puff_friend: Node3D
var character_beat: CharacterBeat
var character_beat_friend: Node3D
var oddities: IslandOddities
var beachcomber: Beachcomber


## The island's own weirdness: whispering trees, a boiler that pops, chime
## stones, a self-editing sign, a tide with opinions. Built only where it has
## something to do, so no island repeats another's gimmick.
func _add_oddities() -> void:
	if id not in ["grove", "falls", "peaks", "words", "cove"]:
		return
	oddities = IslandOddities.new()
	oddities.name = "Oddities"
	add_child(oddities)
	oddities.build(id, checkpoint, _ground_at)
	oddities.narrated.connect(func(line: Array) -> void: narrated.emit(line))
	oddities.contraption_popped.connect(func() -> void:
		if is_instance_valid(inventor):
			inventor.speak()
	)
	oddities.duet_played.connect(func() -> void:
		if is_instance_valid(inventor):
			inventor.react()
		if is_instance_valid(honey):
			# She is the one being talked about, so she listens before she answers.
			honey.perform("suspicious", 5.0)
	)


## Admiral Pinch only exists at the Cove, where the tide gives him something to
## have opinions about. He is added after the oddities so he can hear them.
func _add_beachcomber() -> void:
	if id != "cove":
		return
	beachcomber = Beachcomber.new()
	var middle := AdventureContent.vec(definition.center)
	var at := middle + Vector3(-5.4, 0, -4.0)
	if is_instance_valid(oddities):
		at = oddities.clear_spot(Vector3(-5.4, 0, -4.0), 6.0)
	else:
		at.y = _ground_at(at.x, at.z)
	beachcomber.position = at
	beachcomber.rotation.y = atan2(middle.x - at.x, middle.z - at.z)
	# The Cove hears about the tree too, including a certain returned boot.
	beachcomber.postgame = checkpoint.ended
	add_child(beachcomber)
	# His reviews are ambient commentary, not answers to a zap, so they queue
	# behind whatever the narrator is saying instead of ending its sentence.
	beachcomber.spoke.connect(func(line: Array) -> void: narrated.emit(SpeechPolicy.waiting([line[0], line[1]])))
	if is_instance_valid(oddities):
		oddities.tide_arrived.connect(func(kind: int, where: Vector3) -> void:
			if is_instance_valid(beachcomber):
				beachcomber.witness(kind, where)
		)


## One post-star return reason per lifted zone. The prop is built only when the
## star was already in the save at island load, so earning the star during this
## visit does not immediately pay the return beat. Zapping the authored prop
## earns one Story page; that page is the concrete reason to come back.
func _add_keepsake() -> void:
	if id != "falls" and id != "cove":
		return
	if not checkpoint.stars.has(id):
		return
	var spec: Dictionary = IslandKeepsake.PAGES
	if not spec.has(id):
		return
	# Falls puts the test flight on the quiet bench side, not in front of the
	# boiler and its busy glass gauge. Cove keeps the stand beside the lighthouse.
	var offset := Vector3(-9.4, 0, 8.2) if id == "falls" else Vector3(-7.2, 0, 4.6)
	var at := (landmark.position if is_instance_valid(landmark) else AdventureContent.vec(definition.center)) + offset
	at.y = _ground_at(at.x, at.z)
	keepsake = IslandKeepsake.new()
	keepsake.name = "PostStarKeepsake"
	keepsake.position = at
	var middle := AdventureContent.vec(definition.center)
	# The authored models face local -Z; the path is on the centre side, so add
	# a half turn rather than presenting the back of the booth to the child.
	keepsake.rotation.y = atan2(middle.x - at.x, middle.z - at.z) + PI
	keepsake.setup(id, checkpoint.story_pages.has(str(spec[id])))
	add_child(keepsake)
	# On a return visit the resident has moved to the new post-star prop. That
	# makes the character beat spatial and discoverable rather than a line that
	# plays from an old bench on the far side of the island.
	if is_instance_valid(inventor):
		# Keep Wick behind the right-hand post, clear of the mature tree on the
		# left and in front of the gantry from the path camera. The old left-hand
		# spot read as a blue shape behind the trunk; the near-right spot hid the
		# rocket. From here he faces the prop and the arriving child.
		_place_resident_at_keepsake(inventor, keepsake, Vector3(3.6, 0, -2.2))
	if is_instance_valid(beachcomber):
		_place_resident_at_keepsake(beachcomber, keepsake, Vector3(3.0, 0, 0.8))
	keepsake.narrated.connect(func(line: Array) -> void: narrated.emit(line))
	keepsake.earned.connect(_on_keepsake_earned)


func _place_resident_at_keepsake(resident: Node3D, stand: Node3D, local_offset: Vector3) -> void:
	var at := stand.to_global(local_offset)
	at.y = _ground_at(at.x, at.z)
	resident.position = at
	resident.rotation.y = atan2(stand.global_position.x - at.x, stand.global_position.z - at.z)


func _on_keepsake_earned(page_id: String) -> void:
	if page_id.is_empty():
		return
	checkpoint.story_pages[page_id] = true
	checkpoint.story[page_id] = true
	checkpoint.write()
	if is_instance_valid(inventor):
		inventor.react(4.2)
	if is_instance_valid(beachcomber):
		beachcomber.speak()
	if is_instance_valid(honey):
		honey.perform("curious", 2.8)


func _add_watchers() -> void:
	for offset: Vector3 in WATCHERS.get(id, []):
		var at := Vector3(offset.x, _ground_at(offset.x, offset.z), offset.z)
		# Refuse a spot on top of something tall: a watcher floating in a canopy
		# reads as a bug, not a joke.
		if absf(at.y) > 9.0:
			continue
		var watcher := Watcher.new()
		watcher.position = at
		watcher.rotation.y = randf_range(-PI, PI)
		add_child(watcher)
		watchers.append(watcher)


## Hidden finds are a bonus trail, counted by island so three treasures in the
## meadow is one clue, not three. Story progress never depends on them.
func mystery_clues() -> int:
	return MysteryTrail.clue_islands(checkpoint.discoveries, catalog.zones)


## 0 dim tree, 1 Honey nervous, 2 confession and key. Derived from the save's
## stars, so it is the same in every island and on every visit.
func mystery_stage() -> int:
	return MysteryTrail.stage(checkpoint.stars, catalog.star_order)


## Wick only exists in the Falls, beside the mill. His lines are his own bake
## with his own voice; the island gates when he may speak.
func _add_inventor() -> void:
	if id != "falls":
		return
	inventor = FallsInventor.new()
	var at := landmark.position + Vector3(-3.4, 0, 2.6) if is_instance_valid(landmark) else Vector3(-3.4, 0, 2.6)
	at.y = _ground_at(at.x, at.z)
	inventor.position = at
	# Angle Wick toward the mill yard rather than the wall, so the child sees
	# his face in profile instead of his back when they reach the bench.
	var middle := AdventureContent.vec(definition.center)
	inventor.rotation.y = atan2(middle.x - at.x, middle.z - at.z)
	inventor.postgame = checkpoint.ended
	add_child(inventor)
	inventor.spoke.connect(func(line: Array) -> void: narrated.emit(line))

	# Wick's bench is his character beat, not a landmark. It sits just off the
	# mill path so the child finds it while circling the wheel, and its crank is
	# the same ordinary layer-2 target as every other zap prop.
	# 545: at (-5.65, 3.35) the whole bench, its back rail and its legs stood inside
	# the Falls mill pool (pool rim ratio 0.45-0.85 of the 3.3 x 2.4 m ellipse about
	# (-7.6, 16.6)). Moved out to the bank east of the pool, clear of the water.
	# 546: the 545 spot (-3.9, 6.1) sat 0.15 m from paddle-three's pickup box
	# (1.5 m cube about (-4.0, 21.0)); from there the crank's own target box and
	# the probe's chase-camera ray met paddle three, and the crank faced the zone
	# centre (away from the mill landing the child walks in from). Now at
	# (-2.6, 5.4) on the open grass between the pool and the mill steps: rim ratio
	# 1.75 at the centre (nearest corner 1.63), clear of paddle three's box and
	# 2.9 m from Wick, and the crank (local +z) faces the mill landing
	# (landmark + (0, 0, 7.9)): the child steps off the landing to the bench
	# front with the crank toward them.
	wick_bench = WickBench.new()
	wick_bench.name = "WickBench"
	var bench_at := landmark.position + Vector3(-2.6, 0, 5.4) if is_instance_valid(landmark) else Vector3(-2.6, 0, 19.4)
	bench_at.y = _ground_at(bench_at.x, bench_at.z)
	wick_bench.position = bench_at
	var bench_landing := landmark.position + Vector3(0.0, 0.0, 7.9) if is_instance_valid(landmark) else Vector3(0.0, 0.0, 21.9)
	wick_bench.rotation.y = atan2(bench_landing.x - bench_at.x, bench_landing.z - bench_at.z)
	add_child(wick_bench)
	wick_bench_target = wick_bench.target
	wick_bench.activated.connect(_on_wick_bench_activated)
	wick_bench.setup(checkpoint.story_pages.has(WickBench.STORY_PAGE))


## Wick's bench earns one character Story page. The page ledger is the single
## owner of the reward; the bench can replay its line and its little machine
## forever without paying twice.
func _on_wick_bench_activated(first_time: bool) -> void:
	if first_time:
		checkpoint.story_pages[WickBench.STORY_PAGE] = true
		checkpoint.story[WickBench.STORY_PAGE] = true
		checkpoint.write()
		if is_instance_valid(inventor):
			inventor.react(4.5)
		if is_instance_valid(honey):
			honey.perform("curious", 3.2)
	narrated.emit(WickBench.LINE)


func _ground_at(x: float, z: float) -> float:
	var ray := PhysicsRayQueryParameters3D.create(Vector3(x, 60, z), Vector3(x, -60, z), 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	return hit.position.y if not hit.is_empty() else 0.0


## Terrain-only height: trails must not climb trees, rocks or study stations.
func _terrain_height(x: float, z: float) -> float:
	var ray := PhysicsRayQueryParameters3D.create(Vector3(x, 60, z), Vector3(x, -60, z), TERRAIN_LAYER)
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	return hit.position.y if not hit.is_empty() else INF


## One invisible wall on the Words walkable mesh's own outline.
##
## A child walked off the south rim, fell about 12 m and waited for the leash in
## `meadow.gd` (radius * 0.982 = 56.96 m) to snap him back to the spawn. The leash
## is a circle, and the terrain mesh ends inside it, so the fall happens first.
## This is that rim: a closed ribbon of the walkable mesh's own lip, 6 m above and
## RIM_DEPTH below it, so a jump cannot clear it and no ground under it can show
## daylight. No light, no mesh, no draw. It sits **on** the lip points, with no
## inset: 243 deleted the `RIM_INSET` constant, which was never read.
##
## The height comes from the hull points' own vertices, not a ray: the terrain
## collider is created in this same frame and a ray would not see it yet.
## 241: the Falls and the Cove join the Words. Audit 239 flew both lips: a jump
## and a sail left the walkable mesh, and the leash snapped her 59 m back to the
## spawn. Each zone gets the same invisible ribbon at its own lip; it is the walk
## frame's outline, so it cannot cut a path that stays on the walkable mesh.
const RIM_WALL_ZONES := ["words", "falls", "cove"]
## How far the ribbon stands **above** the lip, and how far it reaches **below**
## it. The two are separate numbers on purpose: 243 found that the old single
## `RIM_HEIGHT` measured the whole strip from a 1 m skirt, so lowering the skirt
## lowered the wall's top with it and the wall vanished below the ground.
const RIM_ABOVE := 5.0
## 243: the skirt. The lip height is the highest vertex in a 2 m cell, so the
## ground at the ribbon's own line can sit lower: 243 measured 0.45 m of daylight
## under a 1 m skirt at the Falls east shelf and 0.21 m at the Cove, a slit a child
## could stand in at the wall's base. The skirt now runs below the cliff base, so
## no heading has daylight under the wall. Collision only, under the walkable
## surface, so it can take no path from the child.
const RIM_DEPTH := 6.0
const RIM_HEADINGS := 96
const RIM_DROP := 1.2
var rim_outline := PackedVector2Array()
var rim_walls := 0
## 652: one hole in the rim ribbon, in island-local XZ: the Cove jetty deck's
## own footprint (read from the deck body, not typed in). The sea guard at the
## plateau rim already has a gap on the jetty line; the rim ribbon was the
## second invisible wall across the deck and stopped the child 3.2 m in.
var rim_opening := Rect2()


func _build_rim_wall(walkable: Node3D) -> void:
	var scan := _walkable_vertices(walkable)
	var points: PackedVector2Array = scan[0]
	var heights: Dictionary = scan[1]
	if points.size() < 3:
		push_warning("RimWall(%s): no walkable vertices" % id)
		return
	# The walkable mesh includes the 12 m cliff skirt, so the mesh's own outer
	# edge is at the bottom of the cliff, not at the lip. A 2 m height grid from
	# the vertices gives the top surface without a ray (the collider is created in
	# this same frame). For each of 96 headings, march in from outside and stop at
	# the last radius still within RIM_DROP of the plateau: that is the lip.
	var grid := {}
	for p in points:
		var cell := Vector2i(floori(p.x * 0.5), floori(p.y * 0.5))
		var h := float(heights.get(_rim_key(p), 0.0))
		if not grid.has(cell) or float(grid[cell]) < h:
			grid[cell] = h
	var centre := Vector2.ZERO
	for p in points:
		centre += p
	centre /= float(points.size())
	var lip := PackedVector2Array()
	var lip_h: Array[float] = []
	for i in RIM_HEADINGS:
		var dir := Vector2(cos(TAU * float(i) / float(RIM_HEADINGS)), sin(TAU * float(i) / float(RIM_HEADINGS)))
		var ref := -1.0e9
		for r in range(30, 43):
			ref = maxf(ref, _rim_cell(grid, centre + dir * float(r)))
		if ref < -100.0:
			continue
		for r in range(58, 28, -1):
			var p := centre + dir * float(r)
			var h := _rim_cell(grid, p)
			if h >= ref - RIM_DROP:
				lip.append(p)
				lip_h.append(h)
				break
	if lip.size() < 24:
		push_warning("RimWall(%s): no lip found (%d points)" % [id, lip.size()])
		return
	rim_outline = lip
	# One closed vertical ribbon on the lip, not a ring of boxes: two boxes meet in
	# a V at every inward notch, and a child walked 9.5 m through the 45 degree one.
	# A ribbon has no corners to pass between. It is hidden; collision does not need
	# the mesh drawn.
	var verts := PackedVector3Array()
	var indices := PackedInt32Array()
	for i in rim_outline.size():
		var p := rim_outline[i]
		var bottom := lip_h[i] - RIM_DEPTH
		verts.append(Vector3(p.x, bottom, p.y))
		verts.append(Vector3(p.x, lip_h[i] + RIM_ABOVE, p.y))
	var count := rim_outline.size()
	for i in count:
		var p := rim_outline[i]
		var q := rim_outline[(i + 1) % count]
		var hp: float = lip_h[i]
		var hq: float = lip_h[(i + 1) % count]
		for span in _rim_clip(p, q):
			var ta: float = span[0]
			var tb: float = span[1]
			var a := p.lerp(q, ta)
			var b := p.lerp(q, tb)
			var ha := lerpf(hp, hq, ta)
			var hb := lerpf(hp, hq, tb)
			var base := verts.size()
			verts.append(Vector3(a.x, ha - RIM_DEPTH, a.y))
			verts.append(Vector3(a.x, ha + RIM_ABOVE, a.y))
			verts.append(Vector3(b.x, hb - RIM_DEPTH, b.y))
			verts.append(Vector3(b.x, hb + RIM_ABOVE, b.y))
			indices.append_array([base, base + 2, base + 3, base, base + 3, base + 1])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var item := MeshInstance3D.new()
	item.name = "RimWall"
	item.mesh = mesh
	item.visible = false
	item.create_trimesh_collision()
	add_child(item)
	for child in item.get_children():
		var body := child as StaticBody3D
		if body != null:
			body.collision_layer = 1
			body.collision_mask = 0
			# A trimesh collides on one side only. The inward notch reverses the
			# winding on part of the ribbon, so without this the wall is solid on
			# some headings and absent on others: the first ribbon run fell on 8.
			for piece in body.get_children():
				var collider := piece as CollisionShape3D
				if collider != null and collider.shape is ConcavePolygonShape3D:
					(collider.shape as ConcavePolygonShape3D).backface_collision = true
			rim_walls = body.get_shape_owners().size()
	print("RIM_WALL island=%s vertices=%d lip=%d points=%d walls=%d" % [id, points.size(), lip.size(), rim_outline.size(), rim_walls])


## 652: the parts of the lip segment p->q that lie outside `rim_opening`.
## No opening (or a segment that misses it) returns the whole segment.
func _rim_clip(p: Vector2, q: Vector2) -> Array:
	var r := rim_opening
	if r.size.x <= 0.0 or r.size.y <= 0.0:
		return [[0.0, 1.0]]
	var d := q - p
	var t0 := 0.0
	var t1 := 1.0
	for axis in 2:
		var pv := p.x if axis == 0 else p.y
		var dv := d.x if axis == 0 else d.y
		var lo := r.position.x if axis == 0 else r.position.y
		var hi := lo + (r.size.x if axis == 0 else r.size.y)
		if absf(dv) < 1e-9:
			if pv < lo or pv > hi:
				return [[0.0, 1.0]]
		else:
			var ta := (lo - pv) / dv
			var tb := (hi - pv) / dv
			if ta > tb:
				var tmp := ta
				ta = tb
				tb = tmp
			t0 = maxf(t0, ta)
			t1 = minf(t1, tb)
	if t0 >= t1:
		return [[0.0, 1.0]]
	var out: Array = []
	if t0 > 0.001:
		out.append([0.0, t0])
	if t1 < 0.999:
		out.append([t1, 1.0])
	return out


static func _rim_cell(grid: Dictionary, p: Vector2) -> float:
	return float(grid.get(Vector2i(floori(p.x * 0.5), floori(p.y * 0.5)), -1000.0))


## Every walkable vertex in island space, plus each XZ point's own height.
func _walkable_vertices(walkable: Node3D) -> Array:
	var points := PackedVector2Array()
	var heights := {}
	if walkable == null:
		return [points, heights]
	var items: Array[Node] = [walkable]
	items.append_array(walkable.find_children("*", "MeshInstance3D", true, false))
	for node: Node in items:
		var item := node as MeshInstance3D
		if item == null or item.mesh == null:
			continue
		for s in item.mesh.get_surface_count():
			var arrays := item.mesh.surface_get_arrays(s)
			if arrays.size() <= Mesh.ARRAY_VERTEX:
				continue
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			for v in verts:
				var local := to_local(item.to_global(v))
				var flat := Vector2(local.x, local.z)
				points.append(flat)
				heights[_rim_key(flat)] = local.y
	return [points, heights]


static func _rim_key(p: Vector2) -> Vector2i:
	return Vector2i(roundi(p.x * 20.0), roundi(p.y * 20.0))


func _solid(parent: Node3D, shape: Shape3D, at: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position = at
	body.add_child(collider)
	parent.add_child(body)
	return body


## Called by `IslandHour.apply_hour` after the shared hour has been applied, so it
## runs on every entry and on every hourglass turn. `hour_ambient` is the hour's
## own ambient colour before the cool fill mixed it, which is what this zone
## comes back toward.
func apply_zone_light(environment: Environment, sun: DirectionalLight3D, hour_ambient: Color) -> void:
	var spec: Dictionary = ZONE_LIGHT.get(id, {})
	if spec.is_empty() or environment == null:
		return
	# 678: a zone may give an hour its own air. `by_hour` rows use the same keys
	# as the zone row and win for the hour they name; the zone row stays the
	# default for any hour it does not name (and for every zone with no
	# `by_hour`). The hour's grass colour and the shared exposure are untouched.
	var by_hour: Dictionary = spec.get("by_hour", {})
	if not by_hour.is_empty() and is_instance_valid(hour) and by_hour.has(hour.hour_key):
		spec = spec.duplicate()
		spec.merge(by_hour[hour.hour_key], true)
	# 651: the story's ending is the payoff and keeps the 11.115 dusk light exactly.
	# The save records the ending before its first shot, so story_ending_done() is
	# true while the ending plays and after it. The hub then takes nothing from the
	# zone air: no ambient multiplier or colour mix, no fog colour or density, no
	# sky colour, no sun colour, angle or energy. The other four zones keep their
	# air and the five palettes are unchanged.
	if id == "meadow" and checkpoint != null and checkpoint.story_ending_done():
		if is_instance_valid(zone_key):
			zone_key.visible = false
		return
	var hours: Array = spec.get("hours", [])
	if not hours.is_empty() and is_instance_valid(hour) and not hours.has(hour.hour_key):
		if is_instance_valid(zone_key):
			zone_key.visible = false
		return
	zone_hour_ambient = hour_ambient
	if zone_light_off:
		if is_instance_valid(zone_key):
			zone_key.visible = false
		return
	environment.ambient_light_color = environment.ambient_light_color.lerp(hour_ambient, float(spec.ambient_warmth))
	environment.ambient_light_energy *= float(spec.ambient_energy)
	if spec.has("ambient_color"):
		environment.ambient_light_color = environment.ambient_light_color.lerp(AdventureContent.color(int(spec.ambient_color)), float(spec.get("ambient_mix", 0.0)))
	_apply_zone_air(environment, sun, spec)
	if float(spec.key_energy) <= 0.0:
		if is_instance_valid(zone_key):
			zone_key.visible = false
		print("ZONE_LIGHT zone=%s ambient=%.3f warmth=%.2f key=0" % [
			id, environment.ambient_light_energy, float(spec.ambient_warmth),
		])
		return
	if not is_instance_valid(zone_key):
		zone_key = DirectionalLight3D.new()
		zone_key.name = "ZoneKey"
		zone_key.light_specular = 0.0
		zone_key.shadow_enabled = false
		zone_key.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
		add_child(zone_key)
	zone_key.light_color = AdventureContent.color(int(spec.key_color))
	zone_key.light_energy = float(spec.key_energy)
	var yaw := float(spec.key_swing)
	if is_instance_valid(sun):
		yaw += sun.rotation_degrees.y
	zone_key.rotation_degrees = Vector3(float(spec.key_pitch), yaw, 0.0)
	zone_key.visible = true
	print("ZONE_LIGHT zone=%s ambient=%.3f warmth=%.2f key=%.2f pitch=%.0f yaw=%.0f" % [
		id, environment.ambient_light_energy, float(spec.ambient_warmth), zone_key.light_energy,
		zone_key.rotation_degrees.x, zone_key.rotation_degrees.y,
	])


## 649: the colour half of the zone's air. Fog colour, sky colours and the sun
## colour are lerped toward the zone's own colours after the hour has set them,
## so an hourglass turn still moves the light while the place keeps its hue. The
## fog density never goes above the shared look ceiling.
func _apply_zone_air(environment: Environment, sun: DirectionalLight3D, spec: Dictionary) -> void:
	if spec.has("fog_color"):
		environment.fog_light_color = environment.fog_light_color.lerp(AdventureContent.color(int(spec.fog_color)), float(spec.get("fog_mix", 0.0)))
	if spec.has("fog_density_mul"):
		environment.fog_density = minf(environment.fog_density * float(spec.fog_density_mul), RenderStyle.fog_ceiling_for())
	var sky: ProceduralSkyMaterial = null
	if environment.sky:
		sky = environment.sky.sky_material as ProceduralSkyMaterial
	if sky != null and spec.has("sky_top"):
		var mix := float(spec.get("sky_mix", 0.0))
		sky.sky_top_color = sky.sky_top_color.lerp(AdventureContent.color(int(spec.sky_top)), mix)
		if spec.has("sky_horizon"):
			sky.sky_horizon_color = sky.sky_horizon_color.lerp(AdventureContent.color(int(spec.sky_horizon)), mix)
			sky.ground_horizon_color = sky.sky_horizon_color.darkened(0.07)
	if sun != null:
		if spec.has("sun_color"):
			sun.light_color = sun.light_color.lerp(AdventureContent.color(int(spec.sun_color)), float(spec.get("sun_mix", 0.0)))
		if spec.has("sun_energy_mul"):
			sun.light_energy *= float(spec.sun_energy_mul)
		if spec.has("sun_angle"):
			var angle: Array = spec.sun_angle
			sun.rotation_degrees = Vector3(float(angle[0]), float(angle[1]), 0.0)
			RenderStyle.apply_fill(sun.get_parent().get_node_or_null("SkyFill") as DirectionalLight3D, sun)
	print("ZONE_AIR zone=%s hour=%s fog=%s fog_density=%.6f ambient=%s ambient_e=%.3f sky_top=%s sky_horizon=%s sun=%s sun_e=%.2f sun_rot=(%.0f, %.0f)" % [
		id, hour.hour_key if is_instance_valid(hour) else "-", environment.fog_light_color.to_html(false), environment.fog_density,
		environment.ambient_light_color.to_html(false), environment.ambient_light_energy,
		sky.sky_top_color.to_html(false) if sky != null else "-",
		sky.sky_horizon_color.to_html(false) if sky != null else "-",
		sun.light_color.to_html(false) if sun != null else "-", sun.light_energy if sun != null else 0.0,
		sun.rotation_degrees.x if sun != null else 0.0, sun.rotation_degrees.y if sun != null else 0.0,
	])


## The cost probe's control: the same hour with the zone's own light off. It
## re-applies the shared hour, which is what the other four zones get.
func set_zone_light(on: bool) -> void:
	zone_light_off = not on
	if is_instance_valid(hour):
		hour.apply_hour(hour.hour_key, false)


func _add_landmark() -> void:
	var spec: Dictionary = definition.get("landmark", {})
	if spec.is_empty():
		return
	var at := AdventureContent.vec(spec.at)
	at.y = _ground_at(at.x, at.z)
	landmark = Node3D.new()
	landmark.position = at
	landmark.scale = Vector3.ONE * 1.35
	landmark.rotation.y = float(spec.get("yaw", 0.0))
	add_child(landmark)
	wonder_line = spec.get("wonder", [])
	var kind := String(spec.kind)
	# The art itself lives in LandmarkArt; the runtime keeps the target, the
	# wonder cooldown and the lighthouse's warm/cold state.
	var built: LandmarkArtBuilder.Parts = LandmarkArtBuilder.build(landmark, kind, accent, beacon_cold)
	landmark_water = built.water
	landmark_rotor = built.rotor
	landmark_parts = built
	beacon_lens = built.lens
	landmark_beam = built.beam
	beacon_light = built.light
	storybook_leaves = built.leaves
	if not wonder_line.is_empty():
		var target := LandmarkArtBuilder.target(kind)
		landmark_target = ZapTarget.new(target.size)
		landmark_target.position = target.at
		# 731: the moon's 6.21 m box can wrap the child at close approaches, so
		# only the Hollow moon target answers a zap from inside its shape.
		landmark_target.inside_reachable = kind == "moon"
		landmark.add_child(landmark_target)
		landmark_target.zapped.connect(_landmark_wonder)
		RenderStyle.blob_shadow(landmark, 2.45, 0.20)
	if is_instance_valid(beacon_lens):
		_refresh_beacon()


func _landmark_wonder() -> void:
	if wonder_line.is_empty() or wonder_cooldown > 0.0:
		return
	wonder_cooldown = 8.0
	narrated.emit(wonder_line)


func _refresh_beacon() -> void:
	if not is_instance_valid(beacon_lens):
		return
	beacon_active = is_instance_valid(regional_ending) and not regional_ending.selected.is_empty()
	beacon_lens.material_override = beacon_warm if beacon_active else beacon_cold
	landmark_beam.visible = beacon_active
	beacon_light.visible = beacon_active


func _tick_landmark(delta: float, reduced_motion: bool) -> void:
	wonder_cooldown = maxf(0.0, wonder_cooldown - delta)
	if not is_instance_valid(landmark):
		return
	# Loose leaves breathe rather than turn: at the book's scale a whole page
	# flip reads as a glitch, but a few centimetres of travel reads as wind.
	for i in storybook_leaves.size():
		var leaf := storybook_leaves[i]
		if is_instance_valid(leaf):
			leaf.rotation.z = float(leaf.get_meta("rest_z", 0.0)) + (0.0 if reduced_motion else sin(time * 1.15 + i * 1.7) * 0.035)
	# The art module owns wind-part motion so the runtime has no spire branch.
	LandmarkArtBuilder.tick_wind(landmark_parts, time, reduced_motion)
	if beacon_active:
		var angle := 1.25 if reduced_motion else 1.25 + time * 0.29
		landmark_beam.rotation = Vector3(0, angle, 0)
		landmark_beam.rotate_object_local(Vector3.RIGHT, PI * 0.5)
		landmark_beam.position = Vector3(0, 5.395, 0) + Vector3(sin(angle), 0, cos(angle)) * 4.9
	if is_instance_valid(landmark_rotor):
		# The mill only turns once its counting wheel is repaired; reduced motion
		# holds the current angle instead of snapping it back.
		if is_instance_valid(quest) and quest.complete:
			if not reduced_motion:
				landmark_rotor.rotation.z = fposmod(landmark_rotor.rotation.z + delta * 0.55, TAU)
		else:
			landmark_rotor.rotation.z = float(landmark_rotor.get_meta("rest_z", 0.0))
	if is_instance_valid(landmark_water):
		landmark_water.visible = is_instance_valid(quest) and quest.complete


func _add_return_lantern() -> void:
	if id == "meadow" or not checkpoint.ended or checkpoint.return_lights.has(id):
		return
	var at := AdventureContent.vec(definition.get("lantern_at", definition.center))
	at.y = _ground_at(at.x, at.z)
	return_lantern = Node3D.new()
	return_lantern.position = at
	add_child(return_lantern)
	var wood := Scenery.material(Color("#5a3d2d"))
	var glow := Scenery.material(Color("#ffd27a"), 1.7)
	Scenery.column(return_lantern, 0.12, 2.2, Vector3(0, 1.1, 0), wood, 8)
	Scenery.box(return_lantern, Vector3(0.55, 0.62, 0.55), Vector3(0, 2.25, 0), glow)
	Scenery.box(return_lantern, Vector3(0.72, 0.10, 0.72), Vector3(0, 2.58, 0), wood)
	_solid(return_lantern, _cylinder(0.32, 2.35), Vector3(0, 1.18, 0))
	return_target = ZapTarget.new(Vector3(1.7, 2.4, 1.7))
	return_lantern.add_child(return_target)
	return_target.position = Vector3(0, 2.25, 0)
	return_target.zapped.connect(_light_return_lantern)
	var light := OmniLight3D.new()
	light.light_color = Color("#ffd27a")
	light.light_energy = 0.9
	light.omni_range = 4.5
	light.position = Vector3(0, 2.2, 0)
	return_lantern.add_child(light)


func _tick_return_lantern(delta: float, explorer: Explorer) -> void:
	if not is_instance_valid(return_lantern):
		return
	return_lantern.rotation.y += delta * 0.35
	if explorer.position.distance_to(return_lantern.position) < 8.0 and not return_lantern.get_meta("told", false):
		return_lantern.set_meta("told", true)
		narrated.emit(["story-lantern", "A return lantern! Light it, and the hollow will remember your kindness."])


func _light_return_lantern() -> void:
	if not is_instance_valid(return_lantern):
		return
	checkpoint.return_lights[id] = true
	checkpoint.write()
	# The lighting beat has its own clip. Reusing the before-you-light line here
	# made the caption and the audio disagree on the one line the child hears
	# after the lantern wakes.
	narrated.emit(["story-lantern-progress", "Another lantern is shining! The hollow is getting brighter."])
	return_lantern.queue_free()
	return_lantern = null
	if is_instance_valid(honey):
		honey.cheer(1.5)
	lantern_lit.emit(id)


func _cylinder(radius: float, height: float) -> CylinderShape3D:
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	return shape


func _box(size: Vector3) -> BoxShape3D:
	var shape := BoxShape3D.new()
	shape.size = size
	return shape
func nearest_lesson(at: Vector3) -> LessonStation:
	var closest: LessonStation
	var distance := 10.5
	for lesson in lessons:
		var gap := at.distance_to(lesson.position)
		if gap < distance:
			distance = gap
			closest = lesson
	return closest


func next_lesson(at: Vector3) -> LessonStation:
	var closest: LessonStation
	var distance := INF
	for lesson in lessons:
		if lesson.solved or int(lesson.definition.get("reward", 6)) != 6:
			continue
		var gap := at.distance_squared_to(lesson.position)
		if gap < distance:
			distance = gap
			closest = lesson
	return closest


func update_berry() -> bool:
	if id not in catalog.star_order or checkpoint.stars.has(id):
		return false
	var adventure_route := checkpoint.adventure_berry_ready(id)
	if is_instance_valid(berry):
		# A lesson berry may already be waiting when the regional ending happens.
		# Move that same reward so the new spoken directions and trail agree.
		if adventure_route and not bool(berry.get_meta("adventure_route", false)):
			_place_berry(true)
		return false
	if not adventure_route and not checkpoint.berry_requirements_met(id):
		return false
	berry = Node3D.new()
	add_child(berry)
	_place_berry(adventure_route)
	var rose := Scenery.material(Color("#ff5e9c"), 0.68)
	var leaf := Scenery.material(Color("#b6fa8a"), 0.28)
	var gem := Scenery.orb(berry, 0.55, Vector3.ZERO, rose)
	gem.scale = Vector3(1.0, 1.24, 1.0)
	for i in 5:
		var petal := Scenery.orb(berry, 0.19, Vector3(sin(i * TAU / 5), 0, cos(i * TAU / 5)) * 0.32 + Vector3.UP * 0.49, leaf)
		petal.scale.y = 0.44
	var beam := Scenery.material(Color("#ffaad0"), 0.53)
	beam.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beam.albedo_color.a = 0.19
	var beam_mesh := Scenery.column(berry, 0.32, 15, Vector3(0, 6, 0), beam)
	beam_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Scenery.ring(berry, 0.95, 0.046, Vector3(0, -0.26, 0), rose)
	# 526: the same cue the other Starberries carry: a dark-tinted ring on the
	# ground under the berry and a three-orb wisp around it, plus a zap target so
	# a click on the berry takes it. Proximity pickup (2.3 m) stays as before.
	var cue := Node3D.new()
	cue.name = "BerryCue"
	cue.position = Vector3(0, -1.32, 0)
	berry.add_child(cue)
	var cue_rose := Color("#ff5e9c")
	var cue_ring := Scenery.ring(cue, 0.84, 0.06, Vector3(0, 0.07, 0), Scenery.material(cue_rose.darkened(0.40), 0.9))
	cue_ring.rotation.x = PI * 0.5
	cue_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for spec in [[0.15, 1.24, 0.50], [0.30, 1.62, 0.42], [0.13, 2.04, 0.46]]:
		var cue_orb := Scenery.orb(cue, float(spec[0]), Vector3(0, float(spec[1]), 0), Scenery.material(cue_rose.darkened(float(spec[2])), 0.9))
		cue_orb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var surface := cue_orb.material_override as StandardMaterial3D
		if surface != null:
			surface.no_depth_test = false
	var zap := ZapTarget.new(Vector3(1.7, 2.6, 1.7))
	berry.add_child(zap)
	zap.zapped.connect(_collect_berry)
	return true


## 526: one pickup path for the Starberry, whether the child walks into it or
## clicks it. Safe to call twice in a frame: the second call sees no berry.
func _collect_berry() -> void:
	if not is_instance_valid(berry):
		return
	berry.queue_free()
	berry = null
	if is_instance_valid(honey):
		honey.cheer()
	berry_collected.emit()


func _place_berry(adventure_route: bool) -> void:
	var at := AdventureContent.vec(definition.center)
	if adventure_route:
		at = AdventureContent.vec(catalog.quests[id].berry_unlock.at)
		at.y = _ground_at(at.x, at.z)
	berry.position = at + Vector3.UP * 1.25
	berry.set_meta("hover_y", berry.position.y)
	berry.set_meta("adventure_route", adventure_route)


## The hoop the Meadow's beacon sends through its gate waits on the Grove side of
## the arch the child arrives through, so following it lands them where it is.
## Built at boot and hidden, so the mesh and its material are warm before the
## child can see them; the flag only turns the light on.
## Turns the two toys off for a control frame in the cost probe.
func set_move_toys_visible(on: bool) -> void:
	for pad in bounce_pads:
		pad.visible = on
	if is_instance_valid(wind):
		wind.visible = on
	if is_instance_valid(wind_perch):
		wind_perch.visible = on


func set_falls_dress_visible(on: bool) -> void:
	if is_instance_valid(falls_dress):
		falls_dress.visible = on


func set_peaks_dress_visible(on: bool) -> void:
	if is_instance_valid(peaks_dress):
		peaks_dress.visible = on


func set_perch_dress_visible(on: bool) -> void:
	if is_instance_valid(perch_dress):
		perch_dress.visible = on


func set_words_dress_visible(on: bool) -> void:
	if is_instance_valid(words_dress):
		words_dress.visible = on


func _add_ledge() -> void:
	var at := Vector3(4.2, 0.0, 24.0)
	var ground := _ground_at(at.x, at.z)
	ledge = load("res://world/ledge_shelf.gd").new()
	ledge.name = "LedgeShelf"
	add_child(ledge)
	# The shelf takes the Falls' own band stone (185), not the generic grey: warm
	# sand-brown rock with a pale lip and the zone's moss. Nothing about the
	# body changes, so the pull-up, the lip line and the walk on top stay as 163
	# and 169 measured them.
	var edge := AdventureContent.color(int(definition.palette.get("edge", 0xE4CF98)))
	var trunk := AdventureContent.color(int(definition.palette.get("trunk", 0x7D6A58)))
	ledge.setup(at, ground, 2.9, [
		edge.lerp(trunk, 0.78).darkened(0.12),
		edge.lerp(trunk, 0.42),
		edge.lerp(trunk, 0.10).lightened(0.12),
		AdventureContent.color(int(definition.palette.get("grassA", 0x7FA96E))).darkened(0.30),
		edge.lightened(0.10),
	])


## The Falls ledge beat, built beside the worn stones so the child walks into it.
## Two new ways to move, both after the opening arc and both in the Falls.
##
## The leaf pads throw her 4.8 m up from a 2.88 m jump, and the two beside the
## stone shelf at (4.2, 24) make its 3.19 m top a shortcut instead of a climb.
## Both stand off the worn way in: a pad inside the trail walk would throw the
## child past the pull-up she comes there to learn (163, 166). Both stand east of
## the shelf: the south pad at (7.0, 24.0) and the north pad at (7.0, 20.2). Each
## is 2.8 m from the trail walk line (x = 4.2), so a child who walks the line in
## from either end keeps 1.78 m outside the 1.02 m trigger, and 3.1 and 5.9 m
## from the grab stand (4.2, 25.4), so she reaches it on foot. The west side is
## not open: a 1.15 m bank rises there at x = 1.1, too close for a pad's bed. A
## child who runs at the shelf from that pad is thrown 1.02 m out, crosses the
## east face about 1.4 m above the 3.19 m top, and lets go at the lip; one short
## step then puts her down on the top. The under win at easiest is a step, not the
## arc: since 165 each shelf pad solves its own push and carries it for the whole
## flight, so a child who only stands there comes down on the top. The grab stand
## on the trail is still clear of every trigger, so the pull-up still runs.
## The wind column lifts a glide, so she climbs to a stone perch that was not
## reachable before. Nothing here changes a movement constant.
func _add_move_toys() -> void:
	# Both shelf pads aim their arc at the top's centre, so a child who simply
	# stands on one comes down on the 3.19 m top. The trail pad keeps a
	# straight-up bounce and says nothing about the shelf (165).
	var shelf_top := Vector3(4.2, 0.0, 24.0)
	if is_instance_valid(ledge):
		shelf_top = Vector3(ledge.position.x, float(ledge.top), ledge.position.z)
	for spec in [
		["pad-shelf-south", Vector3(7.0, 0.0, 24.0), shelf_top],
		["pad-shelf-north", Vector3(7.0, 0.0, 20.2), shelf_top],
		["pad-trail", Vector3(9.2, 0.0, 28.4), Vector3.INF],
	]:
		var spot: Vector3 = spec[1]
		var pad = BouncePadScript.new()
		pad.name = "BouncePad_" + String(spec[0])
		add_child(pad)
		pad.build(spot, _ground_at(spot.x, spot.z), String(spec[0]), spec[2])
		bounce_pads.append(pad)
	var perch_at := Vector3(14.0, 0.0, 24.0)
	_add_wind_perch(perch_at)
	wind = WindColumnScript.new()
	wind.name = "WindColumn"
	add_child(wind)
	wind.build(Vector3(11.0, 0.0, 24.0), _ground_at(11.0, 24.0), 6.75)


## The one high place the wind reaches. It stands 6.4 m over the Falls floor on
## purpose: a jump peaks at 2.88 m, a glide sinks, and the shelf grabs are for a
## lip you can put both hands on. The column is the only way up, and the child
## sees the perch from the arrival path before she can stand on it.
func _add_wind_perch(at: Vector3) -> void:
	var ground := _ground_at(at.x, at.z)
	const HEIGHT := 6.4
	# 713: the body stone was 0.30 toward trunk and read as a white box against the
	# pale Falls sky; 0.46 matches the Falls dress stone and gives the tower a tone.
	var stone := Scenery.material(AdventureContent.color(int(definition.palette.get("edge", 0xE4D5B8))).lerp(AdventureContent.color(int(definition.palette.get("trunk", 0x7D6E58))), 0.46), 0.96)
	var pale := Scenery.material(AdventureContent.color(int(definition.palette.get("edge", 0xE4D5B8))), 0.96)
	var moss := Scenery.material(Color("#6f8f52"), 0.10)
	wind_perch = Node3D.new()
	wind_perch.name = "WindPerch"
	add_child(wind_perch)
	wind_perch.position = Vector3(at.x, ground, at.z)
	# 441 look cut: the perch was one plain 3.6 m box with a lip. It is rebuilt as
	# a dressed stone tower inside the same 3.6 m collision box and the same top:
	# a stepped plinth, corner pilasters, two string courses, a bracketed capital
	# and the landing cap. Only the collision box below is solid.
	var dark := Scenery.material(AdventureContent.color(int(definition.palette.get("edge", 0xE4D5B8))).lerp(AdventureContent.color(int(definition.palette.get("trunk", 0x7D6E58))), 0.55), 0.98)
	# 464: the stacked boxes and the corner columns shared caps at 0.00 mm
	# (plinth top vs box 2 bottom 148,996 cm2; box 2 top vs body bottom
	# 129,600 cm2; four column caps 2,217 / 1,908 cm2 each). Each upper part
	# now starts 5-10 mm inside the part below, so the buried cap is not
	# coplanar; every visible outer face and the top height stay the same.
	# 611: the 503 scan still found the body face cutting the two 3.84 m band
	# boxes (8 crossings each, 14.40 m), the cornice (4 crossings, 13.89 m),
	# the capitals and the pale slab, and the column caps on the body top and
	# bottom planes. Height stack now, bottom to top, with 5 mm air between
	# every part that used to cut another:
	#   plinth 0..0.55 | base 0.545..1.000 | body 0.995..5.525 (3.6 sq)
	#   pilasters 1.020..5.500 (buried in the body corners, 25 mm under the
	#     body top so the two top caps are never coplanar)
	#   bands 2.47..2.73 and 4.57..4.83 (four face strips each, inner face
	#     at 1.82, 20 mm off the body face and 40 mm off each pilaster)
	#   capitals 5.532..5.872 | cornice 5.877..6.217 (3.98 sq)
	#   pale slab 6.222..6.400 (3.90 sq) | moss 6.405..6.435 (3.2 sq)
	#   landing disc 6.442..6.474 (PerchDress, unchanged)
	# Collision box and `top` are unchanged: 3.6 x 6.4 x 3.6, top ground+6.4.
	Scenery.box(wind_perch, Vector3(4.1, 0.55, 4.1), Vector3(0, 0.275, 0), dark)
	Scenery.box(wind_perch, Vector3(3.86, 0.455, 3.86), Vector3(0, 0.7725, 0), stone)
	Scenery.box(wind_perch, Vector3(3.6, 4.53, 3.6), Vector3(0, 3.26, 0), stone)
	for cx in [-1.60, 1.60]:
		for cz in [-1.60, 1.60]:
			Scenery.column(wind_perch, 0.28, 4.48, Vector3(cx, 3.26, cz), pale, 8)
			Scenery.box(wind_perch, Vector3(0.70, 0.34, 0.70), Vector3(cx, 5.702, cz), dark)
	for band_y in [2.6, 4.7]:
		for side in [-1.0, 1.0]:
			Scenery.box(wind_perch, Vector3(2.56, 0.26, 0.10), Vector3(0, band_y, side * 1.87), pale)
			Scenery.box(wind_perch, Vector3(0.10, 0.26, 2.56), Vector3(side * 1.87, band_y, 0), pale)
	Scenery.box(wind_perch, Vector3(3.98, 0.34, 3.98), Vector3(0, 6.047, 0), dark)
	Scenery.box(wind_perch, Vector3(3.90, 0.178, 3.90), Vector3(0, 6.311, 0), pale)
	Scenery.box(wind_perch, Vector3(3.2, 0.03, 3.2), Vector3(0, 6.42, 0), moss)
	var body := StaticBody3D.new()
	body.name = "WindPerchBody"
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(3.6, HEIGHT, 3.6)
	shape.shape = box
	shape.position = Vector3(0, HEIGHT * 0.5, 0)
	body.add_child(shape)
	wind_perch.add_child(body)
	wind_perch.set_meta("top", ground + HEIGHT)


## The Falls ranks last on structure because every surface in the frame is the
## same flat field. Tone cannot fix that; an edge can. One broken stone lip runs
## along the left of the arrival path with three mill-stone posts standing in it,
## built as a single MultiMesh: one draw call, no collider, and coloured from the
## zone's own `edge` palette entry so it belongs to the place.
func _add_falls_edge() -> void:
	var stone_color := AdventureContent.color(int(definition.palette.get("edge", 0xE4D5B8))).lerp(AdventureContent.color(int(definition.palette.get("trunk", 0x7D6E58))), 0.28)
	var stone := Scenery.material(stone_color, 0.96)
	var box := BoxMesh.new()
	box.size = Vector3(1.0, 1.0, 0.62)
	box.material = stone
	var rng := RandomNumberGenerator.new()
	rng.seed = 0x1531
	var pieces: Array[Transform3D] = []
	var x := -4.4
	while x > -14.0:
		var z := 24.0 + rng.randf_range(-0.7, 0.7)
		var ground := _ground_at(x, z)
		var tall := rng.randf_range(0.42, 0.78)
		var basis := Basis(Vector3.UP, rng.randf_range(-0.14, 0.14)).scaled(Vector3(rng.randf_range(1.6, 2.4), tall, rng.randf_range(0.9, 1.3)))
		pieces.append(Transform3D(basis, Vector3(x, ground + tall * 0.5 - 0.14, z)))
		x -= rng.randf_range(1.2, 1.9)
	for post: float in [-4.7, -7.3, -10.4]:
		var post_ground := _ground_at(post, 23.6)
		var stand := Basis(Vector3.UP, rng.randf_range(-0.20, 0.20)).scaled(Vector3(0.42, 1.15, 0.42))
		pieces.append(Transform3D(stand, Vector3(post, post_ground + 0.50, 23.6)))
	var mesh := MultiMesh.new()
	mesh.transform_format = MultiMesh.TRANSFORM_3D
	mesh.mesh = box
	mesh.instance_count = pieces.size()
	for i in pieces.size():
		mesh.set_instance_transform(i, pieces[i])
	var group := MultiMeshInstance3D.new()
	group.name = "FallsEdge"
	group.multimesh = mesh
	add_child(group)


## The falls middle was one flat green sheet. A low stone bank on the left and a
## short flight of worn steps on the path give it a route: the child lands, sees
## the steps climb toward the mill door, and the bank frames the way. Two
## MultiMeshes and one collider set, so the middle costs two draw calls.
func _add_falls_middle() -> void:
	var stone_color := AdventureContent.color(int(definition.palette.get("edge", 0xE4D5B8))).lerp(AdventureContent.color(int(definition.palette.get("trunk", 0x7D6E58))), 0.34)
	var stone := Scenery.material(stone_color, 0.96)
	# 1. The bank: a grass-topped low ridge, with the pond rim's rock kept only at
	#    its base. Two rows of rock read as a second stone lip next to the 154
	#    one; a green ridge reads as ground that rises, and the stone foot ties it
	#    to the shore kit.
	var rng := RandomNumberGenerator.new()
	rng.seed = 0x1561
	var grass := Scenery.material(AdventureContent.color(int(definition.palette.get("grassA", 0x7FA96E))).darkened(0.16), 0.99)
	var ridge_mesh := BoxMesh.new()
	ridge_mesh.size = Vector3(2.6, 1.0, 2.0)
	ridge_mesh.material = grass
	var ridge := MultiMesh.new()
	ridge.transform_format = MultiMesh.TRANSFORM_3D
	ridge.mesh = ridge_mesh
	var ridge_spots: Array[Transform3D] = []
	var x := -3.2
	while x > -13.8:
		for row in 2:
			var z := 25.7 + float(row) * 1.1 + rng.randf_range(-0.2, 0.2)
			var ground := _ground_at(x, z)
			var height := (0.26 if row == 0 else 0.38) + rng.randf_range(-0.04, 0.05)
			var basis := Basis(Vector3.UP, rng.randf_range(-0.10, 0.10))
			basis = basis.scaled(Vector3(1.0, height, rng.randf_range(0.85, 1.15)))
			ridge_spots.append(Transform3D(basis, Vector3(x + rng.randf_range(-0.2, 0.2), ground + height * 0.5 - 0.08, z)))
		x -= rng.randf_range(1.9, 2.4)
	ridge.instance_count = ridge_spots.size()
	for i in ridge_spots.size():
		ridge.set_instance_transform(i, ridge_spots[i])
	var ridge_node := MultiMeshInstance3D.new()
	ridge_node.name = "FallsRidge"
	ridge_node.multimesh = ridge
	add_child(ridge_node)
	# The stone foot: one row of the pond rim's rock along the near side.
	var rock := _rock_mesh()
	if rock != null:
		var foot := MultiMesh.new()
		foot.transform_format = MultiMesh.TRANSFORM_3D
		foot.mesh = rock
		var foot_spots: Array[Transform3D] = []
		x = -3.2
		while x > -13.8:
			var z := 27.2 + rng.randf_range(-0.2, 0.2)
			var ground := _ground_at(x, z)
			var size := rng.randf_range(0.46, 0.62)
			var basis := Basis(Vector3.UP, rng.randf_range(-0.5, 0.5))
			basis = basis.scaled(Vector3(size, size * 0.7, size))
			foot_spots.append(Transform3D(basis, Vector3(x + rng.randf_range(-0.15, 0.15), ground + 0.10, z)))
			x -= rng.randf_range(0.9, 1.3)
		foot.instance_count = foot_spots.size()
		for i in foot_spots.size():
			foot.set_instance_transform(i, foot_spots[i])
		var foot_node := MultiMeshInstance3D.new()
		foot_node.name = "FallsRidgeFoot"
		foot_node.multimesh = foot
		foot_node.material_override = stone
		add_child(foot_node)
	# 2. The steps: six worn slabs climbing toward the mill door, each 0.11 m
	#    higher than the last, with one collider box each so the child walks up.
	var slab := BoxMesh.new()
	slab.size = Vector3(2.2, 0.20, 0.94)
	slab.material = stone
	var steps := MultiMesh.new()
	steps.transform_format = MultiMesh.TRANSFORM_3D
	steps.mesh = slab
	var count := 6
	steps.instance_count = count
	var body := StaticBody3D.new()
	body.name = "FallsSteps"
	body.collision_layer = 1
	body.collision_mask = 0
	add_child(body)
	var foot_z := 26.6 + 0.47
	var head_z := 26.6 - float(count - 1) * 0.88 - 0.47
	var foot_y := _ground_at(0.0, foot_z) + 0.02
	var head_y := _ground_at(0.0, 26.6 - float(count - 1) * 0.88) + 0.12 + float(count - 1) * 0.20
	for i in count:
		var z := 26.6 - float(i) * 0.88
		var ground := _ground_at(0.0, z)
		var top := ground + 0.12 + float(i) * 0.20
		var yaw := 0.03 * float(i % 3 - 1)
		steps.set_instance_transform(i, Transform3D(Basis(Vector3.UP, yaw), Vector3(0.0, top - 0.10, z)))
	# One ramp carries the child up the flight. Six separate boxes stopped the
	# body dead at the first 0.20 m face: a walk probe stalled there for nine
	# seconds. The ramp follows the step tops, so the feet ride the flight.
	var run := foot_z - head_z
	var rise := head_y - foot_y
	var ramp := BoxShape3D.new()
	ramp.size = Vector3(2.2, 0.18, sqrt(run * run + rise * rise))
	var ramp_shape := CollisionShape3D.new()
	ramp_shape.shape = ramp
	ramp_shape.position = Vector3(0.0, (foot_y + head_y) * 0.5 - 0.09, (foot_z + head_z) * 0.5)
	ramp_shape.rotation.x = atan2(rise, run)
	body.add_child(ramp_shape)
	# A flat landing at the head of the flight, so the child steps off the ramp
	# onto level ground instead of walking off its end and dropping.
	var landing := BoxShape3D.new()
	landing.size = Vector3(2.2, 0.18, 2.2)
	var landing_shape := CollisionShape3D.new()
	landing_shape.shape = landing
	landing_shape.position = Vector3(0.0, head_y - 0.09, head_z - 1.1)
	body.add_child(landing_shape)
	var step_node := MultiMeshInstance3D.new()
	step_node.name = "FallsStepsMesh"
	step_node.multimesh = steps
	add_child(step_node)


## The Falls middle was still one broad green sheet at 4 m, the distance the
## default chase camera stands behind her. The ridge and the steps gave the zone
## a route; this gives it ground a child can name: drifts of tall grass, three
## sizes of stone, low flower drifts and a pebble kerb on the worn way, plus a
## marked ring at the wind column's foot, so the column stands in a place and
## not in empty grass.
##
## Shape at 4 m, not fine detail: a clump is 0.3-0.7 m tall and about 1 m across,
## a boulder 0.5-1.4 m, a bloom 0.4-0.6 m across, so they hold a
## silhouette from the chase camera. Seven MultiMeshes, one draw call each, and
## no collider at all: nothing here can stop the walk in to the shelf. Stones take
## the zone's own `edge` and `trunk` entries, blooms the Meadow's cream and gold,
## and the grass keeps the Meadow's tint, so the light and the palette of the
## island are unchanged.
func _add_falls_dress() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 0x1651
	var edge := AdventureContent.color(int(definition.palette.get("edge", 0xE4CF98)))
	var trunk := AdventureContent.color(int(definition.palette.get("trunk", 0x7D6A58)))
	var stone := Scenery.material(edge.lerp(trunk, 0.46), 0.20)
	var pale := Scenery.material(edge.lerp(trunk, 0.12), 0.10)
	falls_dress = Node3D.new()
	falls_dress.name = "FallsDress"
	add_child(falls_dress)
	# The cleared places that are not pads: the shelf, the wind foot, the perch
	# and the worn steps. Nothing is planted in them.
	var keep := [[4.2, 24.0, 2.5], [14.0, 24.0, 2.8], [11.0, 24.0, 2.5]]
	# Each pad's bed is read off the live pad, never typed in. The merge in 168
	# moved `pad-shelf-north` from (4.2, 21.65) to (7.0, 20.2) and left a 1.25 m
	# boulder standing on its bed, because this list still cleared the old spot.
	# A bed belongs to its pad, so it moves when the pad moves (163, 166, 169).
	# `reach` is the piece's own half width: a stone whose centre sits just outside
	# the bed still leans its shoulder into it, and the child needs all of it clear.
	const BED_RADIUS := 1.6
	var beds: Array[Vector2] = []
	for pad in bounce_pads:
		beds.append(Vector2(pad.position.x, pad.position.z))
	var free_spot := func(x: float, z: float, reach: float) -> bool:
		for bed: Vector2 in beds:
			if Vector2(x, z).distance_to(bed) - reach < BED_RADIUS:
				return false
		for spot: Array in keep:
			if Vector2(x - float(spot[0]), z - float(spot[1])).length() < float(spot[2]):
				return false
		if x > -1.3 and x < 1.3 and z > 21.4 and z < 27.8:
			return false
		return true
	# 1. Grass in drifts, not a sprinkle: a child reads a pale tufted patch as a
	#    place, and the same tufts spread thin read as noise.
	var clump_material := StandardMaterial3D.new()
	clump_material.albedo_color = Color.WHITE
	clump_material.vertex_color_use_as_albedo = true
	clump_material.roughness = 1.0
	var clumps: Array[Transform3D] = []
	var clump_colors: Array[Color] = []
	# 713: the two drifts that sat on the lane below the landing moved to the
	# west and east flanks, so the way in from the arrival is open ground.
	for drift: Array in [
		[-6.2, 29.6, 2.0, 22], [-6.8, 26.4, 2.2, 26], [-3.0, 23.2, 1.8, 17],
		[-9.6, 21.6, 2.2, 29], [12.2, 17.2, 1.9, 22], [2.9, 29.8, 2.2, 25],
		[7.6, 29.6, 2.0, 19], [8.4, 21.0, 2.2, 22], [12.6, 28.9, 2.4, 24],
		[16.4, 25.8, 2.0, 17],
	]:
		var centre := Vector2(float(drift[0]), float(drift[1]))
		var radius: float = float(drift[2])
		for i in int(drift[3]):
			var x: float = centre.x + rng.randf_range(-radius, radius)
			var z: float = centre.y + rng.randf_range(-radius, radius)
			var size := rng.randf_range(1.3, 2.0)
			# The furthest blade tip is 0.282 m out at scale 1, times the 1.15 across.
			if not free_spot.call(x, z, size * 0.34):
				continue
			var height := _dress_ground(x, z)
			# Wide as well as tall: a blade is 2-4 cm across, so a narrow clump
			# disappears at 4 m however tall it is. The fan keeps a silhouette.
			var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(size * 1.15, size * rng.randf_range(0.85, 1.15), size * 1.15))
			clumps.append(Transform3D(basis, Vector3(x, height + 0.005, z)))
			# The clump mesh is authored green with pale tips. The instance tint is
			# the Meadow's own: bright green with the blue pulled down, so a tuft
			# shows its pale tips instead of turning into a dark weed.
			clump_colors.append(Color(rng.randf_range(0.70, 0.88), rng.randf_range(0.84, 1.0), rng.randf_range(0.52, 0.70)))
	_dress_multimesh("FallsDressGrass", Scenery.grass_clump_mesh(rng), clumps, clump_material, clump_colors, false)
	# 1b. Leafy clumps: a low-poly blob in the zone's leaf colour, so a drift is a
	#     solid shape from the chase camera and not only pale blades. Seven
	#     segments a sphere, one draw, no collider.
	var bush_spots: Array[Transform3D] = []
	# 713: three bushes moved off the lane and off the props they overlapped:
	# (-4.6, 30.2) sat inside the frame shrub at (-4.4, 29.4); (-6.0, 28.4)
	# overlapped the boulder at (-6.4, 27.6); (2.8, 18.6) overlapped the boulder
	# at (1.6, 18.6). Same count, five bushes.
	for bush: Array in [
		[-8.8, 27.4, 1.05], [-11.4, 25.6, 0.92], [-3.2, 22.0, 1.10],
		[6.4, 17.0, 1.00], [9.9, 18.9, 1.12],
		# 611: the bush at (16.6, 26.6) stood against the perch beacon's foot
		# and hid the pole from the middle; the beacon now stands clear.
	]:
		var bx: float = float(bush[0])
		var bz: float = float(bush[1])
		var bush_size: float = float(bush[2])
		# The blob is a 0.5 m sphere at scale 1.
		if not free_spot.call(bx, bz, bush_size * 0.5):
			continue
		var bush_basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(bush_size, bush_size * rng.randf_range(0.62, 0.78), bush_size))
		bush_spots.append(Transform3D(bush_basis, Vector3(bx, _dress_ground(bx, bz) + bush_size * 0.34, bz)))
	if not bush_spots.is_empty():
		var bush_mesh := SphereMesh.new()
		bush_mesh.radius = 0.5
		bush_mesh.height = 1.0
		bush_mesh.radial_segments = 7
		bush_mesh.rings = 4
		var bush_material := Scenery.material(AdventureContent.color(int(definition.palette.get("grassA", 0x7FA96E))).darkened(0.22).lerp(AdventureContent.color(int(definition.palette.get("leaf", 0x49C9AE))), 0.12), 0.0)
		_dress_multimesh("FallsDressBushes", bush_mesh, bush_spots, bush_material, [], false)
	# 2. Stone, two sizes: boulders with a rounded silhouette at the edges of the
	#    middle, and the kerb of set stones along the worn way and the bank foot.
	var boulders: Array[Transform3D] = []
	# 713: the 0.62 m lane-mouth boulder at (-2.9, 31.2) moved to the west flank
	# at (-12.8, 31.0), off the arrival path and off the path apron.
	for rock_spot: Array in [
		[-6.4, 27.6, 0.85], [-8.2, 23.2, 0.95], [-12.8, 31.0, 0.62], [1.6, 18.6, 0.78],
		[-5.4, 20.2, 0.90], [13.4, 18.4, 0.80], [-9.8, 30.2, 1.00],
		# 611: the 1.30 m boulder at (13.8, 20.8) sat in the open south apron
		# of the perch and read as a second lump beside the tower foot; gone.
	]:
		var x: float = float(rock_spot[0])
		var z: float = float(rock_spot[1])
		var size: float = float(rock_spot[2])
		# The boulder's own ring is about 1.05 m out at scale 1.
		if not free_spot.call(x, z, size * 1.1):
			continue
		var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(size, size * rng.randf_range(0.85, 1.1), size))
		boulders.append(Transform3D(basis, Vector3(x, _dress_ground(x, z) - 0.10, z)))
	if not boulders.is_empty():
		_dress_multimesh("FallsDressBoulders", Scenery.boulder_mesh(rng), boulders, stone, [], false)
	# The kerb is gone (366). The pale cube kerb was the same edge-block family
	# the Grove, Words and Peaks used; this loop is kept for its RNG draws only,
	# so every later dress piece (flowers, ring, posts, apron, pool, shrubs)
	# keeps the exact place and tint it had before.
	var kerb_stones: Array[Transform3D] = []
	for side: float in [-1.0, 1.0]:
		var kerb_z := 26.2
		while kerb_z < 31.2:
			var kerb_x: float = 4.2 + side * 1.5 + rng.randf_range(-0.10, 0.10)
			if free_spot.call(kerb_x, kerb_z, 0.25):
				var kerb_size := rng.randf_range(0.24, 0.36)
				var kerb_basis := Basis(Vector3.UP, rng.randf_range(-0.25, 0.25))
				kerb_basis = kerb_basis.scaled(Vector3(kerb_size, kerb_size * rng.randf_range(0.72, 1.0), kerb_size * 0.9))
				kerb_stones.append(Transform3D(kerb_basis, Vector3(kerb_x, _dress_ground(kerb_x, kerb_z) + 0.06, kerb_z)))
			kerb_z += rng.randf_range(0.60, 0.72)
	var bank_x := -3.4
	while bank_x > -10.0:
		var bank_z := 27.4 + rng.randf_range(-0.18, 0.18)
		if free_spot.call(bank_x, bank_z, 0.4):
			var bank_size := rng.randf_range(0.36, 0.56)
			var bank_basis := Basis(Vector3.UP, rng.randf_range(-0.5, 0.5))
			bank_basis = bank_basis.scaled(Vector3(bank_size, bank_size * rng.randf_range(0.65, 0.95), bank_size * 0.9))
			kerb_stones.append(Transform3D(bank_basis, Vector3(bank_x, _dress_ground(bank_x, bank_z) + 0.05, bank_z)))
		bank_x -= rng.randf_range(0.8, 1.1)
	# 366: FallsDressKerb is no longer built; kerb_stones stays for its count only.
	# 3. Flowers in five drifts, from the zone's own sky and mint entries, so the
	#    Falls blooms without borrowing another zone's colours.
	var flowers: Array[Transform3D] = []
	var flower_colors: Array[Color] = []
	# Warm blooms, not the zone's sky blue: a pale blue star at ground level read
	# as a thistle and made the field busy. Cream and gold are the same two
	# colours the Meadow's own flowers carry, so the island still looks like one
	# world, and four tight drifts read as four places rather than a sprinkle.
	var cream := edge.lightened(0.24)
	var gold := Color("#efd27a")
	for drift: Array in [
		[-6.0, 29.2, 1.2, 6, cream], [2.0, 19.8, 1.2, 5, gold],
		[8.6, 21.2, 1.2, 5, cream], [-4.4, 22.0, 1.1, 4, gold],
	]:
		var bloom_centre := Vector2(float(drift[0]), float(drift[1]))
		var bloom_radius: float = float(drift[2])
		var tint: Color = drift[4]
		for i in int(drift[3]):
			var bx: float = bloom_centre.x + rng.randf_range(-bloom_radius, bloom_radius)
			var bz: float = bloom_centre.y + rng.randf_range(-bloom_radius, bloom_radius)
			var bloom_size := rng.randf_range(1.9, 2.7)
			if not free_spot.call(bx, bz, bloom_size * 0.15):
				continue
			var bloom_basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(bloom_size, bloom_size, bloom_size))
			flowers.append(Transform3D(bloom_basis, Vector3(bx, _dress_ground(bx, bz) + 0.01, bz)))
			flower_colors.append(tint.lerp(Color.WHITE, rng.randf_range(0.20, 0.45)))
	if not flowers.is_empty():
		_dress_multimesh("FallsDressFlowers", Scenery.flower_clump_mesh(), flowers, clump_material, flower_colors, false)
	# 4. The wind column's foot. The column already carries a pale ring 1.55 m
	#    out; this lays a kerb of flag stones at 2.05 m and seven small standing
	#    stones outside it on the side the child walks in from, so the base reads
	#    as a made place with a centre, not as a patch of grass that happens to
	#    move air. The perch's own stone foot is left bare.
	var flags: Array[Transform3D] = []
	var flag_count := 10
	for i in flag_count:
		var angle := TAU * float(i) / float(flag_count)
		var x: float = 11.0 + cos(angle) * 2.05
		var z: float = 24.0 + sin(angle) * 2.05
		if x > 12.15 and z > 22.1 and z < 25.9:
			continue
		var ground := _dress_ground(x, z)
		var basis := Basis(Vector3.UP, angle + PI * 0.5 + rng.randf_range(-0.10, 0.10))
		basis = basis.scaled(Vector3(rng.randf_range(0.9, 1.05), 1.0, rng.randf_range(0.85, 1.0)))
		flags.append(Transform3D(basis, Vector3(x, ground + 0.02, z)))
	var flag_mesh := BoxMesh.new()
	flag_mesh.size = Vector3(0.62, 0.06, 0.46)
	flag_mesh.material = pale
	if not flags.is_empty():
		_dress_multimesh("FallsWindRing", flag_mesh, flags, pale, [])
	var posts: Array[Transform3D] = []
	# Up to seven stones on the west arc only: that frames the ring on the far side
	# and leaves the way in from the worn path open. The ones whose spot is inside
	# a pad's cleared bed or the perch's foot are skipped, so four stand.
	for step in 4:
		var angle := PI * 0.55 + PI * 0.90 * float(step) / 3.0
		var x: float = 11.0 + cos(angle) * 2.85
		var z: float = 24.0 + sin(angle) * 2.85
		if not free_spot.call(x, z, 0.25):
			continue
		var tall := rng.randf_range(0.34, 0.62)
		var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(rng.randf_range(0.26, 0.34), tall, rng.randf_range(0.26, 0.34)))
		posts.append(Transform3D(basis, Vector3(x, _dress_ground(x, z) + tall * 0.5 - 0.10, z)))
	if not posts.is_empty():
		var post_mesh := BoxMesh.new()
		post_mesh.size = Vector3(1.0, 1.0, 1.0)
		_dress_multimesh("FallsWindPosts", post_mesh, posts, stone, [])
	# 5. The path mouth. The measure is a 32x18 grid of points over the whole
	#    frame, and a whole dress of knee-high tufts covers 7 of its 576 points,
	#    so small ground cannot move it. What the child and the grid both see in
	#    the near field is one broad mid-green band with a brown line through it.
	#    A worn flag apron where the worn way meets the open middle gives that
	#    band a hard edge and the stone kit a place on the ground: pale stone on
	#    green, 3-6 m from her, either side of the path. One batch, one draw, no
	#    collider, and it stays out of the path line so the walk in is unchanged.
	var apron: Array[Transform3D] = []
	var apron_colors: Array[Color] = []
	var pale_tone := edge.lerp(trunk, 0.12)
	for side: float in [-1.0, 1.0]:
		var row_z := 26.9
		while row_z < 31.9:
			var row_x := 1.62 + rng.randf_range(-0.08, 0.08)
			while row_x < 3.00:
				var ax: float = side * row_x
				if free_spot.call(ax, row_z, 0.55):
					var slab_basis := Basis(Vector3.UP, rng.randf_range(-0.16, 0.16))
					slab_basis = slab_basis.scaled(Vector3(rng.randf_range(0.62, 0.86), 0.07, rng.randf_range(0.46, 0.62)))
					apron.append(Transform3D(slab_basis, Vector3(ax, _dress_ground(ax, row_z) + 0.015, row_z)))
					apron_colors.append(pale_tone.lerp(Color.WHITE, rng.randf_range(0.0, 0.22)))
				row_x += 0.78
			row_z += 0.92
	if not apron.is_empty():
		var apron_mesh := BoxMesh.new()
		apron_mesh.size = Vector3(1.0, 1.0, 1.0)
		var apron_material := StandardMaterial3D.new()
		apron_material.albedo_color = Color.WHITE
		apron_material.vertex_color_use_as_albedo = true
		apron_material.roughness = 0.90
		_dress_multimesh("FallsPathApron", apron_mesh, apron, apron_material, apron_colors, false)
		# 5b. The apron's body. Until 184 the paving was drawn and nothing else,
		#     so the child stood on the terrain under it or fell through the gap
		#     at its edge. One StaticBody3D, one box per slab, sized and turned
		#     from the same transform the mesh uses, so the feet meet the stone the
		#     eye sees. Static, so it adds no frame work, and it is 5 cm above the
		#     terrain, which is where the slab tops already were.
		var slab_body := StaticBody3D.new()
		slab_body.name = "FallsApronBody"
		slab_body.collision_layer = 1
		slab_body.collision_mask = 0
		falls_dress.add_child(slab_body)
		for spot: Transform3D in apron:
			var slab_scale := spot.basis.get_scale()
			var slab_shape := BoxShape3D.new()
			slab_shape.size = Vector3(absf(slab_scale.x), absf(slab_scale.y), absf(slab_scale.z))
			var slab_holder := CollisionShape3D.new()
			slab_holder.shape = slab_shape
			slab_holder.transform = Transform3D(Basis(Vector3.UP, spot.basis.get_euler().y), spot.origin)
			slab_body.add_child(slab_holder)
	# 6. The vertical. Measured and reverted: a belt of tall rushes on the west
	#    shoulder read well to the eye and cost the measure instead of earning it
	#    (0.134 -> 0.133 with 46 blades, 0.134 -> 0.134 with 23), so the Falls
	#    keeps its knee-high silhouette. `docs/iterations/171-falls-look-2.md` has
	#    both runs.
	#
	# 7. The far band: built, measured and reverted in 184. A rock band and a fir
	#    line behind the wheel (14 rocks, 40 firs, two draws) read well from the
	#    middle stand and took 0.005 off that stand (0.149 -> 0.154 on the same
	#    probe it read well on) — but from the arrival stand, the frame the game
	#    ranks a zone on, they covered the pale horizon that is the only bright
	#    end of the range and cost the number: falls 0.136 -> 0.134 on
	#    qa_look_play. The brief's rule is that a lever which does not earn its
	#    number goes, so the far band went. Keep the pale horizon open here.
	# 8. The cool water under the wheel. The mill's flume is dry until the wheel
	#    is repaired, so at the hour the child arrives the warm lamp had nothing
	#    cool to stand against. A shallow mill pool west of the wheel plinth, on
	#    ground no one walks, gives the middle its low cool band: the same
	#    `#5dbdd0` the flume uses, one draw, no collider.
	var pool := SphereMesh.new()
	pool.radius = 0.5
	pool.height = 1.0
	pool.radial_segments = 16
	pool.rings = 6
	# Deeper and less saturated than the flume's bright cyan: at 15 m a bright
	# sheet of #5dbdd0 read as painted plastic, not as water. This is the same
	# hue taken down to a mill-pond value.
	var pool_material := Scenery.material(Color("#3f8c93"), 0.22)
	var pool_at := Vector3(-7.6, _dress_ground(-7.6, 16.6) + 0.02, 16.6)
	var pool_basis := Basis(Vector3.UP, 0.4).scaled(Vector3(6.6, 0.20, 4.8))
	var pool_node := MeshInstance3D.new()
	pool_node.name = "FallsMillPool"
	pool_node.mesh = pool
	pool_node.material_override = pool_material
	pool_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pool_node.transform = Transform3D(pool_basis, pool_at)
	falls_dress.add_child(pool_node)
	_add_falls_pool_guard(pool_at, 0.4, 3.3 + 0.12, 2.4 + 0.12)
	# 9. The near frame. The arrival frame is one broad green field between two
	#    pale stone runs, so the bottom corners are the same value as the middle.
	#    Six dark shrubs at 3-5 m either side of the worn way frame the near field
	#    and put a dark value under a pale sky: near dark, middle green, far pale
	#    with the warm wheel in it. The blob is the bush mesh already in the
	#    dress, taken to 2-3 m; one batch, one draw, no collider, and every spot
	#    goes through `free_spot`, so no pad, perch or path is touched.
	var shrubs: Array[Transform3D] = []
	# 611: the two east shrubs (4.6, 30.2) and (6.4, 28.6) sat in the arrival
	# sight line to the wind column and the perch (they stood 1.0-1.5 m off the
	# line at head height). The two west shrubs still frame the near field.
	var shrub_spots := [
		[-4.4, 29.4, 1.30], [-6.2, 31.0, 1.05],
	]
	for shrub: Array in shrub_spots:
		var sx: float = float(shrub[0])
		var sz: float = float(shrub[1])
		var shrub_size: float = float(shrub[2])
		if not free_spot.call(sx, sz, shrub_size * 0.9):
			continue
		var shrub_basis := Basis(Vector3.UP, rng.randf() * TAU)
		shrub_basis = shrub_basis.scaled(Vector3(shrub_size, shrub_size * rng.randf_range(0.62, 0.80), shrub_size))
		# 713: the blob sphere is 1.0 tall at scale 1 and y-scaled 0.62..0.80, so
		# a centre at size * 0.30 leaves the bottom just under the ground. Before
		# it sat at size * 1.05 and the two frame shrubs floated 0.73-0.88 m.
		shrubs.append(Transform3D(shrub_basis, Vector3(sx, _dress_ground(sx, sz) + shrub_size * 0.30, sz)))
	if not shrubs.is_empty():
		var shrub_mesh := SphereMesh.new()
		shrub_mesh.radius = 0.5
		shrub_mesh.height = 1.0
		shrub_mesh.radial_segments = 7
		shrub_mesh.rings = 4
		var shrub_material := Scenery.material(AdventureContent.color(int(definition.palette.get("grassA", 0x7FA96E))).darkened(0.52).lerp(Color("#1f4a3c"), 0.35), 0.0)
		_dress_multimesh("FallsFrameShrubs", shrub_mesh, shrubs, shrub_material, [], false)
	print("FALLS_DRESS grass=%d boulders=%d kerb=0 kerb_removed=%d flowers=%d ring=%d posts=%d apron=%d shrubs=%d pool=1" % [
		clumps.size(), boulders.size(), kerb_stones.size(), flowers.size(), flags.size(), posts.size(), apron.size(), shrubs.size(),
	])


const FALLS_CASCADE_SCALE := 0.92


## 366: Tallybrook Falls read pass. A tall twin waterfall gateway is the new
## aimable landmark on the walking line: two faceted slate cliffs joined by a
## high stone bridge and brass trough, with two white-teal water ribbons
## falling into foam pools. Its centre stays open below about 8 m so the trail
## south from the counting wheel passes under the bridge. A Falls-only family
## of faceted spray plumes (one vertex-colour GLB in one MultiMesh draw) sits
## on the flanks. Both are project-generated by tools/blender/build_falls_cascade.py.
## No collider, ZapTarget, light, script or shadow is added; the counting wheel,
## its colliders, its ray target, the wonder line and every pickup, pad, find,
## portal and walk line stay untouched. The old pale cube kerb is removed in
## _add_falls_dress with its RNG draws kept.
## 540 (D27): the camera-only collider shape for the twin cascade: the same
## triangles as the drawn mesh, in the cascade root's local space.
func _cascade_guard_shape(root: Node3D, meshes: Array) -> ConcavePolygonShape3D:
	var faces := PackedVector3Array()
	if is_instance_valid(root):
		var inv: Transform3D = root.global_transform.affine_inverse()
		for item in meshes:
			var mi := item as MeshInstance3D
			if mi == null or mi.mesh == null:
				continue
			var rel: Transform3D = inv * mi.global_transform
			for s in mi.mesh.get_surface_count():
				var arrays: Array = mi.mesh.surface_get_arrays(s)
				if arrays.size() <= Mesh.ARRAY_INDEX:
					continue
				var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
				var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
				for i in idx:
					faces.append(rel * verts[i])
	var shape := ConcavePolygonShape3D.new()
	shape.backface_collision = true
	shape.set_faces(faces)
	return shape


## 541: camera-only occluder from a mesh's own triangles (the 540 cascade pattern,
## generalised). The body is parented to the mesh, so the concave shape sits in
## the mesh's local space; it lives on layer 8 (bit 128) only, which nothing but
## the chase camera's sphere cast reads. Returns the body, or null.
static func attach_camera_occluder(mi: MeshInstance3D) -> StaticBody3D:
	if mi == null or mi.mesh == null:
		return null
	var faces := PackedVector3Array()
	for s in mi.mesh.get_surface_count():
		var arrays: Array = mi.mesh.surface_get_arrays(s)
		if arrays.size() <= Mesh.ARRAY_VERTEX:
			continue
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		if arrays.size() > Mesh.ARRAY_INDEX and arrays[Mesh.ARRAY_INDEX] != null:
			for i in (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array):
				faces.append(verts[i])
		else:
			faces.append_array(verts)
	if faces.size() < 3:
		return null
	for c in mi.get_children():
		if c.has_meta("camera_occluder"):
			var existing := c as StaticBody3D
			var cs0 := existing.get_child(0) as CollisionShape3D if existing != null else null
			if cs0 != null and cs0.shape is ConcavePolygonShape3D and (cs0.shape as ConcavePolygonShape3D).get_faces().size() == faces.size():
				return existing
			# 541: a mesh merged again after its body was made gets its shape rebuilt
			# from the triangles it draws now.
			var rebuilt := ConcavePolygonShape3D.new()
			rebuilt.backface_collision = true
			rebuilt.set_faces(faces)
			if cs0 != null:
				cs0.shape = rebuilt
			return existing
	var shape := ConcavePolygonShape3D.new()
	shape.backface_collision = true
	shape.set_faces(faces)
	var body := StaticBody3D.new()
	body.name = "CameraOccluder"
	body.collision_layer = 128
	body.collision_mask = 0
	body.set_meta("camera_occluder", true)
	var cs := CollisionShape3D.new()
	cs.shape = shape
	body.add_child(cs)
	mi.add_child(body)
	return body


## 541: the scenery the sweep (qa_541_cam_occluders) proved the chase camera can
## enter: per zone, exact island-relative paths and names of built structures
## whose mesh descendants all get an occluder. Only flagged scenery is listed:
## the zone's scenery batches, its built structures and its puzzle stage art.
## Scatter trees and plants, flying hub/sky decor, optional oddities, stations,
## props and the player are not scenery and carry no occluder here.
const CAMERA_OCCLUDERS_541 := {
	"hollow": {"paths": [], "groups": ["QuestTarget", "lantern-moon-observatory", "MoonOrbits"], "group_parents": ["island-arch"]},
	"grove": {"paths": ["GroveStorybookShrine/GroveStorybookShrine"], "groups": ["QuestTarget"], "group_parents": ["island-arch"]},
	"words": {"paths": ["WordsDress/WordsStoryArch/WordsStoryArch", "words-puzzles/Puzzle3Closed/Node46/Node45/story-tree-static10", "words-puzzles/Puzzle3Closed/Node46/Node45/story-tree-static5", "words-puzzles/Puzzle3Closed/Node46/Node45/story-tree-static6", "words-puzzles/Puzzle3Closed/Node46/Node45/story-tree-static7"], "groups": ["QuestTarget", "StorysongStage"], "group_parents": ["island-arch"]},
	"falls": {"paths": [], "groups": ["QuestTarget", "FallsWheel", "WindColumn"], "group_parents": ["FallsWheel", "island-arch"]},
	"peaks": {"paths": [], "groups": ["QuestTarget", "PeaksSpire"], "group_parents": ["island-arch"]},
	"cove": {"paths": [], "groups": ["QuestTarget", "CoveJetty", "cove-add"], "group_parents": ["island-arch"]},
	"meadow": {"paths": [], "groups": ["QuestTarget"], "group_parents": ["island-arch"]},
}

## 541: the Meadow's built structures in MeadowWorld (world-relative paths).
const MEADOW_CAMERA_OCCLUDERS_541 := ["MeadowSunGate/MeadowSunGate", "MarketLanternSpire/MarketLanternSpire", "star_tree_alpha8/trunk", "MarketFocal334/StaticBatch1", "MarketFocal334/StaticBatch2", "PondBridgeRead/StaticBatch0", "PondBridgeRead/StaticBatch6", "PondBridge/MeadowPondBridge"]


## 541: opaque, grown scenery only (the sweep's pool rule): no transparent
## surface and at least 1.2 m across and 0.25 m tall.
static func _is_scenery_solid_541(mi: MeshInstance3D) -> bool:
	if mi == null or mi.mesh == null:
		return false
	var box: AABB = mi.get_aabb()
	if maxf(box.size.x, maxf(box.size.y, box.size.z)) < 1.2 or box.size.y < 0.25:
		return false
	for s in mi.mesh.get_surface_count():
		var mat: Material = mi.mesh.surface_get_material(s)
		var b := mat as BaseMaterial3D
		if b != null and (b.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or b.albedo_color.a < 0.92):
			return false
	return true


## 541: a lesson station's solid prop, by the 541 scenery rule (_is_scenery_solid_541:
## opaque, at least 1.2 m across and 0.25 m tall in its own mesh box), not a
## merged-away source and not a runtime contact shadow. A thin vertical ring
## (the hidden practice ring, the SortingHollow lip) is rejected because its
## own mesh is only 0.10 m thick. Used only for lesson station meshes.
static func _is_station_prop_solid_541(mi: MeshInstance3D) -> bool:
	if mi == null or mi.has_meta("static_batch_source"):
		return false
	if String(mi.name).begins_with("ContactShadow") or mi.is_in_group("contact_shadow"):
		return false
	return _is_scenery_solid_541(mi)


## 541: one camera-only body per flagged scenery mesh, after all zone art is in.
## 541: runs after the deferred merge pass, then on the next frames and once more
## half a second later; attach_camera_occluder rebuilds a shape whose mesh has
## changed since, so a batch merged late (words-story) ends up covered.
## 633: true from the moment a build schedules the occluder refresh until the
## last pass of `_refresh_camera_occluders_541` has finished. Probes also read
## other late build state (the market spire's bodies); waiting on this one flag
## is the finished-scene handshake, instead of guessing that 0.8 s is enough
## for whatever the machine is doing.
var occluder_refresh_pending := true
signal occluder_refresh_finished


func _refresh_camera_occluders_541() -> void:
	occluder_refresh_pending = true
	_add_camera_occluders_541()
	for i in 4:
		await get_tree().process_frame
		if not is_inside_tree():
			_finish_occluder_refresh()
			return
		_add_camera_occluders_541()
	await get_tree().create_timer(0.5).timeout
	if is_inside_tree():
		_add_camera_occluders_541()
	_finish_occluder_refresh()


func _finish_occluder_refresh() -> void:
	occluder_refresh_pending = false
	occluder_refresh_finished.emit()


## 633: probe handshake. Returns when every deferred build pass that the
## probes read (the camera occluders, on the final batches, with the last
## 0.5 s re-check done) has finished, and after one more process frame and one
## physics frame so the bodies and layers set above are in the physics space.
## Not used by gameplay. A cached island readded to the tree was already
## settled when it was built and is not flagged pending again.
func await_scene_settled() -> void:
	if occluder_refresh_pending:
		await occluder_refresh_finished
	if is_inside_tree():
		await get_tree().process_frame
		await get_tree().physics_frame


func _add_camera_occluders_541() -> void:
	var spec: Dictionary = CAMERA_OCCLUDERS_541.get(id, {})
	# Every merged static batch in the island (the zone's scenery and its puzzle
	# stage art, one batch per material) that is on screen and is solid scenery.
	# Batch numbers depend on merge order, so the prefix is the stable handle.
	for node in find_children("StaticBatch*", "MeshInstance3D", true, false):
		var batch_mi := node as MeshInstance3D
		if batch_mi != null and _is_scenery_solid_541(batch_mi):
			attach_camera_occluder(batch_mi)
	# 541: solid scenery under any unnamed art group of the island itself (the
	# entry arch with its title boards, the peaks wind ring and the like).
	for c in (get_children() if id == "peaks" else []):
		if c is Node3D and str(c.name).begins_with("@"):
			for sub in c.find_children("*", "MeshInstance3D", true, false):
				if _is_scenery_solid_541(sub as MeshInstance3D):
					attach_camera_occluder(sub as MeshInstance3D)
	for rel in spec.get("paths", []):
		var mi := get_node_or_null(rel) as MeshInstance3D
		if _is_scenery_solid_541(mi):
			attach_camera_occluder(mi)
	for group in spec.get("groups", []):
		for node in find_children(str(group), "", true, false):
			if node is MeshInstance3D and _is_scenery_solid_541(node as MeshInstance3D):
				attach_camera_occluder(node as MeshInstance3D)
			for sub in node.find_children("*", "MeshInstance3D", true, false):
				if _is_scenery_solid_541(sub as MeshInstance3D):
					attach_camera_occluder(sub as MeshInstance3D)
	for group in spec.get("group_parents", []):
		for node in find_children(str(group), "", true, false):
			var par := node.get_parent()
			if par != null and par != self:
				for sub in par.find_children("*", "MeshInstance3D", true, false):
					if _is_scenery_solid_541(sub as MeshInstance3D):
						attach_camera_occluder(sub as MeshInstance3D)
	# 541: lesson stations keep live solid props the merges leave alone. The
	# Cove's shallow booth batch leaves the sign board and the SortingHollow
	# base outside StaticBatch*, and those are the props the sweep proved the
	# chase camera can enter (cove-more and cove-tide sign boards). Every solid
	# station mesh in every zone gets the same own-triangle layer-128 camera
	# occluder as the scenery above. The play bodies (layer 1 base, layer 2
	# ZapTargets), the art, size and place are untouched, and
	# LessonStation.set_focus keeps an occluder on 128 only while the station
	# shows.
	for lesson in lessons:
		if not is_instance_valid(lesson):
			continue
		for node in lesson.find_children("*", "MeshInstance3D", true, false):
			var station_mi := node as MeshInstance3D
			if station_mi != null and _is_station_prop_solid_541(station_mi):
				attach_camera_occluder(station_mi)
	if id == "meadow":
		var home_world: Variant = get_parent().get("world")
		if home_world != null and home_world is Node:
			# The village stalls (3-4 m open timber booths) and the chunked scenery
			# batches (StaticBatch_x_y_z) of the Meadow world.
			for node in (home_world as Node).find_children("VillageStall*", "", true, false):
				for sub in node.find_children("*", "MeshInstance3D", true, false):
					if _is_scenery_solid_541(sub as MeshInstance3D):
						attach_camera_occluder(sub as MeshInstance3D)
			for node in (home_world as Node).find_children("StaticBatch_*", "MeshInstance3D", true, false):
				var chunk := node as MeshInstance3D
				if chunk != null and _is_scenery_solid_541(chunk):
					attach_camera_occluder(chunk)
			for rel in MEADOW_CAMERA_OCCLUDERS_541:
				var mi2 := (home_world as Node).get_node_or_null(rel) as MeshInstance3D
				if _is_scenery_solid_541(mi2):
					attach_camera_occluder(mi2)
			# 627: the hanging bridge lantern is under the 1.2 m pool rule, so it is
			# attached here by prefix, not by the MEADOW list.
			for gnode in (home_world as Node).find_children("StaticBatch*", "MeshInstance3D", true, false):
				var gate_mi := gnode as MeshInstance3D
				if gate_mi == null or gate_mi.mesh == null or not gate_mi.is_visible_in_tree():
					continue
				var grel := str((home_world as Node).get_path_to(gate_mi))
				if not grel.begins_with("BridgeArchLantern/"):
					continue
				var opaque := true
				for s in gate_mi.mesh.get_surface_count():
					var gm := gate_mi.mesh.surface_get_material(s) as BaseMaterial3D
					if gm != null and gm.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
						opaque = false
				if opaque:
					attach_camera_occluder(gate_mi)
			# 627: the lowered bridge gate (far-bank gate posts, beam, banner and
			# lantern). 624e: attach to the far gate's own authored mesh sources,
			# not to the PondBridgeRead StaticBatch nodes. A batch shares one
			# material across the far gate and the near-bank mouth (the rope and
			# flags of BridgeThreshold347 and the low shoulder posts), so occluding
			# the batches also put an occluder on the bunting that hangs over the
			# path at the near bank. The boom sphere hit that bunting half way and
			# the arm shortened in one tick (bridge_cross cam_jump 0.27 m at the
			# near bank; 11.109, with no occluder there, read 0.04 m). Own-triangle
			# occluders on the far-gate source meshes (within 6 m of arch_point(),
			# outside BridgeThreshold347) keep the 627 far-gate clearance and give
			# the near-bank mouth its 11.109 camera back. The merge hides the
			# sources, never frees them, and a body on layer 128 does not need the
			# mesh to draw.
			var read_root := (home_world as Node).get_node_or_null("PondBridgeRead") as Node3D
			if read_root != null:
				var arch: Vector3 = (home_world as Node).call("arch_point")
				for src_node in read_root.find_children("*", "MeshInstance3D", true, false):
					var gate_src := src_node as MeshInstance3D
					if gate_src == null or gate_src.mesh == null or str(gate_src.name).begins_with("StaticBatch"):
						continue
					var srel := str(read_root.get_path_to(gate_src))
					if srel.begins_with("BridgeThreshold347/"):
						continue
					var gap := Vector2(gate_src.global_position.x - arch.x, gate_src.global_position.z - arch.z).length()
					if gap > 6.0:
						continue
					var src_opaque := true
					for s2 in gate_src.mesh.get_surface_count():
						var gm2 := gate_src.mesh.surface_get_material(s2) as BaseMaterial3D
						if gm2 != null and gm2.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
							src_opaque = false
					if src_opaque:
						attach_camera_occluder(gate_src)


func _add_falls_read_366() -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color.WHITE
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.88
	mat.metallic_specular = 0.10
	mat.rim_enabled = true
	mat.rim = 0.10
	mat.rim_tint = 0.40
	# 441: a 5 m pull-back was tried and reverted: its west pool sat on the wheel to
	# falls-sub trail (nearest low water 0.003 m). The cascade keeps its spot.
	var cascade_at := Vector3(0.0, 0.0, 11.6)
	cascade_at.y = _ground_at(cascade_at.x, cascade_at.z)
	var cascade_ok := false
	var cascade_scene := load("res://assets/models/falls-twin-cascade.glb") as PackedScene
	if cascade_scene != null:
		var cascade := cascade_scene.instantiate() as Node3D
		cascade.name = "FallsTwinCascade"
		cascade.position = cascade_at
		cascade.scale = Vector3.ONE * FALLS_CASCADE_SCALE
		cascade.rotation.y = 0.0
		var cascade_meshes: Array = []
		if cascade is MeshInstance3D:
			cascade_meshes.append(cascade)
		for item in cascade.find_children("*", "MeshInstance3D", true, false):
			cascade_meshes.append(item)
		for item in cascade_meshes:
			var mi := item as MeshInstance3D
			if mi == null:
				continue
			mi.material_override = mat
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(cascade)
		# 540 (D27): the cascade is visual only (no collider, by design from 366), so
		# the chase camera's sphere cast (mask 1 | 128) never saw its slate cliffs
		# and the boom sat inside the east cliff when the child stood at the
		# crossing's far-bank landing (camera 0.08-0.25 m from / inside the mesh).
		# A camera-only body on layer 8 (bit 128) built from the cascade's own
		# triangles, the pond bridge pattern from 508, makes the cast pull the camera
		# in. Nothing else reads layer 128: the child, the aim ray and the ground ray
		# never touch it; no mesh, material, light or ZapTarget changes.
		var cam_guard := StaticBody3D.new()
		cam_guard.name = "FallsCascadeCameraOccluder"
		cam_guard.collision_layer = 128
		cam_guard.collision_mask = 0
		cam_guard.set_meta("camera_occluder", true)
		var guard_shape := CollisionShape3D.new()
		guard_shape.shape = _cascade_guard_shape(cascade as Node3D, cascade_meshes)
		cam_guard.add_child(guard_shape)
		cascade.add_child(cam_guard)
		cascade_ok = true
	else:
		push_error("Falls read: missing falls-twin-cascade.glb")
	var plume_mesh: Mesh = null
	var plume_scene := load("res://assets/models/falls-spray-plume.glb") as PackedScene
	if plume_scene != null:
		var probe := plume_scene.instantiate()
		if probe is MeshInstance3D and (probe as MeshInstance3D).mesh != null:
			plume_mesh = (probe as MeshInstance3D).mesh
		else:
			for item in probe.find_children("*", "MeshInstance3D", true, false):
				var pm := item as MeshInstance3D
				if pm != null and pm.mesh != null:
					plume_mesh = pm.mesh
					break
		probe.free()
	var spots: Array[Transform3D] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 0x3661
	# (x, z, scale). Every spot is clear of the pads and their 1.6 m beds, the
	# shelf, the wind ring and perch, the ridge, apron, the real bowed worn
	# trail centrelines (nearest 3.56 m at (18.8, 12.8)), the twin cascade's
	# own footprint, stations, friends, finds, secrets, lantern, puff log,
	# portal and spawn. The west spot moved from (-12.8, 19.4) to (-12.0, 21.6)
	# in 368 so its plume footprint stays clear of the bowed west trail.
	# 441 look cut: seven plumes, not sixteen; every one keeps its old spot.
	for spot: Array in [
		[-12.0, 21.6, 1.00], [12.4, 10.2, 0.95], [-11.8, 8.6, 0.95],
		[18.8, 12.8, 1.00], [10.4, 31.6, 0.90], [-8.2, 31.2, 0.95], [27.6, 8.2, 0.95],
	]:
		var px: float = float(spot[0])
		var pz: float = float(spot[1])
		var sc: float = float(spot[2])
		var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(sc, sc * rng.randf_range(0.94, 1.06), sc))
		spots.append(Transform3D(basis, Vector3(px, _dress_ground(px, pz) - 0.02, pz)))
	if plume_mesh != null and not spots.is_empty():
		_dress_multimesh("FallsSprayPlumes", plume_mesh, spots, mat, [], false, self)
	else:
		push_error("Falls read: missing falls-spray-plume.glb")
	print("FALLS_READ_366 cascade=%s scale=%.2f plumes=%d kerb_removed=23" % [str(cascade_ok), FALLS_CASCADE_SCALE, spots.size()])


## The Peaks read weakest of the five measured zones (0.112 against the Falls'
## 0.126 on the same probe and stand) and it is the field a child sees when the
## story opens up, so it gets the Falls' treatment in the zone's own colours.
##
## What is wrong there is shape, not tone: a wide ochre floor with the trial
## boards standing on it and nothing between the child and the horizon. Snow
## patches, ice shards, dark boulders, mint clumps, a kerb on the arrival path and
## a few standing stones give it a near, a middle and a far band. Seven batched
## draws, no collider, and the trial field, the arrival path, the spire and every
## station, portal and friend keep their own ground bare.
##
## The cleared spots are read from the island's own data, not typed in: the same
## hard-coded list caused the 163 placement bug.
func _add_peaks_dress() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 0x1661
	peaks_dress = Node3D.new()
	peaks_dress.name = "PeaksDress"
	add_child(peaks_dress)
	var keep: Array = []
	for spec: Dictionary in definition.stations + definition.puzzles:
		var at := AdventureContent.vec(spec.get("at", [0, 0, 0]))
		keep.append([at.x, at.z, 3.0])
	for friend: Dictionary in definition.get("friends", []):
		var at := AdventureContent.vec(friend.get("at", [0, 0, 0]))
		keep.append([at.x, at.z, 2.8])
	for portal: Dictionary in definition.get("portals", []):
		var at := AdventureContent.vec(portal.get("at", [0, 0, 0]))
		keep.append([at.x, at.z, 3.4])
	var free_spot := func(x: float, z: float) -> bool:
		for spot: Array in keep:
			if Vector2(x - float(spot[0]), z - float(spot[1])).length() < float(spot[2]):
				return false
		# The arrival path, and the trial field the pattern boards stand in: a
		# child has to read slabs and pads there, so a stone beside one of them
		# would be a thing to walk round on purpose.
		if absf(x) < 2.8 and z > 10.0 and z < 34.0:
			return false
		if absf(x) < 9.5 and z > 10.5 and z < 27.0:
			return false
		return true
	var edge := AdventureContent.color(int(definition.palette.get("edge", 0xE8CFA0)))
	var trunk := AdventureContent.color(int(definition.palette.get("trunk", 0x6F5F9C)))
	var crystal := AdventureContent.color(int(definition.palette.get("crystal", 0xFFD0F4)))
	var mint := AdventureContent.color(int(definition.palette.get("grassC", 0xB3BFA0)))
	var stone := Scenery.material(edge.lerp(trunk, 0.62), 0.30)
	# 1. Snow. A wide pale patch is the strongest shape at 4 m: it breaks the
	#    ochre floor into bands and it is the colour the zone is named for.
	var snow: Array[Transform3D] = []
	var snow_i := 0
	for patch: Array in [
		[-5.8, 29.4, 1.7], [5.4, 30.2, 1.5], [-8.6, 26.0, 1.9], [9.6, 27.6, 1.6],
		[-11.6, 22.4, 2.1], [11.8, 21.0, 1.9], [-14.0, 29.6, 2.2], [13.6, 31.0, 1.8],
		[-18.0, 18.0, 2.6], [18.6, 16.0, 2.4], [-6.0, 36.0, 2.4], [7.0, 36.4, 2.2],
		[-26.0, 6.0, 3.2], [24.0, 2.0, 3.0], [-14.0, -14.0, 3.4], [15.0, -18.0, 3.2],
	]:
		snow_i += 1
		if snow_i % 2 == 0:
			continue
		var cx: float = float(patch[0])
		var cz: float = float(patch[1])
		if not free_spot.call(cx, cz):
			continue
		var size: float = float(patch[2])
		var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(size, size * rng.randf_range(0.16, 0.22), size * rng.randf_range(0.8, 1.1)))
		snow.append(Transform3D(basis, Vector3(cx, _dress_ground(cx, cz) - 0.04, cz)))
	if not snow.is_empty():
		var snow_mesh := SphereMesh.new()
		snow_mesh.radius = 0.5
		snow_mesh.height = 1.0
		snow_mesh.radial_segments = 9
		snow_mesh.rings = 4
		# Cool white, not a paler sand: at golden hour a cream patch is one more
		# value of the same hue and the still stays a one-colour field.
		var snow_material := Scenery.material(Color("#eef3ff"), 0.62)
		_dress_multimesh("PeaksDressSnow", snow_mesh, snow, snow_material, [], false, peaks_dress)
	# 2. Ice shards. 706: five outer clusters of four, not six clusters along the
	#    arrival lane. Each spike is taller and a little thicker, so the crystal
	#    pink reads as a landmark at the zone's edges instead of lane clutter.
	var shards: Array[Transform3D] = []
	for cluster: Array in [
		[-19.0, 20.0, 4], [20.0, 16.0, 4], [-17.0, -14.0, 4], [15.0, -20.0, 4], [-17.0, 2.0, 4],
	]:
		var cx: float = float(cluster[0])
		var cz: float = float(cluster[1])
		if not free_spot.call(cx, cz):
			continue
		for i in int(cluster[2]):
			var sx := cx + rng.randf_range(-0.9, 0.9)
			var sz := cz + rng.randf_range(-0.9, 0.9)
			if not free_spot.call(sx, sz):
				continue
			var tall := rng.randf_range(1.3, 2.5)
			var lean := Basis.from_euler(Vector3(rng.randf_range(-0.16, 0.16), rng.randf() * TAU, rng.randf_range(-0.16, 0.16)))
			var basis := lean.scaled(Vector3(rng.randf_range(0.38, 0.56), tall, rng.randf_range(0.38, 0.56)))
			shards.append(Transform3D(basis, Vector3(sx, _dress_ground(sx, sz) + tall * 0.42, sz)))
	if not shards.is_empty():
		var shard_mesh := CylinderMesh.new()
		shard_mesh.top_radius = 0.04
		shard_mesh.bottom_radius = 0.30
		shard_mesh.height = 1.0
		shard_mesh.radial_segments = 5
		shard_mesh.rings = 1
		# The zone's crystal pink, held back from white: pale pink ice beside cream
		# sand is a value step, and the measure counts hues, not values.
		var ice := Color("#ff9fd8").lerp(crystal, 0.30)
		var shard_material := Scenery.material(ice, 0.22)
		shard_material.emission_enabled = true
		shard_material.emission = ice
		shard_material.emission_energy_multiplier = 0.35
		_dress_multimesh("PeaksDressShards", shard_mesh, shards, shard_material, [], false, peaks_dress)
	# 3. Boulders, in the stone tone the zone's own edge and trunk make between
	#    them. Dark against the sand and against the snow: the far band needs some.
	#    706: eight boulders on the outer flanks instead of rocks at |x| 4.5.
	var boulders: Array[Transform3D] = []
	for rock: Array in [
		[-10.6, 28.0, 0.95], [15.8, 27.0, 0.90], [-15.5, 23.5, 1.30], [15.5, 20.5, 1.20],
		[-10.5, 2.0, 1.45], [10.5, -3.0, 1.35], [-20.0, 30.0, 1.60], [19.0, 32.2, 1.45],
	]:
		var cx: float = float(rock[0])
		var cz: float = float(rock[1])
		if not free_spot.call(cx, cz):
			continue
		var size: float = float(rock[2])
		var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(size, size * rng.randf_range(0.8, 1.05), size))
		boulders.append(Transform3D(basis, Vector3(cx, _dress_ground(cx, cz) - 0.12, cz)))
	if not boulders.is_empty():
		_dress_multimesh("PeaksDressBoulders", Scenery.boulder_mesh(rng), boulders, stone, [], false, peaks_dress)
	# 4. Clumps, in the zone's pale mint: the same drifts the Falls uses so the two
	#    fields read as one island at one hour.
	var clump_material := StandardMaterial3D.new()
	clump_material.albedo_color = Color.WHITE
	clump_material.vertex_color_use_as_albedo = true
	clump_material.roughness = 1.0
	var clumps: Array[Transform3D] = []
	var clump_colors: Array[Color] = []
	# 706: the arrival drift moved outward from |x| 6 to |x| 11 and the flanks
	# spread wider, so the lane edge is open and the field is thinner overall.
	for drift: Array in [
		[-11.0, 30.0, 2.6, 48], [11.0, 30.0, 2.6, 46], [-13.0, 23.0, 2.8, 48], [13.0, 22.5, 2.8, 44],
		[-17.0, 34.0, 2.8, 40], [17.0, 34.0, 2.8, 40], [-15.0, 12.0, 3.0, 46], [15.0, 11.0, 3.0, 42],
		[-8.0, 37.5, 2.6, 38], [8.0, 38.0, 2.6, 36], [-25.0, 10.0, 3.4, 52], [23.0, 4.0, 3.2, 46],
	]:
		var centre := Vector2(float(drift[0]), float(drift[1]))
		var radius: float = float(drift[2])
		for i in int(drift[3]) * 45 / 100:
			var x: float = centre.x + rng.randf_range(-radius, radius)
			var z: float = centre.y + rng.randf_range(-radius, radius)
			if not free_spot.call(x, z):
				continue
			var size := rng.randf_range(1.25, 1.95)
			var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(size * 1.12, size * rng.randf_range(0.8, 1.1), size * 1.12))
			clumps.append(Transform3D(basis, Vector3(x, _dress_ground(x, z) + 0.005, z)))
			# Pale mint and a little blue: the Peaks' own grass entries, not the
			# Meadow green, so the two fields stay different places.
			clump_colors.append(mint.lerp(Color("#ffffff"), rng.randf_range(0.10, 0.34)).lerp(Color("#cfe6ff"), rng.randf_range(0.0, 0.30)))
	if not clumps.is_empty():
		_dress_multimesh("PeaksDressGrass", Scenery.grass_clump_mesh(rng), clumps, clump_material, clump_colors, false, peaks_dress)
	# 5. The kerb is gone (364). The pale cream cube kerb was the same edge-block
	# family the Grove and Words used; this loop is kept for its RNG draws only,
	# so every later dress piece keeps the exact place it had before.
	var kerb: Array[Transform3D] = []
	for side: float in [-1.0, 1.0]:
		var kerb_z := 25.4
		while kerb_z < 33.4:
			var kerb_x: float = side * 2.95 + rng.randf_range(-0.10, 0.10)
			var ground := _dress_ground(kerb_x, kerb_z)
			# Small and half sunk: a 0.4 m cube read as a crate on the path and
			# the line it made was a row of cards, not a kerb.
			var size := rng.randf_range(0.20, 0.28)
			var basis := Basis(Vector3.UP, rng.randf_range(-0.30, 0.30)).scaled(Vector3(size, size * rng.randf_range(0.7, 1.0), size * 0.92))
			kerb.append(Transform3D(basis, Vector3(kerb_x, ground + 0.02, kerb_z)))
			kerb_z += rng.randf_range(0.52, 0.68)
	# 6. Blooms, in the zone's own pink and its sunrise cream: two drifts a side, so
	#    the near band has colour a child can name.
	var blooms: Array[Transform3D] = []
	var bloom_colors: Array[Color] = []
	var pink := AdventureContent.color(int(definition.palette.get("leafAlt", 0xFFB3D9)))
	var cream := AdventureContent.color(int(definition.palette.get("sun", 0xFFE9F6)))
	var gold := Color("#efd27a")
	for bloom: Array in [
		[-11.0, 29.5, 1.2, 8, pink], [11.2, 29.2, 1.2, 8, cream],
		[-13.0, 21.5, 1.2, 7, cream], [13.0, 21.0, 1.2, 7, gold],
	]:
		var centre := Vector2(float(bloom[0]), float(bloom[1]))
		var radius: float = float(bloom[2])
		var tint: Color = bloom[4]
		for i in int(bloom[3]):
			var x: float = centre.x + rng.randf_range(-radius, radius)
			var z: float = centre.y + rng.randf_range(-radius, radius)
			if not free_spot.call(x, z):
				continue
			var size := rng.randf_range(2.1, 3.0)
			var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(size, size, size))
			blooms.append(Transform3D(basis, Vector3(x, _dress_ground(x, z) + 0.01, z)))
			bloom_colors.append(tint.lerp(Color.WHITE, rng.randf_range(0.10, 0.35)))
	if not blooms.is_empty():
		_dress_multimesh("PeaksDressBlooms", Scenery.flower_clump_mesh(), blooms, clump_material, bloom_colors, false, peaks_dress)
	# 7. Standing stones. Three tall ones on the near flanks and two in the far
	#    band give the field something at eye level between the boards and the sky.
	var posts: Array[Transform3D] = []
	var post_i := 0
	for post: Array in [
		[-13.2, 34.0, 2.4], [12.8, 35.2, 2.2], [-16.4, 26.8, 2.9],
		[-20.0, -6.0, 3.2], [18.0, -12.0, 3.0],
	]:
		post_i += 1
		if post_i % 2 == 0:
			continue
		var px: float = float(post[0])
		var pz: float = float(post[1])
		if not free_spot.call(px, pz):
			continue
		var tall: float = float(post[2])
		var basis := Basis(Vector3.UP, rng.randf_range(-0.3, 0.3)).scaled(Vector3(rng.randf_range(0.55, 0.75), tall, rng.randf_range(0.55, 0.75)))
		posts.append(Transform3D(basis, Vector3(px, _dress_ground(px, pz) + tall * 0.46, pz)))
	if not posts.is_empty():
		var post_mesh := BoxMesh.new()
		post_mesh.size = Vector3(1.0, 1.0, 1.0)
		_dress_multimesh("PeaksDressPosts", post_mesh, posts, stone, [], true, peaks_dress)
	# 706: shards 6 clusters -> 5 outer clusters, boulders/blooms/grass pulled off the
	# lane edge; dress stays inside the 444 bar 260..300 pieces and 6 families.
	print("PEAKS_DRESS clumps=%d snow=%d shards=%d boulders=%d kerb=0 kerb_removed=%d blooms=%d posts=%d" % [
		clumps.size(), snow.size(), shards.size(), boulders.size(), kerb.size(), blooms.size(), posts.size(),
	])


## 364: Pattern Peaks read pass. A Peaks-only family of faceted star-crystal
## clusters (one vertex-colour GLB in one MultiMesh draw) sits on the flanks,
## project-generated by tools/blender/build_peaks_summit.py. 444 retires the
## 364 twin snow-capped crown that sat on the same (0, 14) spot as the spire,
## so the spire is the one summit hero; the clusters are cut 16 -> 8. No
## collider, ZapTarget, light, script or shadow is added; the spire, its
## colliders, its ray target, the wonder line and every pickup, pad, find,
## portal and walk line stay untouched. The old pale cube kerb is removed in
## _add_peaks_dress.


func _add_peaks_read_364() -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color.WHITE
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.88
	mat.metallic_specular = 0.10
	mat.rim_enabled = true
	mat.rim = 0.10
	mat.rim_tint = 0.40
	# 444: the spire is the one summit hero; the 364 crown at (0, 14) is retired.
	var crown_ok := false
	var crystal_mesh: Mesh = null
	var crystal_scene := load("res://assets/models/peaks-star-crystal.glb") as PackedScene
	if crystal_scene != null:
		var probe := crystal_scene.instantiate()
		if probe is MeshInstance3D and (probe as MeshInstance3D).mesh != null:
			crystal_mesh = (probe as MeshInstance3D).mesh
		else:
			for item in probe.find_children("*", "MeshInstance3D", true, false):
				var cm := item as MeshInstance3D
				if cm != null and cm.mesh != null:
					crystal_mesh = cm.mesh
					break
		probe.free()
	var spots: Array[Transform3D] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 0x3641
	# (x, z, scale). Every spot is clear of the pads, pattern board, stations,
	# friends, find, portal and worn way, and off the crown's corridor.
	# 444: 8 of the 16 cleared spots stay. 706: the two spots at |x| 4.2 beside
	# the spawn move out to the mid flanks, and all 8 clusters grow to 1.30..1.60
	# so they read as landmark crystals instead of small lane-edge props.
	# 751: the (-12.6, 5.6) cluster moves 2.5 m to (-13.8, 3.4); the scatter pine
	# at (-11.29, 5.88) stood between the lane and that stone and blocked the
	# lane-side walk. Same scale, same flank; the tree, lane and colliders stay.
	for spot: Array in [
		[-11.5, 20.5, 1.55], [11.3, 20.2, 1.60], [-12.8, 29.0, 1.45], [12.0, 27.0, 1.40],
		[-13.8, 3.4, 1.35], [12.8, 0.4, 1.35], [-8.6, -13.2, 1.35], [7.6, -19.5, 1.30],
	]:
		var cx: float = float(spot[0])
		var cz: float = float(spot[1])
		var sc: float = float(spot[2])
		var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(sc, sc * rng.randf_range(0.94, 1.06), sc))
		spots.append(Transform3D(basis, Vector3(cx, _dress_ground(cx, cz) - 0.02, cz)))
	if crystal_mesh != null and not spots.is_empty():
		_dress_multimesh("PeaksStarCrystals", crystal_mesh, spots, mat, [], false, self)
	else:
		push_error("Peaks read: missing peaks-star-crystal.glb")
	print("PEAKS_READ_364 crown=%s crystals=%d kerb_removed=29 (444: crown retired, 8 clusters)" % [str(crown_ok), spots.size()])


## The Words glade read darkest and flattest of the five zones on the look probe
## (0.118 structure, 70 colours against the Falls' 0.130/107): at dusk the whole
## field is one dark olive with a low-contrast path through it, and the near band
## measures the same as the middle. What it needs is not more light but bigger
## light-and-dark shapes in the zone's own colours: straw, coral, sand and gold.
##
## Six batched draws, no collider, nothing on the path, the trail lines, a grab
## stand, a pad trigger or the wind. The cleared spots are read from the island's
## own data, the way the Peaks dress does.
func _add_words_dress() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 0x1671
	words_dress = Node3D.new()
	words_dress.name = "WordsDress"
	add_child(words_dress)
	var keep: Array = []
	# 709: give the 11 story stops and the stage open ground around them.
	for spec: Dictionary in definition.stations + definition.puzzles:
		var at := AdventureContent.vec(spec.get("at", [0, 0, 0]))
		keep.append([at.x, at.z, 4.5])
	for friend: Dictionary in definition.get("friends", []):
		var at := AdventureContent.vec(friend.get("at", [0, 0, 0]))
		keep.append([at.x, at.z, 3.6])
	for portal: Dictionary in definition.get("portals", []):
		var at := AdventureContent.vec(portal.get("at", [0, 0, 0]))
		keep.append([at.x, at.z, 4.2])
	var mark: Dictionary = definition.get("landmark", {})
	if mark.has("at"):
		var mark_at := AdventureContent.vec(mark.at)
		keep.append([mark_at.x, mark_at.z, 7.0])
	var free_spot := func(x: float, z: float) -> bool:
		for spot: Array in keep:
			if Vector2(x - float(spot[0]), z - float(spot[1])).length() < float(spot[2]):
				return false
		# The worn way in: a child walks it at dusk and reads the boards from it.
		if absf(x) < 3.0 and z > 8.0 and z < 35.0:
			return false
		return true
	var grass_a := AdventureContent.color(int(definition.palette.get("grassA", 0x9BAE6A)))
	var grass_c := AdventureContent.color(int(definition.palette.get("grassC", 0xC9C78C)))
	var edge := AdventureContent.color(int(definition.palette.get("edge", 0xE9C08A)))
	var trunk := AdventureContent.color(int(definition.palette.get("trunk", 0xA9744F)))
	var leaf := AdventureContent.color(int(definition.palette.get("leaf", 0xFF9A76)))
	var leaf_alt := AdventureContent.color(int(definition.palette.get("leafAlt", 0xFFC48F)))
	var gold := AdventureContent.color(int(definition.palette.get("crystal", 0xFFE08A)))
	# 1. Straw clumps. At dusk the ground is one value; pale straw tussocks are the
	#    cheapest thing that breaks it, and they belong to the zone's own grass.
	var clump_material := StandardMaterial3D.new()
	clump_material.albedo_color = Color.WHITE
	clump_material.vertex_color_use_as_albedo = true
	clump_material.roughness = 1.0
	var clumps: Array[Transform3D] = []
	var clump_colors: Array[Color] = []
	# 709: the near-lane straw drifts move out to the flanks (|x| 10.5-13.2)
	# and thin to about 100 big tussocks, so the arrival frame opens up.
	for drift: Array in [
		[-10.5, 31.5, 2.4, 30], [10.8, 31.8, 2.4, 28],
		[-13.0, 25.5, 2.6, 28], [13.2, 25.0, 2.6, 26],
		[-12.5, 18.5, 2.4, 26], [12.8, 18.0, 2.4, 24],
		[-11.0, 39.0, 2.6, 20], [11.2, 39.2, 2.6, 20],
	]:
		var centre := Vector2(float(drift[0]), float(drift[1]))
		var radius: float = float(drift[2])
		for i in int(drift[3]) / 2:
			var x: float = centre.x + rng.randf_range(-radius, radius)
			var z: float = centre.y + rng.randf_range(-radius, radius)
			if not free_spot.call(x, z):
				continue
			# Bigger than the Falls' clumps: at dusk a 1.5 m tuft is a smudge, and
			# the measure samples 32x18 cells across the whole frame.
			var size := rng.randf_range(1.9, 2.9)
			var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(size * 1.15, size * rng.randf_range(0.95, 1.25), size * 1.15))
			clumps.append(Transform3D(basis, Vector3(x, _dress_ground(x, z) + 0.005, z)))
			clump_colors.append(grass_c.lerp(Color("#ffffff"), rng.randf_range(0.34, 0.60)).lerp(edge, rng.randf_range(0.0, 0.18)))
	if not clumps.is_empty():
		_dress_multimesh("WordsDressGrass", Scenery.grass_clump_mesh(rng), clumps, clump_material, clump_colors, false, words_dress)
	# 2. Coral bushes: the zone's leaf colour as one solid blob each, so the middle
	#    band gets a warm shape instead of another shade of green.
	var bushes: Array[Transform3D] = []
	var bush_colors: Array[Color] = []
	# 709: six coral/sage bushes on the outer flanks instead of twelve along the lane.
	for bush: Array in [
		[-12.5, 29.5, 1.2], [12.6, 29.2, 1.15], [-13.4, 21.0, 1.25], [13.8, 21.5, 1.2],
		[-10.0, 9.0, 1.25], [10.4, 7.0, 1.2],
	]:
		var bx: float = float(bush[0])
		var bz: float = float(bush[1])
		if not free_spot.call(bx, bz):
			continue
		var size: float = float(bush[2])
		var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(size, size * rng.randf_range(0.62, 0.80), size))
		bushes.append(Transform3D(basis, Vector3(bx, _dress_ground(bx, bz) + size * 0.30, bz)))
		# Every third bush is the zone's own light sage: coral and sage together
		# give the middle band two hues instead of a warm wash, at no extra draw.
		bush_colors.append(grass_a if bushes.size() % 3 == 0 else leaf.lerp(leaf_alt, rng.randf_range(0.0, 1.0)))
	if not bushes.is_empty():
		var bush_mesh := SphereMesh.new()
		bush_mesh.radius = 0.5
		bush_mesh.height = 1.0
		bush_mesh.radial_segments = 7
		bush_mesh.rings = 4
		var bush_material := StandardMaterial3D.new()
		bush_material.albedo_color = Color.WHITE
		bush_material.vertex_color_use_as_albedo = true
		bush_material.roughness = 0.85
		_dress_multimesh("WordsDressBushes", bush_mesh, bushes, bush_material, bush_colors, false, words_dress)
	# 3. 362: the pale cube kerb that filled every trail was the shared edge-block
	#    family the Grove also carried; it read as scattered sugar cubes across
	#    the glade. The way now has its own family: smooth, low, round "song
	#    pebbles" in the zone's coral, cream, gold, sage and teal. Same lines and
	#    same rng draws as before, so every later batch keeps its place.
	var kerb: Array[Transform3D] = []
	var kerb_colors: Array[Color] = []
	var pebble_palette: Array[Color] = [
		leaf, edge.lerp(Color("#ffffff"), 0.55), gold.lerp(Color("#ffffff"), 0.22),
		Color("#9fbf7a"), Color("#6fb8a8"),
	]
	for side: float in [-1.0, 1.0]:
		var kerb_z := 24.6
		while kerb_z < 34.0:
			var kerb_x: float = side * 3.35 + rng.randf_range(-0.12, 0.12)
			if free_spot.call(kerb_x, kerb_z):
				var size := rng.randf_range(0.30, 0.40)
				var yaw := rng.randf_range(-0.30, 0.30)
				var lift := rng.randf_range(0.8, 1.1)
				var basis := Basis(Vector3.UP, yaw).scaled(Vector3(size * 1.55, size * 0.42 * lift, size * 1.15))
				kerb.append(Transform3D(basis, Vector3(kerb_x, _dress_ground(kerb_x, kerb_z) + 0.04, kerb_z)))
				kerb_colors.append(pebble_palette[kerb.size() % pebble_palette.size()])
			kerb_z += rng.randf_range(0.58, 0.72)
	if not kerb.is_empty():
		var kerb_mesh := SphereMesh.new()
		kerb_mesh.radius = 0.5
		kerb_mesh.height = 1.0
		kerb_mesh.radial_segments = 10
		kerb_mesh.rings = 5
		var kerb_material := StandardMaterial3D.new()
		kerb_material.albedo_color = Color.WHITE
		kerb_material.vertex_color_use_as_albedo = true
		kerb_material.roughness = 0.82
		_dress_multimesh("WordsDressPebbles", kerb_mesh, kerb, kerb_material, kerb_colors, false, words_dress)
	# 4. 709: the 12 glade boulders (including all six dark entry boulders) are
	#    deleted. The far-band WordsTrailBoulders still carry dark value out on
	#    the long walks; nothing dark sits on the arrival lane or inside the glade.
	# 5. Blooms in the zone's gold and peach: small warm points in the dark field.
	#    709: thinned and moved out from |x| 4.5-9.5 to |x| 10.5-13.
	var blooms: Array[Transform3D] = []
	var bloom_colors: Array[Color] = []
	for bloom: Array in [
		[-10.5, 30.5, 1.8, 6, gold], [10.8, 30.8, 1.8, 6, leaf_alt],
		[-11.5, 24.5, 1.6, 6, gold], [11.8, 24.0, 1.6, 6, leaf_alt],
		[-12.8, 18.0, 1.5, 6, leaf_alt], [13.0, 17.5, 1.5, 6, gold],
	]:
		var centre := Vector2(float(bloom[0]), float(bloom[1]))
		var radius: float = float(bloom[2])
		var tint: Color = bloom[4]
		for i in int(bloom[3]):
			var x: float = centre.x + rng.randf_range(-radius, radius)
			var z: float = centre.y + rng.randf_range(-radius, radius)
			if not free_spot.call(x, z):
				continue
			var size := rng.randf_range(2.1, 2.9)
			var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(size, size, size))
			blooms.append(Transform3D(basis, Vector3(x, _dress_ground(x, z) + 0.01, z)))
			bloom_colors.append(tint.lerp(Color("#ffffff"), rng.randf_range(0.12, 0.36)))
	# One drift of pale lilac: the glade's dusk sky is rose and warm, so a cool
	# bloom is the one hue the field does not already carry.
	for i in 6:
		var lx := -11.0 + rng.randf_range(-1.4, 1.4)
		var lz := 26.5 + rng.randf_range(-1.4, 1.4)
		if not free_spot.call(lx, lz):
			continue
		var size := rng.randf_range(2.0, 2.7)
		var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(size, size, size))
		blooms.append(Transform3D(basis, Vector3(lx, _dress_ground(lx, lz) + 0.01, lz)))
		bloom_colors.append(Color("#b9a8ff").lerp(Color("#ffffff"), rng.randf_range(0.10, 0.30)))
	# 185, lever 1: the cool quarter. The glade's hues were olive, straw, coral,
	# sand and gold — all inside one warm sixth of the wheel — and the arrival
	# frame held 73 distinct 4-bit colours where the Falls holds 111. Three
	# drifts (mint #8fd9c8, sky #8fb8e8, violet #b49ae0) put the missing cool
	# third into the bloom batch: same one draw, no new collider, no new light.
	for cool: Array in [
		[-11.5, 32.0, 1.4, 5, Color("#8fd9c8")],
		[11.8, 32.2, 1.4, 5, Color("#8fb8e8")],
		[-10.0, 21.5, 1.4, 5, Color("#b49ae0")],
	]:
		var cool_centre := Vector2(float(cool[0]), float(cool[1]))
		var cool_radius: float = float(cool[2])
		var cool_tint: Color = cool[4]
		for i in int(cool[3]):
			var cx: float = cool_centre.x + rng.randf_range(-cool_radius, cool_radius)
			var cz: float = cool_centre.y + rng.randf_range(-cool_radius, cool_radius)
			if not free_spot.call(cx, cz):
				continue
			var cool_size := rng.randf_range(2.0, 2.7)
			var cool_basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(cool_size, cool_size, cool_size))
			blooms.append(Transform3D(cool_basis, Vector3(cx, _dress_ground(cx, cz) + 0.01, cz)))
			bloom_colors.append(cool_tint.lerp(Color("#ffffff"), rng.randf_range(0.08, 0.26)))
	if not blooms.is_empty():
		_dress_multimesh("WordsDressBlooms", Scenery.flower_clump_mesh(), blooms, clump_material, bloom_colors, false, words_dress)
	# 6. Page stones: five tall sand slabs standing off the path. The glade is a
	#    place about words, so the tall stones read as its own furniture.
	var posts: Array[Transform3D] = []
	# 709: the page stone at (-16.4, 20) stood 4.3 m from the words-sound stop;
	# the wider stop clearing skips it, so four tall slabs stand on the outer flanks.
	for post: Array in [
		[-11.6, 34.0, 2.3], [11.8, 34.6, 2.1],
		[-20.0, 28.0, 2.8], [20.0, 22.0, 2.5],
	]:
		var px: float = float(post[0])
		var pz: float = float(post[1])
		if not free_spot.call(px, pz):
			continue
		var tall: float = float(post[2])
		var basis := Basis(Vector3.UP, rng.randf_range(-0.35, 0.35)).scaled(Vector3(rng.randf_range(0.55, 0.75), tall, rng.randf_range(0.40, 0.55)))
		posts.append(Transform3D(basis, Vector3(px, _dress_ground(px, pz) + tall * 0.46, pz)))
	if not posts.is_empty():
		var post_mesh := BoxMesh.new()
		post_mesh.size = Vector3(1.0, 1.0, 1.0)
		_dress_multimesh("WordsDressPosts", post_mesh, posts, Scenery.material(edge.lerp(gold, 0.18), 0.35), [], true, words_dress)
	# 7. Story lanterns: six short posts with a warm orb, standing off the path at
	#    the two edges of the glade. At dusk a lit orb is the only thing in the
	#    frame as bright as the sky, and the zone already carries small lights, so
	#    this reads as the glade being lit for company, not as a new mechanic.
	# 709: four orb lanterns on the outer flanks instead of six hugging the lane
	# at |x| 4.4-5.4; the z 26.6 pair is removed.
	var lantern_grounds: Array[Vector3] = []
	for spot: Array in [[-8.2, 32.0], [8.4, 32.2], [-8.6, 22.0], [9.0, 21.6]]:
		var lx: float = float(spot[0])
		var lz: float = float(spot[1])
		if not free_spot.call(lx, lz):
			continue
		lantern_grounds.append(Vector3(lx, _dress_ground(lx, lz), lz))
	var lantern_posts: Array[Transform3D] = []
	var lantern_orbs: Array[Transform3D] = []
	for at: Vector3 in lantern_grounds:
		var tall := rng.randf_range(1.35, 1.55)
		lantern_posts.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(0.17, tall, 0.17)), at + Vector3(0, tall * 0.5, 0)))
		lantern_orbs.append(Transform3D(Basis().scaled(Vector3.ONE * rng.randf_range(0.9, 1.05)), at + Vector3(0, tall + 0.30, 0)))
	if not lantern_posts.is_empty():
		var post_box := BoxMesh.new()
		post_box.size = Vector3(1.0, 1.0, 1.0)
		_dress_multimesh("WordsDressLanternPosts", post_box, lantern_posts, Scenery.material(trunk, 0.45), [], true, words_dress)
		var orb := SphereMesh.new()
		orb.radius = 0.38
		orb.height = 0.76
		orb.radial_segments = 10
		orb.rings = 6
		var glow := StandardMaterial3D.new()
		glow.albedo_color = gold.lerp(Color("#ffffff"), 0.35)
		glow.emission_enabled = true
		glow.emission = gold
		glow.emission_energy_multiplier = 1.4
		_dress_multimesh("WordsDressLanternOrbs", orb, lantern_orbs, glow, [], false, words_dress)
	# 185, lever 2: the hue band. A bloom is 0.4 m across and the measure samples
	# 576 points, so three cool drifts moved the arrival frame by one colour. Ten
	# boulders 1.1-1.8 m across, 4-7 m off the worn way, carry four hues in one
	# batch (sage #9BAE6A, coral #FF9A76, teal #6FB8A8, gold #FFE08A) so the eye
	# and the sampler both get hues at a size the frame can hold.
	var band_spots: Array[Transform3D] = []
	var band_colors: Array[Color] = []
	var band_hues: Array[Color] = [grass_a, leaf, Color("#6fb8a8"), gold]
	# 709: four larger hue stones on the outer flanks keep the colour accents and
	# drop the six lane-side stones that crowded the way and the start lanterns.
	for spot: Array in [
		[-15.5, 30.5, 1.7], [15.8, 30.0, 1.65], [-12.8, 6.0, 1.45], [12.8, 5.5, 1.4],
	]:
		var bx: float = float(spot[0])
		var bz: float = float(spot[1])
		if not free_spot.call(bx, bz):
			continue
		var size: float = float(spot[2])
		var basis := Basis(Vector3.UP, rng.randf() * TAU)
		basis = basis.scaled(Vector3(size, size * rng.randf_range(0.72, 0.92), size))
		band_spots.append(Transform3D(basis, Vector3(bx, _dress_ground(bx, bz) - 0.12, bz)))
		band_colors.append(band_hues[band_spots.size() % band_hues.size()])
	if not band_spots.is_empty():
		var band_material := StandardMaterial3D.new()
		band_material.albedo_color = Color.WHITE
		band_material.vertex_color_use_as_albedo = true
		band_material.roughness = 0.92
		_dress_multimesh("WordsDressHueStones", Scenery.boulder_mesh(rng), band_spots, band_material, band_colors, true, words_dress)
	# 188, lever 1 (hue patches in the big fields): built, measured and reverted.
	#    Two 8-9 m grounded ring meshes at the same value (#a8c0a6 cool, #d9c68e
	#    warm) gave the arrival stand +4 colours (77 -> 81) and cost the page-stone
	#    stand one, and the cool one read as a grey disc lying on the field in the
	#    still, not as a change in the straw. It did not earn its place, so the
	#    patches are gone. Any future field-hue lever has to come from the terrain's
	#    own vertex colours, not from a mesh laid over it.
	print("WORDS_DRESS clumps=%d bushes=%d kerb=%d blooms=%d posts=%d hue=%d lanterns=%d" % [
		clumps.size(), bushes.size(), kerb.size(), blooms.size(), posts.size(), band_spots.size(), lantern_orbs.size(),
	])


## 212: the glade is dressed only where the child arrives. 167 and 185 furnished
## the bowl from z 7 to z 36 and stopped there, so the other 70 m of the zone —
## the four long trails out of the stage and the far bands — is one green field
## with a brown band through it. Walked, that reads as: 0 pieces of ground
## furniture within 14 m at (1, -11) and at (0, -28), and a frame at (15, -1) of
## 0.111 structure, 46 colours where the arrival holds 0.135/83.
##
## This carries the arrival's own furniture down those walks: the pale kerb, the
## straw banks, the standing page stones and a lit paper lantern at the middle of
## each long walk to head for. Everything is in the zone's palette, everything
## hangs under `words_dress` so one hide covers it, and nothing here has a
## collider: the walkable ground is exactly the ground it was.
func _add_words_trails() -> void:
	if not is_instance_valid(words_dress):
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 0x2129
	var stage := Vector2.ZERO
	var landmark: Dictionary = definition.get("landmark", {})
	if landmark.has("at"):
		stage = Vector2(float(landmark.at[0]), float(landmark.at[2]))
	# Every other thing the child can stand on or zap, read from the island's own
	# data, so a lantern is never built inside a station, a friend or a find.
	var keep: Array = []
	for spec: Dictionary in definition.stations + definition.puzzles:
		var at := AdventureContent.vec(spec.get("at", [0, 0, 0]))
		keep.append([at.x, at.z, 4.2])
	for friend: Dictionary in definition.get("friends", []):
		var at := AdventureContent.vec(friend.get("at", [0, 0, 0]))
		keep.append([at.x, at.z, 3.4])
	for portal: Dictionary in definition.get("portals", []):
		var at := AdventureContent.vec(portal.get("at", [0, 0, 0]))
		keep.append([at.x, at.z, 4.4])
	for secret: Dictionary in definition.get("secrets", []):
		if secret.has("at"):
			var at := AdventureContent.vec(secret.at)
			keep.append([at.x, at.z, 2.4])
	var clear := func(x: float, z: float) -> bool:
		for spot: Array in keep:
			if Vector2(x - float(spot[0]), z - float(spot[1])).length() < float(spot[2]):
				return false
		# The worn way: the same line 167 keeps open at dusk.
		if absf(x) < 3.0 and z > 8.0 and z < 35.0:
			return false
		return true
	# The bowl the earlier passes furnished. This pass leaves it alone apart from
	# the arrival frame pass (retired in 441 along with its gate, dark boulders and canopy).
	var furnished := func(x: float, z: float) -> bool:
		return z > 6.5 and absf(x) < 17.0
	# The glade's own trails, as the path builder draws them: the stage to every
	# station and puzzle. The near ones are inside the bowl and are skipped.
	var routes: Array = []
	var specs: Array = []
	specs.append_array(definition.stations)
	specs.append_array(definition.puzzles)
	for spec: Dictionary in specs:
		var at := AdventureContent.vec(spec.get("at", [0, 0, 0]))
		var to := Vector2(at.x, at.z)
		var span := stage.distance_to(to)
		if span < 18.0:
			continue
		var direction := (to - stage) / span
		routes.append({
			"to": to, "span": span, "direction": direction,
			"across": Vector2(-direction.y, direction.x),
		})
	var grass_c := AdventureContent.color(int(definition.palette.get("grassC", 0xC9C78C)))
	var edge := AdventureContent.color(int(definition.palette.get("edge", 0xE9C08A)))
	var trunk := AdventureContent.color(int(definition.palette.get("trunk", 0xA9744F)))
	var gold := AdventureContent.color(int(definition.palette.get("crystal", 0xFFE08A)))
	var clump_material := StandardMaterial3D.new()
	clump_material.albedo_color = Color.WHITE
	clump_material.vertex_color_use_as_albedo = true
	clump_material.roughness = 1.0
	var clump_mesh: ArrayMesh = Scenery.grass_clump_mesh(rng)
	# 1. The kerb, continued. The arrival has its pale set stones on both sides of
	#    the way; past the bowl the way had no edge at all, which is most of what
	#    made the far frames read as a sheet.
	var kerb: Array[Transform3D] = []
	var kerb_colors: Array[Color] = []
	var pebble_palette: Array[Color] = [
		AdventureContent.color(int(definition.palette.get("leaf", 0xFF9A76))),
		edge.lerp(Color("#ffffff"), 0.55),
		gold.lerp(Color("#ffffff"), 0.22),
		Color("#9fbf7a"), Color("#6fb8a8"),
	]
	# The trails fan out from the stage, so four of them run within a few degrees
	# of each other and their kerbs would draw parallel rows of stones across the
	# open field. Longest first, and a route keeps only if it is a new arm: the
	# walk then reads as paths, not as a gravel scatter.
	var longest := routes.duplicate()
	longest.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.span) > float(b.span))
	var arms: Array = []
	for route: Dictionary in longest:
		var direction: Vector2 = route.direction
		var fresh := true
		for arm: Vector2 in arms:
			if direction.dot(arm) > 0.90:
				fresh = false
				break
		if fresh:
			arms.append(direction)
			for side: float in [-1.0, 1.0]:
				var along := 0.0
				while along < float(route.span):
					var centre := stage + direction * along
					# 441 look cut: one pebble every 2.3-2.9 m instead of 1.15-1.45 m.
					along += rng.randf_range(2.30, 2.90)
					var point := centre + (route.across as Vector2) * side * rng.randf_range(2.45, 2.85)
					if furnished.call(point.x, point.y) or not clear.call(point.x, point.y):
						continue
					var size := rng.randf_range(0.32, 0.44)
					var yaw := rng.randf_range(-0.35, 0.35)
					var lift := rng.randf_range(0.8, 1.1)
					var basis := Basis(Vector3.UP, yaw).scaled(Vector3(size * 1.55, size * 0.42 * lift, size * 1.15))
					kerb.append(Transform3D(basis, Vector3(point.x, _dress_ground(point.x, point.y) + 0.04, point.y)))
					kerb_colors.append(pebble_palette[kerb.size() % pebble_palette.size()])
	# 2. Straw banks on the same walks, and drifts out in the far bands away from
	#    any trail, so the floor is not one value whichever way the child turns.
	var straw: Array[Transform3D] = []
	var straw_colors: Array[Color] = []
	var add_straw := func(x: float, z: float) -> void:
		var piece := rng.randf_range(1.5, 2.4)
		var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(piece * 1.1, piece * rng.randf_range(0.95, 1.25), piece * 1.1))
		straw.append(Transform3D(basis, Vector3(x, _dress_ground(x, z) + 0.005, z)))
		straw_colors.append(grass_c.lerp(Color("#ffffff"), rng.randf_range(0.30, 0.55)).lerp(edge, rng.randf_range(0.0, 0.18)))
	for route: Dictionary in routes:
		var span: float = route.span
		var across: Vector2 = route.across
		# 709: 441 thinned trail straw once (418 -> 222); thin it again and hold it
		# 2.6-7.0 m off the walks so each stop approach reads as open ground.
		for i in 12:
			var centre := stage + (route.direction as Vector2) * rng.randf_range(0.0, span)
			var point := centre + across * rng.randf_range(2.6, 7.0) * (1.0 if rng.randf() < 0.5 else -1.0)
			if furnished.call(point.x, point.y) or not clear.call(point.x, point.y):
				continue
			add_straw.call(point.x, point.y)
	for drift: Array in [
		[-25.0, -6.0, 3.4, 8], [25.0, -5.0, 3.4, 8], [-11.0, -30.0, 3.0, 7],
		[13.0, -31.0, 3.0, 7], [-32.0, 8.0, 3.2, 6], [33.0, 4.0, 3.2, 6],
	]:
		var centre := Vector2(float(drift[0]), float(drift[1]))
		var radius: float = float(drift[2])
		for i in int(drift[3]):
			var x: float = centre.x + rng.randf_range(-radius, radius)
			var z: float = centre.y + rng.randf_range(-radius, radius)
			if furnished.call(x, z) or not clear.call(x, z):
				continue
			add_straw.call(x, z)
	if not straw.is_empty():
		_dress_multimesh("WordsTrailStraw", clump_mesh, straw, clump_material, straw_colors, false, words_dress)
	if not kerb.is_empty():
		var kerb_mesh := SphereMesh.new()
		kerb_mesh.radius = 0.5
		kerb_mesh.height = 1.0
		kerb_mesh.radial_segments = 10
		kerb_mesh.rings = 5
		var kerb_material := StandardMaterial3D.new()
		kerb_material.albedo_color = Color.WHITE
		kerb_material.vertex_color_use_as_albedo = true
		kerb_material.roughness = 0.82
		_dress_multimesh("WordsTrailPebbles", kerb_mesh, kerb, kerb_material, kerb_colors, false, words_dress)
	# 3. Boulders out in the far bands: a dark value at eye level, so the flat green
	#    has something to sit against and the horizon is not a clean line.
	var boulders: Array[Transform3D] = []
	for rock: Array in [
		[-18.0, 2.0, 1.5], [19.0, 1.0, 1.4], [-9.0, -32.0, 1.6], [11.0, -33.0, 1.5],
		[-36.0, -10.0, 1.8], [27.0, -11.0, 1.7], [-31.0, 24.0, 1.3], [32.0, 18.0, 1.3],
		[-16.0, 8.0, 1.2], [16.0, 6.0, 1.2], [4.0, -30.0, 1.1], [-5.0, -18.0, 1.0],
	]:
		var cx: float = float(rock[0])
		var cz: float = float(rock[1])
		if furnished.call(cx, cz) or not clear.call(cx, cz):
			continue
		var size: float = float(rock[2])
		var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(size, size * rng.randf_range(0.8, 1.0), size))
		boulders.append(Transform3D(basis, Vector3(cx, _dress_ground(cx, cz) - 0.10, cz)))
	if not boulders.is_empty():
		_dress_multimesh("WordsTrailBoulders", Scenery.boulder_mesh(rng), boulders, Scenery.material(trunk.lerp(edge, 0.30), 0.40), [], false, words_dress)
	# 4. Page stones standing in the far half, two of them 3 m tall: the arrival has
	#    its tall slabs, and far out they are the only verticals between the treeline
	#    and the sky.
	var posts: Array[Transform3D] = []
	for post: Array in [
		[-20.0, 11.0, 2.9], [21.0, 12.0, 2.7], [-14.0, -33.0, 2.4], [15.0, -34.0, 2.3],
		[-30.0, -2.0, 2.6], [30.0, 6.0, 3.0], [-6.0, -24.0, 2.0],
	]:
		var px: float = float(post[0])
		var pz: float = float(post[1])
		if furnished.call(px, pz) or not clear.call(px, pz):
			continue
		var tall: float = float(post[2])
		var basis := Basis(Vector3.UP, rng.randf_range(-0.35, 0.35)).scaled(Vector3(rng.randf_range(0.55, 0.75), tall, rng.randf_range(0.40, 0.55)))
		posts.append(Transform3D(basis, Vector3(px, _dress_ground(px, pz) + tall * 0.46, pz)))
	if not posts.is_empty():
		var post_mesh := BoxMesh.new()
		post_mesh.size = Vector3(1.0, 1.0, 1.0)
		_dress_multimesh("WordsTrailPosts", post_mesh, posts, Scenery.material(edge.lerp(gold, 0.18), 0.35), [], true, words_dress)
	# 5. One lit paper lantern at the middle of each long walk. This is the arrival's
	#    warm language at the size the far bank uses, built through the one lantern
	#    builder so there is a single post, globe, cage and warm paper in the game.
	#    It is the thing to walk toward on a stretch that had nothing.
	var lanterns := 0
	var lights := 0
	# 709: the path lantern moved from fraction 0.60 to 0.80 so it no longer stands
	# in the words-sound stop approach view (it is now 7.2 m from the words-path
	# stop and 10.2 m from words-sound, clear of the frame).
	var lantern_routes: Array = [[0.50, 1.0], [0.58, -1.0], [0.54, 1.0], [0.80, -1.0]]
	for i in mini(lantern_routes.size(), routes.size()):
		var route: Dictionary = routes[routes.size() - 1 - i]
		var point: Vector2 = stage + (route.direction as Vector2) * float(route.span) * float(lantern_routes[i][0]) + (route.across as Vector2) * 3.4 * float(lantern_routes[i][1])
		if furnished.call(point.x, point.y) or not clear.call(point.x, point.y):
			continue
		var holder := Node3D.new()
		holder.name = "WordsTrailLantern%d" % lanterns
		holder.position = Vector3(point.x, _dress_ground(point.x, point.y), point.y)
		holder.rotation.y = rng.randf_range(-0.3, 0.3)
		words_dress.add_child(holder)
		var wood := PaperLantern.wood()
		var brass := PaperLantern.brass()
		PaperLantern.post(holder, 2.35, 0.10, Vector3.ZERO, wood, brass, 0.32)
		PaperLantern.globe(holder, 0.40, Vector3(0, 2.02, 0), PaperLantern.warm_paper(0.62), 1.16)
		PaperLantern.cage(holder, 0.42, 0.92, Vector3(0, 2.02, 0), brass, 0.033, 0.15)
		var glow := OmniLight3D.new()
		glow.light_color = Color("#ffd489")
		glow.light_energy = 1.9
		glow.omni_range = 8.5
		glow.shadow_enabled = false
		glow.position = Vector3(0, 2.02, 0)
		holder.add_child(glow)
		lights += 1
		lanterns += 1
	print("WORDS_TRAILS routes=%d kerb=%d straw=%d boulders=%d posts=%d lanterns=%d lights=%d" % [
		routes.size(), kerb.size(), straw.size(), boulders.size(), posts.size(), lanterns, lights,
	])


## 362: the Words look pass. The glade's stage was a small box behind a wider
## gate and its trails were edged with the shared pale cube kerb. This adds one
## aimable landmark on the walking line — a grand storybook theatre arch that
## frames the existing stage, built by tools/blender/build_words_theatre.py —
## plus the glade's own prop family no other zone has: strings of festival
## bunting on tall poles along the way in. The stage, its colliders, ray target,
## pennant and wonder line are untouched. Everything here is decoration with no
## collider, ZapTarget, light, script or per-frame work.
func _add_words_read_362() -> void:
	if not is_instance_valid(words_dress):
		return
	var base := _ground_at(0.0, 14.0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color.WHITE
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.88
	mat.metallic_specular = 0.10
	mat.rim_enabled = true
	mat.rim = 0.10
	mat.rim_tint = 0.40
	var arch_scene := load("res://assets/models/words-storysong-arch.glb") as PackedScene
	var arch_ok := false
	if arch_scene != null:
		var arch := arch_scene.instantiate() as Node3D
		arch.name = "WordsStoryArch"
		arch.position = Vector3(0.0, base, 14.0)
		# 0.80 keeps the whole crest inside the arrival chase-camera frame with
		# margin while the arch still rises to 8.66 m and spans 8.28 m, wider and
		# nearly three times taller than the 7.5 m by 3.1 m gate in front of it.
		arch.scale = Vector3.ONE * 0.80
		words_dress.add_child(arch)
		for item in _mesh_nodes(arch):
			item.material_override = mat
			item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		arch_ok = true
	var trunk := AdventureContent.color(int(definition.palette.get("trunk", 0xA9744F)))
	var edge := AdventureContent.color(int(definition.palette.get("edge", 0xE9C08A)))
	var leaf := AdventureContent.color(int(definition.palette.get("leaf", 0xFF9A76)))
	var gold := AdventureContent.color(int(definition.palette.get("crystal", 0xFFE08A)))
	# Bunting poles: two just inside the gate either side of the way in, two
	# outside the gate posts, and two beside the theatre wings. All six are
	# clear of the worn way and the gate posts.
	# 441 look cut: one span of bunting across the way, on the two inner poles.
	var pole_specs := [
		[Vector2(-4.4, 23.0), 4.9], [Vector2(4.4, 23.0), 4.9],
	]
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.06
	pole_mesh.bottom_radius = 0.085
	pole_mesh.height = 1.0
	pole_mesh.radial_segments = 8
	var pole_material := Scenery.material(edge.lerp(trunk, 0.30), 0.35)
	var pole_spots: Array[Transform3D] = []
	var tops: Array[Vector3] = []
	for spec: Array in pole_specs:
		var p: Vector2 = spec[0]
		var tall: float = float(spec[1])
		var ground := _dress_ground(p.x, p.y)
		pole_spots.append(Transform3D(Basis().scaled(Vector3(1.0, tall, 1.0)), Vector3(p.x, ground + tall * 0.5, p.y)))
		tops.append(Vector3(p.x, ground + tall, p.y))
	_dress_multimesh("WordsBuntingPoles", pole_mesh, pole_spots, pole_material, [], false, words_dress)
	var knob_mesh := SphereMesh.new()
	knob_mesh.radius = 0.15
	knob_mesh.height = 0.30
	knob_mesh.radial_segments = 8
	knob_mesh.rings = 4
	var knob_material := StandardMaterial3D.new()
	knob_material.albedo_color = gold.lerp(Color("#ffffff"), 0.30)
	knob_material.emission_enabled = true
	knob_material.emission = gold
	knob_material.emission_energy_multiplier = 1.1
	var knob_spots: Array[Transform3D] = []
	for top: Vector3 in tops:
		knob_spots.append(Transform3D(Basis(), top + Vector3(0, 0.06, 0)))
	_dress_multimesh("WordsBuntingKnobs", knob_mesh, knob_spots, knob_material, [], false, words_dress)

	# Spans: a cross-line over the way between the two inner poles, a long line
	# from each theatre tower to its inner pole, a short line to each outer pole,
	# and a short line from each tower shoulder to the pole by its wing.
	var spans := [
		[tops[0], tops[1], 0.65],
	]
	var rope_mesh := CylinderMesh.new()
	rope_mesh.top_radius = 0.022
	rope_mesh.bottom_radius = 0.022
	rope_mesh.height = 1.0
	rope_mesh.radial_segments = 5
	var rope_spots: Array[Transform3D] = []
	var flag_mesh := PrismMesh.new()
	flag_mesh.size = Vector3(0.34, 0.42, 0.035)
	flag_mesh.left_to_right = 0.5
	var flag_material := StandardMaterial3D.new()
	flag_material.albedo_color = Color.WHITE
	flag_material.vertex_color_use_as_albedo = true
	flag_material.roughness = 0.90
	flag_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	var flag_spots: Array[Transform3D] = []
	var flag_colors: Array[Color] = []
	var flag_palette: Array[Color] = [
		leaf, gold, Color("#fff2d0"), Color("#9fbf7a"), Color("#6fb8a8"), Color("#c2a6f0"),
	]
	for span: Array in spans:
		var a: Vector3 = span[0]
		var b: Vector3 = span[1]
		var sag: float = float(span[2])
		var flat_len := Vector2(b.x - a.x, b.z - a.z).length()
		var steps := maxi(4, int(round(flat_len / 0.36)))
		var prev := a
		for j in range(1, steps + 1):
			var t := float(j) / float(steps)
			var here := a.lerp(b, t) - Vector3(0.0, sag * 4.0 * t * (1.0 - t), 0.0)
			var mid := (prev + here) * 0.5
			var d := here - prev
			if d.length() > 0.001:
				rope_spots.append(Transform3D(Basis(Quaternion(Vector3.UP, d.normalized())).scaled(Vector3(1.0, maxf(d.length(), 0.01), 1.0)), mid))
			prev = here
			if j < steps:
				var dir := Vector3(b.x - a.x, 0.0, b.z - a.z)
				if dir.length() > 0.01:
					var x_axis := dir.normalized()
					var y_axis := -Vector3.UP
					var z_axis := x_axis.cross(y_axis)
					var basis := Basis(x_axis, y_axis, z_axis)
					flag_spots.append(Transform3D(basis, here - Vector3(0.0, 0.215, 0.0)))
					flag_colors.append(flag_palette[flag_spots.size() % flag_palette.size()])
	_dress_multimesh("WordsBuntingRopes", rope_mesh, rope_spots, pole_material, [], false, words_dress)
	_dress_multimesh("WordsBuntingFlags", flag_mesh, flag_spots, flag_material, flag_colors, false, words_dress)
	var pebbles := 0
	for nm in ["WordsDressPebbles", "WordsTrailPebbles"]:
		var node: Node = find_child(nm, true, false)
		if node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh != null:
			pebbles += (node as MultiMeshInstance3D).multimesh.instance_count
	print("WORDS_READ_362 arch=%s poles=%d ropes=%d flags=%d pebbles=%d" % [
		str(arch_ok), pole_spots.size(), rope_spots.size(), flag_spots.size(), pebbles,
	])


## The perch at (14, 24) is where the wind column pays the climb, and it is in
## the Falls, not the Peaks: a child on it looks out over the Falls' middle. It
## read as a bare grey block with one pale lip. Three pieces make it a place:
## a ring of pale corbels under the lip, which is an edge seen from the ground and
## from the air; a pale landing disc on the moss, so the top reads as a spot and
## not as a roof; and a beacon pole on the ground beside the tower, tall enough to
## point the way from across the middle. All decoration: nothing here has a
## collider, so landing on the cap and walking off it behave as they did.
func _add_perch_dress() -> void:
	if not is_instance_valid(wind_perch):
		return
	const HEIGHT := 6.4
	var at: Vector3 = wind_perch.position
	var edge := AdventureContent.color(int(definition.palette.get("edge", 0xE4CF98)))
	var trunk := AdventureContent.color(int(definition.palette.get("trunk", 0x7D6A58)))
	var pale := Scenery.material(edge.lerp(trunk, 0.10), 0.10)
	var mint := Scenery.material(AdventureContent.color(int(definition.palette.get("grassC", 0xA9C08A))).lerp(Color("#ffffff"), 0.18), 0.30)
	perch_dress = Node3D.new()
	perch_dress.name = "PerchDress"
	perch_dress.position = at
	add_child(perch_dress)
	var rng := RandomNumberGenerator.new()
	rng.seed = 0x1662
	# The corbel ring: sixteen stones hanging just under the cap's overhang, on all
	# four faces, so the lip reads as built from below and from the air.
	var corbels: Array[Transform3D] = []
	for i in 16:
		var angle := TAU * float(i) / 16.0
		var radius := 1.98
		var basis := Basis(Vector3.UP, angle + PI * 0.5).scaled(Vector3(rng.randf_range(0.46, 0.54), 0.30, rng.randf_range(0.46, 0.58)))
		corbels.append(Transform3D(basis, Vector3(cos(angle) * radius, HEIGHT - 0.42, sin(angle) * radius)))
	var corbel_mesh := BoxMesh.new()
	corbel_mesh.size = Vector3(1.0, 1.0, 1.0)
	_dress_multimesh("PerchCorbels", corbel_mesh, corbels, pale, [], true, perch_dress)
	# The landing disc, 4 cm over the moss so it cannot z-fight the cap, and 3.2 cm
	# thick, so a child standing on the moss is standing on the disc.
	var disc := CylinderMesh.new()
	disc.top_radius = 1.15
	disc.bottom_radius = 1.15
	disc.height = 0.032
	disc.radial_segments = 20
	var disc_mesh := MultiMesh.new()
	disc_mesh.transform_format = MultiMesh.TRANSFORM_3D
	disc_mesh.mesh = disc
	disc_mesh.instance_count = 1
	disc_mesh.set_instance_transform(0, Transform3D(Basis(), Vector3(0, HEIGHT + 0.058, 0)))
	var disc_node := MultiMeshInstance3D.new()
	disc_node.name = "PerchLandingDisc"
	disc_node.multimesh = disc_mesh
	disc_node.material_override = mint
	disc_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	perch_dress.add_child(disc_node)
	# The beacon: a pole on the ground east of the tower, clear of the cap and of
	# the wind column, with a warm head at 7.5 m. It is the thing a child sees from
	# the middle of the zone, and it says "up there" without a word.
	var beacon := Node3D.new()
	beacon.name = "PerchBeacon"
	perch_dress.add_child(beacon)
	var pole_x := 2.55
	var pole := BoxMesh.new()
	pole.size = Vector3(0.26, 7.4, 0.26)
	Scenery.place(beacon, pole, Vector3(pole_x, 3.7, 0.0), Scenery.material(edge.lerp(trunk, 0.55), 0.40))
	var arm := BoxMesh.new()
	arm.size = Vector3(0.96, 0.10, 0.12)
	Scenery.place(beacon, arm, Vector3(pole_x, 7.24, 0.0), Scenery.material(edge.lerp(trunk, 0.45), 0.40))
	var head := SphereMesh.new()
	head.radius = 0.50
	head.height = 1.0
	head.radial_segments = 12
	head.rings = 7
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color("#ffe6a6")
	glow.emission_enabled = true
	glow.emission = Color("#ffd27a")
	glow.emission_energy_multiplier = 1.6
	Scenery.place(beacon, head, Vector3(pole_x, 7.68, 0.0), glow)
	# A small warm light at the head: at golden hour an emissive sphere on a pole
	# is one more pale dot; a light makes it the brightest thing at the perch and
	# the thing a child spots from across the middle.
	var lamp := OmniLight3D.new()
	lamp.light_color = Color("#ffd08a")
	lamp.light_energy = 1.1
	lamp.omni_range = 7.0
	lamp.position = Vector3(pole_x, 7.68, 0.0)
	beacon.add_child(lamp)
	var cap := CylinderMesh.new()
	cap.top_radius = 0.02
	cap.bottom_radius = 0.40
	cap.height = 0.36
	cap.radial_segments = 8
	Scenery.place(beacon, cap, Vector3(pole_x, 8.30, 0.0), Scenery.material(edge.lerp(trunk, 0.30), 0.35))
	# 713: the wind perch. The 611 tower stack (22 parts) is pinned by qa_611 and
	# stays untouched; this adds the perch and wind reading around it, under
	# PerchDress: a timber X brace on each lower face, a landing rail around the
	# cap, and a weather vane with two streamers on the south-east corner.
	var timber := Scenery.material(edge.lerp(trunk, 0.58), 0.28)
	var accent := Scenery.material(AdventureContent.color(int(definition.palette.get("accent", 0x49CFD8))), 0.35)
	var brace_x := 2.48
	var brace_y := 1.30
	var brace_len := sqrt(brace_x * brace_x + brace_y * brace_y)
	var brace_ang := atan2(brace_y, brace_x)
	var brace_cy := 1.73
	var brace_out := 1.865
	var brace_ns: Array[Transform3D] = []
	var brace_ew: Array[Transform3D] = []
	for side: float in [-1.0, 1.0]:
		for tilt: float in [-brace_ang, brace_ang]:
			brace_ns.append(Transform3D(Basis(Vector3.BACK, tilt), Vector3(0, brace_cy, side * brace_out)))
			brace_ew.append(Transform3D(Basis(Vector3.RIGHT, tilt), Vector3(side * brace_out, brace_cy, 0)))
	var brace_ns_mesh := BoxMesh.new()
	brace_ns_mesh.size = Vector3(brace_len, 0.10, 0.11)
	_dress_multimesh("PerchBracesNS", brace_ns_mesh, brace_ns, timber, [], true, perch_dress)
	var brace_ew_mesh := BoxMesh.new()
	brace_ew_mesh.size = Vector3(0.11, 0.10, brace_len)
	_dress_multimesh("PerchBracesEW", brace_ew_mesh, brace_ew, timber, [], true, perch_dress)
	var rail: Array[Transform3D] = []
	var rail_mesh := BoxMesh.new()
	rail_mesh.size = Vector3(1.0, 1.0, 1.0)
	for rx: float in [-1.74, 1.74]:
		for rz: float in [-1.74, 1.74]:
			rail.append(Transform3D(Basis().scaled(Vector3(0.12, 0.62, 0.12)), Vector3(rx, HEIGHT + 0.31, rz)))
	for rs: float in [-1.74, 1.74]:
		rail.append(Transform3D(Basis().scaled(Vector3(3.60, 0.10, 0.12)), Vector3(0, HEIGHT + 0.57, rs)))
		rail.append(Transform3D(Basis().scaled(Vector3(0.12, 0.10, 3.60)), Vector3(rs, HEIGHT + 0.57, 0)))
	_dress_multimesh("PerchRail", rail_mesh, rail, timber, [], true, perch_dress)
	var vane := Node3D.new()
	vane.name = "PerchVane"
	vane.position = Vector3(1.50, HEIGHT, 1.50)
	perch_dress.add_child(vane)
	var rod := CylinderMesh.new()
	rod.top_radius = 0.045
	rod.bottom_radius = 0.045
	rod.height = 1.85
	rod.radial_segments = 8
	Scenery.place(vane, rod, Vector3(0, 0.925, 0), timber)
	Scenery.box(vane, Vector3(1.05, 0.07, 0.05), Vector3(0, 1.62, 0), timber)
	var arrow := Scenery.box(vane, Vector3(0.20, 0.20, 0.05), Vector3(0.56, 1.62, 0), timber)
	arrow.rotation.z = PI * 0.25
	Scenery.box(vane, Vector3(0.42, 0.30, 0.04), Vector3(-0.48, 1.62, 0), accent)
	for si in 2:
		var streamer := Scenery.box(vane, Vector3(1.25, 0.14, 0.03), Vector3(0.62, 1.36 - float(si) * 0.20, 0), accent)
		streamer.rotation.y = -0.50
	# 742: the landing rail (boxes with the same transforms as the visible rail)
	# and the vane's pole (cylinder r 0.045 h 1.85, same centre) are solid. One
	# layer-1 body on the tower, in camera_ignored_solids so the chase arm never
	# catches on the rail or pole; the sightline rule still stops the boom on
	# the near side of the pole when it sits between the camera and the child.
	# The WEST top bar (rail[5], rs = -1.74) has no collider: the wind column's
	# ride (piece 162, qa_wind_lift) crosses the west rail line at capsule bottom
	# 6.54 m local against a 7.02 m rail top. Any collider tall enough to stop a
	# walking child (top at least 0.33 m over the cap) stops that glide-in at the
	# rail face (measured: 38 wind releases, never lands), and the wind is the
	# only way onto the perch. The four posts, the north, south and east bars
	# and the pole are solid; the west bar stays visible decoration.
	const WEST_BAR := 5
	var rail_body := StaticBody3D.new()
	rail_body.name = "PerchRailBody"
	rail_body.collision_layer = 1
	rail_body.collision_mask = 0
	rail_body.add_to_group("camera_ignored_solids")
	wind_perch.add_child(rail_body)
	for i in rail.size():
		if i == WEST_BAR:
			continue
		var rail_col := CollisionShape3D.new()
		rail_col.name = "RailShape%d" % i
		var rail_box := BoxShape3D.new()
		rail_box.size = rail[i].basis.get_scale()
		rail_col.shape = rail_box
		rail_col.position = rail[i].origin
		rail_body.add_child(rail_col)
	var rod_col := CollisionShape3D.new()
	rod_col.name = "VaneRodShape"
	var rod_cyl := CylinderShape3D.new()
	rod_cyl.radius = 0.045
	rod_cyl.height = 1.85
	rod_col.shape = rod_cyl
	rod_col.position = vane.position + Vector3(0.0, 0.925, 0.0)
	rail_body.add_child(rod_col)
	print("PERCH_DRESS corbels=%d disc=1 beacon=1 vane=1 braces=8 rail=8 ground=%.2f" % [corbels.size(), at.y])


## Ground for decoration only: terrain first, so a tuft never sits on a step slab
## or a pad, and the ordinary ray only as the fallback for a spot off the mesh.
func _dress_ground(x: float, z: float) -> float:
	var height := _terrain_height(x, z)
	if height == INF:
		height = _ground_at(x, z)
	return height


func _dress_multimesh(name: String, mesh: Mesh, spots: Array, surface: Material, colors: Array, shadow := true, into: Node3D = null) -> MultiMeshInstance3D:
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = mesh
	# `use_colors` has to be on before the instances exist: the engine refuses the
	# toggle once the count is above zero, and every tint below is then dropped.
	if not colors.is_empty():
		batch.use_colors = true
	batch.instance_count = spots.size()
	for i in spots.size():
		batch.set_instance_transform(i, spots[i])
		if not colors.is_empty() and i < colors.size():
			batch.set_instance_color(i, colors[i])
	var node := MultiMeshInstance3D.new()
	node.name = name
	node.multimesh = batch
	# The batch's own material: without it every piece renders in the engine's
	# default grey and loses its palette and its vertex colours.
	if surface != null:
		node.material_override = surface
	if not shadow:
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var holder: Node3D = into if into != null else falls_dress
	holder.add_child(node)
	return node


## 351: the Grove's landmark sat off the walking line and its path stones were
## the same pale cream blocks other zones use. This gives the Grove one clear
## storybook-and-quill shrine on the open grass wedge the main line passes,
## plus its own family of giant glowing storycaps. Both are single-surface
## vertex-colour models built by tools/blender/build_grove_shrine.py: one draw
## for the shrine, one MultiMesh draw for the caps. No collider or ZapTarget is
## added, so no walk line, pickup, story beat or portal moves.
func _add_grove_read_351() -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color.WHITE
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.88
	mat.metallic_specular = 0.10
	mat.rim_enabled = true
	mat.rim = 0.10
	mat.rim_tint = 0.40

	var spawn := AdventureContent.vec(definition.spawn)
	# 351: the clear left glade in front of the Sun Arch. Checked against the
	# full trail ribbon, every pickup, the watcher stone (3.5 m), the curios,
	# the hidden seed-glade curtain and every collider (none within 2.62 m at
	# 0.7-5.6 m height). Sightlines from the arrival and from the mid path are
	# clear. The right wedge near (8, 8) was rejected: it overlaps a curio and
	# is too narrow between the two trails.
	var shrine_at := Vector3(-5.0, 0.0, 1.0)
	shrine_at.y = _ground_at(shrine_at.x, shrine_at.z)
	var shrine_scene := load("res://assets/models/grove-storybook-shrine.glb") as PackedScene
	if shrine_scene != null:
		var shrine := shrine_scene.instantiate() as Node3D
		shrine.name = "GroveStorybookShrine"
		shrine.position = shrine_at
		# 1.28 makes the open book and quill read above the arrival ring from the
		# main line. The dais radius becomes 2.62 m: still 0.9 m clear of the
		# watcher stone, 2.7 m from the nearest trail centre and 4 m clear of pickups.
		shrine.scale = Vector3.ONE * 1.28
		var toward := spawn - shrine_at
		toward.y = 0.0
		if toward.length() > 0.01:
			shrine.rotation.y = atan2(toward.x, toward.z)
		add_child(shrine)
		for item in _mesh_nodes(shrine):
			item.material_override = mat
			item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		print("GROVE_READ_351 shrine=%s yaw=%.3f" % [str(shrine_at.round()), shrine.rotation.y])

	# Curated on the grass wedge around the shrine and along the open edges of
	# the arrival walk. Every spot was checked against pickups, route points,
	# stations and colliders. No instance sits in the walking lane.
	var placements := [
		[Vector3(-8.8, 0.0, 0.6), 1.05, 0.4],
		[Vector3(-7.8, 0.0, -2.0), 0.78, 2.1],
		[Vector3(-2.0, 0.0, -1.8), 0.72, 4.0],
		[Vector3(-9.4, 0.0, 2.4), 0.62, 5.1],
		[Vector3(-5.2, 0.0, -3.4), 0.78, 1.4],
		[Vector3(-7.0, 0.0, -1.2), 0.52, 3.0],
		[Vector3(-1.5, 0.0, 0.2), 0.58, 5.4],
		[Vector3(-3.2, 0.0, 21.6), 0.84, 2.6],
		[Vector3(-4.8, 0.0, 18.7), 0.68, 0.9],
		[Vector3(5.7, 0.0, 16.4), 0.56, 0.8],
		[Vector3(-8.6, 0.0, 12.6), 0.66, 3.6],
	]
	var cap_scene := load("res://assets/models/grove-storycap.glb") as PackedScene
	if cap_scene != null:
		var cap_root := cap_scene.instantiate() as Node3D
		var source: Mesh = null
		for item in _mesh_nodes(cap_root):
			source = item.mesh
			if source != null:
				break
		cap_root.free()
		if source != null:
			var multi := MultiMesh.new()
			multi.transform_format = MultiMesh.TRANSFORM_3D
			multi.mesh = source
			multi.instance_count = placements.size()
			for i in placements.size():
				var spec: Array = placements[i]
				var spot: Vector3 = spec[0]
				spot.y = _ground_at(spot.x, spot.z) - 0.015
				var basis := Basis(Vector3.UP, float(spec[2])).scaled(Vector3.ONE * float(spec[1]))
				multi.set_instance_transform(i, Transform3D(basis, spot))
			var caps := MultiMeshInstance3D.new()
			caps.name = "GroveStorycaps"
			caps.multimesh = multi
			caps.material_override = mat
			caps.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(caps)
			print("GROVE_READ_351 caps=%d" % placements.size())


func _mesh_nodes(root: Node) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	if root is MeshInstance3D:
		out.append(root as MeshInstance3D)
	for node in root.find_children("*", "MeshInstance3D", true, false):
		out.append(node as MeshInstance3D)
	return out


## 356: the Cove read pass. The Cove was one white lighthouse on a wide pale
## field with no sea in sight. This adds the coast and the harbour: a sea ring
## at the foot of the cliff with shallow-water colour bands, low rock shelves
## at the water edge, sea rocks in the shallows, a strand line of driftwood,
## weed and shells on the plateau rim, and low harbour shapes around the
## lighthouse (a rowboat pulled up, net poles, a jetty on the north shore).
## Nothing here adds a collider, a ZapTarget, a light or a story line; the
## lighthouse stays at (0, 14) and is taller than every new prop (pre-existing
## sky, portal-title and beacon-beam meshes reach higher). The terrain height
## comes from the surveyed 4 m grid, not a ray, because the terrain collider is
## created in this same frame and a ray would not see it yet.
const COVE_SEA_LEVEL := -1.5
const COVE_CENTRE := Vector2(2.5, 2.5)
const COVE_GRID := [
	[-99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -12.9, -12.5, -12.1, -11.9, -12.0, -12.5, -12.8, -99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -99.0],
	[-99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -13.0, -11.6, -9.8, -8.0, -6.7, -6.0, -5.7, -5.9, -6.7, -7.9, -9.6, -11.5, -12.9, -99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -99.0],
	[-99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -13.2, -11.5, -8.6, -5.8, -3.7, -2.3, -1.5, -1.1, -1.0, -1.1, -1.4, -2.2, -3.6, -5.6, -8.4, -11.3, -13.1, -99.0, -99.0, -99.0, -99.0, -99.0, -99.0],
	[-99.0, -99.0, -99.0, -99.0, -99.0, -12.7, -9.8, -6.1, -3.1, -1.3, -0.5, -0.1, 0.1, 0.3, 0.4, 0.3, 0.2, 0.0, -0.3, -1.1, -2.9, -5.9, -9.7, -12.6, -99.0, -99.0, -99.0, -99.0, -99.0],
	[-99.0, -99.0, -99.0, -99.0, -12.7, -8.8, -4.6, -1.7, -0.4, 0.0, 0.1, 0.2, 0.5, 0.7, 0.8, 0.7, 0.6, 0.4, 0.3, 0.1, -0.2, -1.5, -4.4, -8.7, -12.4, -99.0, -99.0, -99.0, -99.0],
	[-99.0, -99.0, -99.0, -13.1, -9.0, -4.2, -1.2, -0.1, 0.2, 0.3, 0.4, 0.5, 0.7, 0.8, 0.8, 0.8, 0.8, 0.6, 0.5, 0.4, 0.2, 0.0, -1.0, -3.9, -8.5, -12.4, -99.0, -99.0, -99.0],
	[-99.0, -99.0, -13.7, -10.3, -4.9, -1.3, -0.1, 0.4, 0.6, 0.7, 0.7, 0.8, 0.8, 0.8, 0.8, 0.8, 0.8, 0.9, 0.7, 0.6, 0.4, 0.2, 0.1, -0.9, -4.3, -9.5, -12.8, -99.0, -99.0],
	[-99.0, -99.0, -12.1, -6.6, -2.1, -0.4, 0.2, 0.7, 0.8, 0.8, 0.9, 0.9, 0.9, 0.9, 0.8, 0.9, 1.0, 1.0, 0.8, 0.7, 0.7, 0.5, 0.3, 0.1, -1.4, -5.7, -11.1, -99.0, -99.0],
	[-99.0, -13.7, -9.2, -3.7, -0.9, -0.2, 0.4, 0.8, 0.9, 0.9, 0.9, 0.9, 1.0, 1.0, 1.0, 1.0, 1.1, 0.9, 0.8, 0.7, 0.7, 0.7, 0.5, 0.3, -0.1, -2.7, -8.3, -12.8, -99.0],
	[-99.0, -12.4, -6.5, -1.9, -0.5, -0.2, 0.4, 0.8, 0.9, 0.9, 0.9, 0.9, 0.9, 0.9, 0.9, 0.9, 1.0, 0.9, 0.8, 0.7, 0.7, 0.7, 0.6, 0.4, 0.2, -1.0, -5.5, -11.4, -99.0],
	[-99.0, -10.5, -4.4, -1.1, -0.4, -0.1, 0.3, 0.7, 0.8, 0.9, 0.8, 0.8, 0.6, 0.5, 0.5, 0.6, 0.8, 0.8, 0.8, 0.7, 0.7, 0.7, 0.7, 0.5, 0.4, -0.1, -3.4, -9.5, -99.0],
	[-13.7, -8.8, -3.0, -0.7, -0.3, 0.0, 0.4, 0.7, 0.8, 0.8, 0.8, 0.6, 0.5, 0.5, 0.5, 0.5, 0.6, 0.7, 0.8, 0.8, 0.8, 0.9, 0.8, 0.7, 0.6, 0.3, -1.9, -7.6, -12.5],
	[-13.2, -7.4, -2.1, -0.5, -0.2, 0.2, 0.5, 0.7, 0.8, 0.8, 0.7, 0.6, 0.5, 0.5, 0.5, 0.5, 0.5, 0.6, 0.7, 0.9, 1.0, 1.1, 1.0, 0.9, 0.7, 0.6, -1.0, -6.2, -12.0],
	[-12.7, -6.5, -1.6, -0.3, 0.0, 0.3, 0.5, 0.7, 0.8, 0.7, 0.7, 0.5, 0.5, 0.5, 0.5, 0.5, 0.4, 0.5, 0.7, 0.9, 1.1, 1.2, 1.2, 1.0, 0.9, 0.7, -0.5, -5.3, -11.5],
	[-12.4, -6.1, -1.4, -0.2, 0.1, 0.3, 0.6, 0.7, 0.8, 0.7, 0.6, 0.5, 0.4, 0.4, 0.4, 0.4, 0.4, 0.5, 0.7, 0.9, 1.1, 1.3, 1.3, 1.2, 1.0, 0.9, -0.3, -4.9, -11.2],
	[-12.5, -6.3, -1.4, -0.1, 0.1, 0.4, 0.6, 0.8, 0.8, 0.8, 0.7, 0.5, 0.4, 0.4, 0.4, 0.4, 0.4, 0.6, 0.8, 0.9, 1.1, 1.3, 1.3, 1.3, 1.2, 1.0, -0.3, -5.1, -11.3],
	[-12.9, -7.0, -1.7, -0.1, 0.2, 0.4, 0.6, 0.8, 0.9, 0.9, 0.8, 0.7, 0.5, 0.4, 0.4, 0.4, 0.6, 0.9, 0.9, 0.9, 1.1, 1.2, 1.3, 1.3, 1.2, 1.0, -0.6, -5.9, -11.7],
	[-13.3, -8.3, -2.5, -0.2, 0.1, 0.3, 0.6, 0.8, 0.9, 0.9, 0.9, 0.9, 0.7, 0.5, 0.5, 0.5, 0.8, 0.9, 0.9, 0.9, 1.0, 1.2, 1.3, 1.3, 1.2, 0.8, -1.4, -7.1, -12.1],
	[-99.0, -10.1, -3.9, -0.5, 0.1, 0.3, 0.5, 0.7, 0.9, 0.9, 0.9, 0.9, 0.8, 0.7, 0.7, 0.6, 0.8, 0.9, 0.9, 0.9, 1.0, 1.2, 1.3, 1.2, 1.1, 0.5, -2.8, -8.9, -99.0],
	[-99.0, -12.0, -6.0, -1.4, 0.0, 0.2, 0.4, 0.7, 0.8, 0.9, 0.9, 0.9, 0.9, 0.8, 0.8, 0.8, 0.8, 0.9, 0.9, 1.0, 1.1, 1.2, 1.2, 1.2, 1.0, -0.4, -4.9, -10.9, -99.0],
	[-99.0, -13.3, -8.8, -3.1, -0.4, 0.2, 0.4, 0.6, 0.8, 0.9, 0.9, 0.9, 1.0, 1.0, 1.0, 0.9, 0.9, 0.9, 1.0, 1.1, 1.2, 1.2, 1.2, 1.1, 0.6, -2.1, -7.8, -12.3, -99.0],
	[-99.0, -99.0, -11.7, -6.1, -1.7, 0.0, 0.4, 0.6, 0.7, 0.9, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.1, 1.1, 1.2, 1.2, 1.1, 0.9, -0.7, -5.2, -10.7, -99.0, -99.0],
	[-99.0, -99.0, -13.4, -9.9, -4.5, -1.0, 0.3, 0.6, 0.7, 0.9, 0.9, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.1, 1.1, 1.1, 1.0, -0.1, -3.6, -8.9, -12.5, -99.0, -99.0],
	[-99.0, -99.0, -99.0, -12.9, -8.8, -3.9, -0.8, 0.4, 0.7, 0.8, 0.9, 0.9, 1.0, 1.0, 1.0, 1.0, 1.0, 0.9, 0.9, 1.0, 1.0, 0.9, -0.1, -3.1, -7.8, -11.9, -99.0, -99.0, -99.0],
	[-99.0, -99.0, -99.0, -99.0, -12.6, -8.6, -4.2, -1.1, 0.3, 0.7, 0.8, 0.8, 0.8, 0.7, 0.6, 0.7, 0.8, 0.8, 0.8, 0.8, 0.5, -0.7, -3.6, -7.8, -11.6, -99.0, -99.0, -99.0, -99.0],
	[-99.0, -99.0, -99.0, -99.0, -99.0, -12.5, -9.4, -5.5, -2.4, -0.6, 0.3, 0.6, 0.6, 0.5, 0.5, 0.5, 0.6, 0.5, 0.3, -0.5, -2.1, -5.1, -8.8, -11.8, -99.0, -99.0, -99.0, -99.0, -99.0],
	[-99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -12.8, -11.0, -7.9, -5.1, -2.9, -1.5, -0.4, 0.4, 0.5, 0.4, -0.5, -1.7, -3.0, -5.0, -7.7, -10.5, -12.2, -99.0, -99.0, -99.0, -99.0, -99.0, -99.0],
	[-99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -12.4, -11.0, -9.1, -7.3, -5.4, -2.5, -0.8, -2.5, -5.9, -7.4, -9.1, -10.9, -12.1, -99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -99.0],
	[-99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -12.3, -11.9, -11.4, -10.8, -11.5, -11.9, -12.3, -99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -99.0, -99.0],
]


func _cove_ground(x: float, z: float) -> float:
	var fx := (x + 56.0) / 4.0
	var fz := (z + 56.0) / 4.0
	var ix := clampi(int(floor(fx)), 0, 27)
	var iz := clampi(int(floor(fz)), 0, 27)
	var tx := clampf(fx - float(ix), 0.0, 1.0)
	var tz := clampf(fz - float(iz), 0.0, 1.0)
	var h00: float = COVE_GRID[iz][ix]
	var h10: float = COVE_GRID[iz][ix + 1]
	var h01: float = COVE_GRID[iz + 1][ix]
	var h11: float = COVE_GRID[iz + 1][ix + 1]
	if h00 < -50.0 or h10 < -50.0 or h01 < -50.0 or h11 < -50.0:
		var best := -99.0
		for h: float in [h00, h10, h01, h11]:
			if h > best:
				best = h
		return best if best > -50.0 else 0.0
	return lerpf(lerpf(h00, h10, tx), lerpf(h01, h11, tx), tz)


func _cove_edge_radius(a: float) -> float:
	var last := 30.0
	var r := 30.0
	while r <= 56.0:
		if _cove_ground(COVE_CENTRE.x + cos(a) * r, COVE_CENTRE.y + sin(a) * r) < 0.3:
			break
		last = r
		r += 0.5
	return last


func _cove_shore_radius(a: float) -> float:
	var r := 40.0
	while r <= 62.0:
		if _cove_ground(COVE_CENTRE.x + cos(a) * r, COVE_CENTRE.y + sin(a) * r) <= COVE_SEA_LEVEL:
			return r
		r += 0.5
	return 54.0


func _cove_path_points() -> Array[Vector2]:
	var spawn_arr: Array = definition.get("spawn", [0, 0, 0])
	var spawn := Vector2(float(spawn_arr[0]), float(spawn_arr[2]))
	var stops: Array[Vector2] = []
	var lm: Dictionary = definition.get("landmark", {})
	if lm.has("at"):
		stops.append(Vector2(float(lm.at[0]), float(lm.at[2])))
	for spec: Dictionary in definition.get("stations", []):
		if spec.has("at"):
			stops.append(Vector2(float(spec.at[0]), float(spec.at[2])))
	var segs := []
	if not stops.is_empty():
		segs.append([spawn, stops[0]])
		for i in range(1, stops.size()):
			segs.append([stops[0], stops[i]])
	for spec: Dictionary in definition.get("portals", []):
		if spec.has("at"):
			segs.append([spawn, Vector2(float(spec.at[0]), float(spec.at[2]))])
	for trail: Array in definition.get("trails", []):
		segs.append([spawn, Vector2(float(trail[0]), float(trail[1]))])
	var pts: Array[Vector2] = []
	for seg in segs:
		var from: Vector2 = seg[0]
		var to: Vector2 = seg[1]
		var span := from.distance_to(to)
		if span < 3.0:
			continue
		var direction := (to - from) / span
		var normal := Vector2(-direction.y, direction.x)
		var bow := sin(float(abs(hash(Vector2i(from.round()))) % 1000) * 0.0063) * minf(span * 0.12, 2.6)
		for i in 65:
			var t := float(i) / 64.0
			pts.append(from.lerp(to, t) + normal * bow * sin(t * PI))
	return pts


func _cove_keep_clear() -> Array:
	var out: Array = []
	for spec in definition.get("sparkles", []):
		if spec is Array:
			out.append([Vector2(float(spec[0]), float(spec[2])), 3.0])
		elif spec is Dictionary and spec.has("at"):
			out.append([Vector2(float(spec.at[0]), float(spec.at[2])), 3.0])
	for spec: Dictionary in definition.get("secrets", []):
		if spec.has("at"):
			out.append([Vector2(float(spec.at[0]), float(spec.at[2])), 3.4])
	for spec: Dictionary in definition.get("friends", []):
		if spec.has("at"):
			out.append([Vector2(float(spec.at[0]), float(spec.at[2])), 3.6])
	for spec: Dictionary in definition.get("stations", []):
		if spec.has("at"):
			out.append([Vector2(float(spec.at[0]), float(spec.at[2])), 4.2])
	for spec: Dictionary in definition.get("puzzles", []):
		if spec.has("at"):
			out.append([Vector2(float(spec.at[0]), float(spec.at[2])), 4.2])
	for spec: Dictionary in definition.get("portals", []):
		if spec.has("at"):
			out.append([Vector2(float(spec.at[0]), float(spec.at[2])), 4.0])
	var lm: Dictionary = definition.get("landmark", {})
	if lm.has("at"):
		out.append([Vector2(float(lm.at[0]), float(lm.at[2])), 4.6])
	if definition.has("shard"):
		var sh: Array = definition.shard
		out.append([Vector2(float(sh[0]), float(sh[2])), 3.4])
	for find in finds:
		if find is Node3D:
			var fp: Vector3 = (find as Node3D).global_position
			out.append([Vector2(fp.x, fp.z), 4.2])
	for item in curios:
		var node := item.get("model") as Node3D
		if node != null:
			out.append([Vector2(node.global_position.x, node.global_position.z), 3.6])
	if is_instance_valid(zone_lantern):
		out.append([Vector2(zone_lantern.global_position.x, zone_lantern.global_position.z), 4.0])
	if is_instance_valid(beachcomber):
		out.append([Vector2(beachcomber.global_position.x, beachcomber.global_position.z), 3.6])
	return out


func _cove_spot_clear(at: Vector2, path_pts: Array[Vector2], keep: Array, trail_margin: float, extra: float = 0.0) -> bool:
	for pp in path_pts:
		if pp.distance_to(at) < trail_margin:
			return false
	for item in keep:
		var kp: Vector2 = item[0]
		if kp.distance_to(at) < float(item[1]) + extra:
			return false
	return true


func _cove_multimesh(node_name: String, model_path: String, placements: Array, mat: Material) -> MultiMeshInstance3D:
	if placements.is_empty():
		return null
	var packed := load(model_path) as PackedScene
	if packed == null:
		return null
	var root := packed.instantiate() as Node3D
	var source: Mesh = null
	for item in _mesh_nodes(root):
		source = item.mesh
		if source != null:
			break
	root.free()
	if source == null:
		return null
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = source
	multi.instance_count = placements.size()
	for i in placements.size():
		var spec: Array = placements[i]
		var at: Vector3 = spec[0]
		var basis := Basis(Vector3.UP, float(spec[1])).scaled(spec[2] as Vector3)
		multi.set_instance_transform(i, Transform3D(basis, at))
	var node := MultiMeshInstance3D.new()
	node.name = node_name
	node.multimesh = multi
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	return node


func _cove_model(node_name: String, model_path: String, at: Vector3, yaw: float, scale: float, mat: Material) -> Node3D:
	var packed := load(model_path) as PackedScene
	if packed == null:
		return null
	var node := packed.instantiate() as Node3D
	node.name = node_name
	node.position = at
	node.rotation.y = yaw
	node.scale = Vector3.ONE * scale
	add_child(node)
	for item in _mesh_nodes(node):
		item.material_override = mat
		item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node


## 652: the Cove jetty is the one coast prop the child walks on. One StaticBody3D
## under the jetty node carries the walking deck only (layer 1 like the sea guard
## and the other solid props; the Explorer walks into it, the aim ray and camera
## see it like any floor). The deck plane and its footprint are read from the
## model's own mesh, never typed in: the horizontal upward faces are grouped by
## height in 1 cm steps, and the level with the largest upward area is the deck
## top. The box top sits on that plane and spans those faces' own extent, so the
## child stands on the boards, not in the air and not inside them. The posts and
## the small raised fixtures on the deck get no collider.
const JETTY_DECK_THICKNESS := 0.30
func _add_cove_jetty_deck(jetty: Node3D) -> void:
	if jetty == null:
		return
	var mesh: ArrayMesh = null
	for item in _mesh_nodes(jetty):
		if item.mesh is ArrayMesh:
			mesh = item.mesh as ArrayMesh
			break
	if mesh == null or mesh.get_surface_count() == 0:
		return
	var arrays := mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var levels := {}
	var tri_total: int = indices.size() / 3 if indices.size() > 0 else verts.size() / 3
	for t in tri_total:
		var i0: int = indices[t * 3] if indices.size() > 0 else t * 3
		var i1: int = indices[t * 3 + 1] if indices.size() > 0 else t * 3 + 1
		var i2: int = indices[t * 3 + 2] if indices.size() > 0 else t * 3 + 2
		var a := verts[i0]
		var b := verts[i1]
		var c := verts[i2]
		var cross := (b - a).cross(c - a)
		var twice_area := cross.length()
		if twice_area < 1e-9:
			continue
		if cross.y / twice_area <= 0.9:
			continue
		var level := int(roundf(((a.y + b.y + c.y) / 3.0) * 100.0))
		var entry: Dictionary = levels.get(level, {"area": 0.0, "x0": INF, "x1": -INF, "z0": INF, "z1": -INF})
		entry.area = float(entry.area) + twice_area * 0.5
		for p in [a, b, c]:
			entry.x0 = minf(float(entry.x0), p.x)
			entry.x1 = maxf(float(entry.x1), p.x)
			entry.z0 = minf(float(entry.z0), p.z)
			entry.z1 = maxf(float(entry.z1), p.z)
		levels[level] = entry
	if levels.is_empty():
		return
	var best_level := 0
	var best_area := -1.0
	for level in levels:
		if float(levels[level].area) > best_area:
			best_area = float(levels[level].area)
			best_level = int(level)
	var deck: Dictionary = levels[best_level]
	var top_y := float(best_level) / 100.0
	var x0 := float(deck.x0)
	var x1 := float(deck.x1)
	var z0 := float(deck.z0)
	var z1 := float(deck.z1)
	var body := StaticBody3D.new()
	body.name = "CoveJettyDeck"
	body.collision_layer = 1
	body.collision_mask = 0
	var box := CollisionShape3D.new()
	box.name = "Deck"
	var shape := BoxShape3D.new()
	shape.size = Vector3(x1 - x0, JETTY_DECK_THICKNESS, z1 - z0)
	box.shape = shape
	box.position = Vector3((x0 + x1) * 0.5, top_y - JETTY_DECK_THICKNESS * 0.5, (z0 + z1) * 0.5)
	body.add_child(box)
	jetty.add_child(body)
	body.set_meta("deck_top_y", top_y)
	print("COVE_JETTY_652 deck_top=%.3f local_x=[%.2f, %.2f] local_z=[%.2f, %.2f] area=%.2f bodies=1" % [top_y, x0, x1, z0, z1, best_area])


## 652: the Cove rim ribbon (RimWall, built at boot for every rim-wall zone)
## crossed the jetty deck and stopped the child 3.2 m in from the land end. The
## sea guard at the plateau rim already has a free corridor on the jetty line
## (piece 508: "a gap on the jetty line"); the ribbon is cut over that same
## corridor: from the deck's own footprint (read from its box) out to the guard
## box that borders the corridor on each side, grown by the child's radius.
## Everywhere else the ribbon stays exactly as it was. With the corridor open
## beside the deck the child can also step off into the water and climb back.
func _open_cove_rim_over_jetty(jetty: Node3D) -> void:
	if jetty == null or not has_node("RimWall"):
		return
	var deck := jetty.find_child("CoveJettyDeck", true, false) as StaticBody3D
	var guard := find_child("CoveSeaEdgeGuard", true, false) as StaticBody3D
	if deck == null or guard == null:
		return
	var box := deck.get_child(0) as CollisionShape3D
	if box == null or not (box.shape is BoxShape3D):
		return
	var size: Vector3 = (box.shape as BoxShape3D).size
	var gxf := box.global_transform
	var dx0 := INF
	var dx1 := -INF
	var dz0 := INF
	var dz1 := -INF
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var p := to_local(gxf * Vector3(sx * size.x * 0.5, 0.0, sz * size.z * 0.5))
			dx0 = minf(dx0, p.x)
			dx1 = maxf(dx1, p.x)
			dz0 = minf(dz0, p.z)
			dz1 = maxf(dz1, p.z)
	var child_r := 0.33
	var shapes := guard.find_children("*", "CollisionShape3D", true, false)
	var last_free_left := _cove_guard_free_x(shapes, dx0, -1.0, child_r)
	var last_free_right := _cove_guard_free_x(shapes, dx1, 1.0, child_r)
	var open_x0 := dx0 - 0.05 if last_free_left >= dx0 - 0.001 else last_free_left - child_r
	var open_x1 := dx1 + 0.05 if last_free_right <= dx1 + 0.001 else last_free_right + child_r
	rim_opening = Rect2(Vector2(open_x0, dz0), Vector2(open_x1 - open_x0, dz1 - dz0))
	var old_rim := get_node("RimWall")
	remove_child(old_rim)
	old_rim.queue_free()
	var walkable := find_child("Walkable", true, false) as Node3D
	if walkable != null:
		_build_rim_wall(walkable)
	print("COVE_JETTY_652 deck_x=[%.2f, %.2f] rim_opening x=[%.2f, %.2f] z=[%.2f, %.2f] guard_free_centres=[%.2f, %.2f]" % [
		dx0, dx1, rim_opening.position.x, rim_opening.end.x, rim_opening.position.y, rim_opening.end.y, last_free_left, last_free_right])


## 652: the last x (going out from `from_x` in direction `dir`) where a child
## standing anywhere along the rim band near the jetty line still clears every
## sea-guard box, each grown by the child's radius.
func _cove_guard_free_x(shapes: Array, from_x: float, dir: float, child_r: float) -> float:
	var last := from_x
	var step := 0.05
	for i in 100:
		var x := from_x + dir * step * float(i + 1)
		var blocked := false
		for zz in 27:
			var z := -47.0 + 0.25 * float(zz)
			for item in shapes:
				var cs := item as CollisionShape3D
				var shape := cs.shape as BoxShape3D
				if shape == null:
					continue
				var local := cs.global_transform.affine_inverse() * Vector3(x, cs.global_position.y, z)
				if absf(local.x) <= shape.size.x * 0.5 + child_r and absf(local.z) <= shape.size.z * 0.5 + child_r:
					blocked = true
					break
			if blocked:
				break
		if blocked:
			break
		last = x
	return last


func _add_cove_read_356() -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color.WHITE
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.88
	mat.metallic_specular = 0.10
	mat.rim_enabled = true
	mat.rim = 0.10
	mat.rim_tint = 0.40

	var path_pts := _cove_path_points()
	var keep := _cove_keep_clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 0x356C0A57

	# 1. Sea ring at the foot of the cliff.
	var sea_scene := load("res://assets/models/cove-sea.glb") as PackedScene
	if sea_scene != null:
		var sea := sea_scene.instantiate() as Node3D
		sea.name = "CoveSea"
		sea.position = Vector3(0.0, COVE_SEA_LEVEL, 0.0)
		add_child(sea)
		var sea_mat := ShaderMaterial.new()
		sea_mat.shader = load("res://world/cove_sea.gdshader") as Shader
		for item in _mesh_nodes(sea):
			item.material_override = sea_mat
			item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# 2. Rock shelves at the water edge and sea rocks in the shallows.
	var shelf_places: Array = []
	var rock_places: Array = []
	# 445: rim rocks 51 -> 24: a shelf and a sea rock every 0.52 rad (12 each),
	# no extra far scatter; the jetty gap stays clear.
	var angle := -PI
	while angle < PI:
		var a := angle + rng.randf_range(-0.05, 0.05)
		var jetty_gap := absf(wrapf(a + PI * 0.5, -PI, PI)) < 0.22
		if not jetty_gap:
			var shore := _cove_shore_radius(a)
			var shelf_r := shore + rng.randf_range(-0.4, 1.4)
			shelf_places.append([Vector3(COVE_CENTRE.x + cos(a) * shelf_r, COVE_SEA_LEVEL - 0.16, COVE_CENTRE.y + sin(a) * shelf_r), rng.randf_range(0.0, TAU), Vector3.ONE * rng.randf_range(0.8, 1.3)])
			var rock_r := shore + rng.randf_range(1.8, 6.0)
			rock_places.append([Vector3(COVE_CENTRE.x + cos(a + 0.12) * rock_r, COVE_SEA_LEVEL - 0.12, COVE_CENTRE.y + sin(a + 0.12) * rock_r), rng.randf_range(0.0, TAU), Vector3.ONE * rng.randf_range(0.7, 1.35)])
		angle += 0.52
	_cove_multimesh("CoveRockShelves", "res://assets/models/cove-rock-shelf.glb", shelf_places, mat)
	_cove_multimesh("CoveSeaRocks", "res://assets/models/cove-sea-rock.glb", rock_places, mat)

	# 3. Strand line: driftwood, weed and shells along the plateau rim.
	var drift_places: Array = []
	var weed_places: Array = []
	var shell_places: Array = []
	var strand_angle := -PI
	var strand_i := 0
	while strand_angle < PI and strand_i < 12:
		var sa := strand_angle + rng.randf_range(-0.03, 0.03)
		var sr := _cove_edge_radius(sa) - 2.7 + rng.randf_range(-0.7, 0.7)
		var px := COVE_CENTRE.x + cos(sa) * sr
		var pz := COVE_CENTRE.y + sin(sa) * sr
		var gy := _cove_ground(px, pz)
		var kind := strand_i % 3
		var trail_margin := 4.4 if kind == 0 else 3.6
		if gy >= 0.45 and _cove_spot_clear(Vector2(px, pz), path_pts, keep, trail_margin):
			var yaw := rng.randf_range(0.0, TAU)
			var sc := rng.randf_range(0.85, 1.15)
			if kind == 0:
				drift_places.append([Vector3(px, gy + 0.01, pz), yaw, Vector3.ONE * sc])
			elif kind == 1:
				weed_places.append([Vector3(px, gy + 0.01, pz), yaw, Vector3.ONE * sc])
			else:
				shell_places.append([Vector3(px, gy + 0.01, pz), yaw, Vector3.ONE * sc])
			strand_i += 1
		# 725: strand 16 -> 12: one strand spot every 0.38 rad instead of 0.30,
		# capped at 12 (445 pinned the 12..18 bar; 12 is its floor, so the 16 -> 8
		# half cut is bar-blocked).
		strand_angle += 0.38
	_cove_multimesh("CoveStrandDriftwood", "res://assets/models/cove-driftwood.glb", drift_places, mat)
	_cove_multimesh("CoveStrandWeed", "res://assets/models/cove-weed.glb", weed_places, mat)
	_cove_multimesh("CoveStrandShells", "res://assets/models/cove-shell.glb", shell_places, mat)

	# 4. Harbour vignette around the lighthouse: the pulled-up rowboat and three
	#    net poles drying in a tight arc beside it (445: one arrangement instead
	#    of four poles scattered across the green), plus the low north jetty.
	var boat_at := Vector2(7.5, 21.0)
	if _cove_spot_clear(boat_at, path_pts, keep, 4.8, 0.4):
		var boat := _cove_model("CoveRowboat", "res://assets/models/cove-rowboat.glb",
			Vector3(boat_at.x, _cove_ground(boat_at.x, boat_at.y) + 0.05, boat_at.y), 0.55, 1.0, mat)
		if boat != null:
			boat.rotation.z = 0.06
	var net_spots := [Vector2(9.3, 19.9), Vector2(10.0, 21.3), Vector2(8.9, 23.0)]
	var net_places: Array = []
	for spot: Vector2 in net_spots:
		if _cove_spot_clear(spot, path_pts, keep, 4.0):
			net_places.append([Vector3(spot.x, _cove_ground(spot.x, spot.y), spot.y), atan2(-spot.x, 14.0 - spot.y), Vector3.ONE])
	var net_node := _cove_multimesh("CoveNetPoles", "res://assets/models/cove-net-pole.glb", net_places, mat)
	if net_node != null:
		var net_spots_built: Array = []
		for pl in net_places:
			net_spots_built.append(pl[0])
		net_node.set_meta("placements", net_spots_built)
	var jetty := _cove_model("CoveJetty", "res://assets/models/cove-jetty.glb", Vector3(4.0, 0.45, -50.0), PI * 0.5, 1.0, mat)
	_add_cove_jetty_deck(jetty)
	# 508: the cove sea is not walkable either (the same rule as the Meadow pond).
	# The cliff below the strand line is gentler than the child's floor limit, so
	# she could run down it into the sea. One invisible wall at the plateau rim,
	# 0.6 m inside the cliff edge and below the strand decor, closes it, with a
	# gap on the jetty line. Not hand-tested; the route probes cover it.
	var sea_guard := StaticBody3D.new()
	sea_guard.name = "CoveSeaEdgeGuard"
	sea_guard.collision_layer = 1
	sea_guard.collision_mask = 0
	var guard_a := -PI
	while guard_a < PI:
		var step := 0.12
		var mid := guard_a + step * 0.5
		if absf(wrapf(mid + PI * 0.5, -PI, PI)) > 0.06:
			var edge_r := _cove_edge_radius(mid) - 0.6
			var guard_box := CollisionShape3D.new()
			var guard_shape := BoxShape3D.new()
			guard_shape.size = Vector3(edge_r * step * 1.3, 1.9, 0.5)
			guard_box.shape = guard_shape
			guard_box.position = Vector3(COVE_CENTRE.x + cos(mid) * edge_r, 0.85, COVE_CENTRE.y + sin(mid) * edge_r)
			guard_box.rotation.y = -(mid + PI * 0.5)
			sea_guard.add_child(guard_box)
		guard_a += step
	add_child(sea_guard)
	_open_cove_rim_over_jetty(jetty)
	_add_cove_harbour_725(mat, path_pts, keep)
	print("COVE_READ_356 shelves=%d rocks=%d drift=%d weed=%d shell=%d nets=%d" % [
		shelf_places.size(), rock_places.size(), drift_places.size(), weed_places.size(),
		shell_places.size(), net_places.size()])


## 725: the harbour vignette on the harbour green east of the lighthouse. With
## the shared scatter cut, the view into the harbour gets a few larger, calmer
## props so the eye lands on the boat and the water: one warm path lantern at
## the harbour edge of the walking line (the same meadow path lantern model the
## Meadow uses, its glass already lit, under one soft OmniLight3D with no
## shadow), one big rounded sea-stack rock east of the boat and the drying nets,
## and one beached driftwood log at its foot. The two large props each carry one
## footprint collider (the box the scatter boulders use) so the child cannot
## walk through them; the lamp and the existing boat, nets and rim rocks stay
## without a collider, as they were. Nothing casts a shadow, nothing is a target,
## a pickup or a story line, and every prop reuses an existing model (the two
## rock and log models keep the Cove's shared dress material).
func _add_cove_harbour_725(mat: Material, path_pts: Array[Vector2], keep: Array) -> void:
	var group := Node3D.new()
	group.name = "CoveHarbour725"
	add_child(group)
	# 1. The lamp at the harbour edge of the path (2.19 m off the bowed line).
	var lamp_at := Vector2(3.6, 24.6)
	if _cove_spot_clear(lamp_at, path_pts, keep, 2.0):
		var lamp_packed := load("res://assets/models/meadow-path-lantern.glb") as PackedScene
		if lamp_packed != null:
			var lantern := lamp_packed.instantiate() as Node3D
			lantern.name = "HarbourLamp"
			lantern.position = Vector3(lamp_at.x, _cove_ground(lamp_at.x, lamp_at.y) - 0.05, lamp_at.y)
			lantern.rotation.y = -1.15
			group.add_child(lantern)
			for item in _mesh_nodes(lantern):
				item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var glow := OmniLight3D.new()
			glow.name = "CoveHarbourLamp"
			glow.light_color = Color("#ffd489")
			glow.light_energy = 0.55
			glow.omni_range = 5.5
			glow.shadow_enabled = false
			glow.position = Vector3(0.0, 1.92, -0.34)
			lantern.add_child(glow)
	# 2. The breakwater rock east of the nets, with the beached log at its foot.
	var stack_at := Vector2(13.6, 20.2)
	if _cove_spot_clear(stack_at, path_pts, keep, 4.0, 0.4):
		var stack := _cove_harbour_prop(group, "HarbourStack", "res://assets/models/cove-sea-rock.glb",
			Vector3(stack_at.x, _cove_ground(stack_at.x, stack_at.y) + 0.06, stack_at.y), 0.6, 2.35, mat)
		if stack != null:
			_cove_foot(stack, "HarbourStackFoot", Vector3(1.064, 0.723, 1.021), Vector3(0.0, 0.36, 0.0))
	var log_at := Vector2(10.4, 25.4)
	if _cove_spot_clear(log_at, path_pts, keep, 4.0, 0.4):
		var log := _cove_harbour_prop(group, "HarbourLog", "res://assets/models/cove-driftwood.glb",
			Vector3(log_at.x, _cove_ground(log_at.x, log_at.y) + 0.02, log_at.y), 1.35, 1.55, mat)
		if log != null:
			_cove_foot(log, "HarbourLogFoot", Vector3(2.26, 0.55, 0.48), Vector3(0.0, 0.275, 0.06))


## 725: one instantiated model under a parent node, sharing the Cove dress
## material and with its shadow casting off (the _cove_model rule, under a
## group instead of straight on the island).
func _cove_harbour_prop(parent: Node3D, node_name: String, model_path: String, at: Vector3, yaw: float, scale: float, mat: Material) -> Node3D:
	var packed := load(model_path) as PackedScene
	if packed == null:
		return null
	var node := packed.instantiate() as Node3D
	node.name = node_name
	node.position = at
	node.rotation.y = yaw
	node.scale = Vector3.ONE * scale
	parent.add_child(node)
	for item in _mesh_nodes(node):
		item.material_override = mat
		item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node


## 725: one footprint box under a scaled prop. The size and centre are in the
## prop's own local units, so the box turns and scales with the model.
func _cove_foot(prop: Node3D, foot_name: String, size: Vector3, centre: Vector3) -> void:
	var foot := StaticBody3D.new()
	foot.name = foot_name
	foot.collision_layer = 1
	foot.collision_mask = 0
	var box := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	box.shape = shape
	box.position = centre
	foot.add_child(box)
	prop.add_child(foot)


## 526: the Falls hub pool is open water like the Meadow pond and the Cove sea,
## so the child stops softly at the bank instead of walking into the water. The
## pool is a 0.5 m sphere scaled (6.6, 0.20, 4.8) and turned 0.4 rad, so its rim
## is the ellipse (3.3, 2.4) about `centre`; the ring sits just inside the rim
## so the child's feet stop at the water's edge.
##
## Unlike Meadow and Cove, the Falls bench (Wick's Almost-Works Bench) and the
## test-flight keepsake stand at the pool edge and are worked by the ordinary
## aim ray across the water. (545: the bench's own feet stand on the bank since
## the bench moved out of the water; the guard is unchanged.) A layer-1 wall would block that ray from the bank,
## so this guard uses its own layer (BANK_LAYER = 16): the Explorer body walks
## into it, the aim ray (mask 3) and the camera query (mask 1) do not see it.
const BANK_LAYER := 16
func _add_falls_pool_guard(centre: Vector3, yaw: float, radius_x: float, radius_z: float) -> void:
	var guard := StaticBody3D.new()
	guard.name = "FallsPoolEdgeGuard"
	guard.collision_layer = BANK_LAYER
	guard.collision_mask = 0
	var count := 30
	var points: Array[Vector2] = []
	for i in count:
		var angle := TAU * float(i) / float(count)
		var local := Vector2(cos(angle) * radius_x, sin(angle) * radius_z).rotated(-yaw)
		points.append(Vector2(centre.x + local.x, centre.z + local.y))
	for i in count:
		var a: Vector2 = points[i]
		var b: Vector2 = points[(i + 1) % count]
		var mid := (a + b) * 0.5
		var along := b - a
		var box := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3(along.length() + 0.26, 2.4, 0.44)
		box.shape = shape
		box.position = Vector3(mid.x, _ground_at(mid.x, mid.y) + 1.0, mid.y)
		box.rotation.y = atan2(-along.y, along.x)
		guard.add_child(box)
	falls_dress.add_child(guard)


## The pond rim's own rock, so the falls bank is built from the same kit. The
## glb is authored about 5 mm across, so the mesh comes back scaled to a real
## 0.55 m by Scenery.rock_mesh().
func _rock_mesh() -> Mesh:
	return Scenery.rock_mesh("res://assets/nature/Rock_1.glb")


func _add_opening_lamp() -> void:
	var at: Vector3 = OPENING_LAMP_SPOTS[id]
	at.y = _ground_at(at.x, at.z)
	opening_lamp = load("res://world/return_lantern.gd").new()
	print("OPENING_LAMP build id=%s made=%s at=%s" % [id, str(opening_lamp != null), str(at.round())])
	if opening_lamp == null:
		return
	opening_lamp.name = "ReturnLantern"
	add_child(opening_lamp)
	opening_lamp.setup(at, OPENING_LAMP_LINES[id])
	opening_lamp.spoke.connect(func(line: Array) -> void: narrated.emit(line))


## Built before the warmup finishes, so the dark lantern is one more thing the
## child can see from the path and not a first draw on the frame it is touched.
func _add_zone_lantern() -> void:
	var spec: Dictionary = ZONE_LANTERNS.get(id, {})
	if spec.is_empty():
		return
	var arch := AdventureContent.vec(definition.spawn)
	if not definition.portals.is_empty():
		arch = AdventureContent.vec(definition.portals[0].at)
	var approach := AdventureContent.vec(definition.spawn) - arch
	approach.y = 0.0
	if approach.length_squared() < 0.01:
		approach = Vector3(0, 0, -1)
	# Ten metres in from the arch, on the arrival side: the child meets the
	# lantern on the way out, not after walking past the door it opens.
	var at := arch + approach.normalized() * 10.0
	zone_lantern = ZoneLanternScript.new()
	zone_lantern.name = "ZoneLantern"
	zone_lantern.setup(self, id, at, String(spec.next), spec.light, spec.leave)
	zone_lantern.lit.connect(func(_zone: String, line: Array) -> void: narrated.emit(line))
	zone_lantern.relit_beat.connect(func(zone: String, opened: Array, hold: bool) -> void:
		relit_beat.emit(zone, zone_lantern.global_position, opened, hold)
	)
	zone_lantern.eater_state.connect(func(dark: bool) -> void: lantern_state.emit(dark))
	add_child(zone_lantern)
	var keeper_spot: Dictionary = MOSS_KEEPER_SPOTS.get(id, {})
	if not keeper_spot.is_empty():
		# 476: beside this zone's lantern on the side away from the worn trail
		# ribbon, toward the arriving child, facing the arrival with a small turn
		# toward the lantern. Measured: no keeper vertex sits inside the lantern's
		# 1.6 x 1.9 x 1.6 ZapTarget box, and the whole footprint is clear of the
		# ribbon (nearest point 0.54-0.88 m, alpha 0.0). Visual only: nothing
		# interactive is added.
		var toward_child := -approach.normalized()
		var side := Vector3(approach.z, 0.0, -approach.x).normalized()
		var keeper := MOSS_KEEPER.instantiate() as Node3D
		keeper.name = "MossKeeper"
		zone_lantern.add_child(keeper)
		keeper.position = side * float(keeper_spot.lateral) + toward_child * KEEPER_TOWARD
		# Feet on the ground at her own spot: the terrain can differ a little
		# from the lantern post's ground, and breath rises from this home height.
		keeper.position.y = _ground_at(at.x + keeper.position.x, at.z + keeper.position.z) - zone_lantern.position.y
		var turn := KEEPER_TURN if float(keeper_spot.lateral) >= 0.0 else -KEEPER_TURN
		var face := (toward_child - side * turn).normalized()
		keeper.rotation.y = atan2(face.x, face.z)
		zone_lantern.moss_keeper = keeper
		zone_lantern.moss_home = keeper.position


## 686: the Grove glide gap. Site chosen from the clearance scan in
## docs/qa/686/logs/site_scan.log and site_scan2.log: the strip x in [-42,-10],
## z in [-11,-9] holds nothing but flat ground (the nearest trunk is at
## (-4, -10), 3.4 m behind the last step). It does not move any Grove content.
func _add_glide_gap() -> void:
	if not OS.get_environment("STARLIGHT_QA_NO_GLIDE_GAP").is_empty():
		return
	var at := Vector3(-18.0, 0.0, -10.0)
	glide_gap = GlideGapScript.new()
	add_child(glide_gap)
	glide_gap.setup(at, _ground_at(at.x, at.z), Vector3(-1.0, 0.0, 0.0))
	glide_gap.rewarded.connect(func() -> void:
		narrated.emit(["", "The wind lantern is lit! The leaf carried you across."]))


func _add_meadow_answer() -> void:
	var arrival: Vector3 = AdventureContent.vec(definition.spawn)
	meadow_answer = load("res://world/grove_answer.gd").new()
	meadow_answer.name = "MeadowAnswer"
	add_child(meadow_answer)
	# The sign is a panel on a buried post: the -0.70 m the sweep reads is the
	# post's foot in the ground, and the panel sits high by design. Lifting the
	# sign to flush that foot would only raise the panel higher.
	# 444: the gold keyhole hoop moves 2.8 m off the arrival axis.
	# 719: the S-trail bows past the hoop, so the hoop moves south along the arrival
	# axis (x stays -2.8: the 444 bar pins it).
	# 721: the 720 audit found the 3D landing gap (qa_meadow_route, < 10 m) was
	# 10.03 m at z 22.60, so the hoop moves back north 0.2 m to z 22.80: 3D gap
	# about 9.87 m, 2D spawn 9.62 m, still 2.27 m off the bowed lane.
	meadow_answer.setup(arrival + Vector3(-2.8, 0.0, -4.2), 0.0)


# 627b: play collider for each arch leg base. Measured from island-arch.glb:
# the leg axes sit at arch-local x = ±2.00, z = 0; the base drum is a 10-gon
# with circumradius 0.668 and flat-face (inscribed) radius 0.540, from 0.02
# below to 0.28 above the arch origin; a narrower ring (circumradius 0.532)
# sits above it to 0.48 and the leg shaft above that leans to -z, reach 0.455.
# One cylinder per leg: radius 0.54 (the visible flats), height 0.60, centre
# at arch-local y 0.20 (spans -0.10..0.50): it stands from below the ground at
# the legs to the top of the visible base. Layer 1 (the child's collision
# layer), mask 0. No path, portal or art moves.
const ARCH_LEG_X_627B := 2.0
const ARCH_LEG_FOOT_RADIUS_627B := 0.54
const ARCH_LEG_FOOT_HEIGHT_627B := 0.60
const ARCH_LEG_FOOT_Y_627B := 0.20


func _add_portal(spec: Dictionary) -> void:
	var arch := Node3D.new()
	add_child(arch)
	arch.position = AdventureContent.vec(spec.at)
	arch.rotation.y = spec.yaw
	# 621: an optional sideways offset for the whole name sign stack, in world
	# metres [dx, dz], so one plate can sit clear of a foreground prop without
	# moving the arch, its portal, its collider or its worn path. Zero for
	# every arch that does not name it.
	var sign_shift := Vector3.ZERO
	if spec.has("sign_shift"):
		var sh: Array = spec["sign_shift"]
		var swx := float(sh[0])
		var swz := float(sh[1]) if sh.size() > 1 else 0.0
		var cyaw := cos(float(spec.yaw))
		var syaw := sin(float(spec.yaw))
		sign_shift = Vector3(swx * cyaw - swz * syaw, 0.0, swx * syaw + swz * cyaw)
	arch.set_meta("destination", spec.to)
	arch.set_meta("told", false)
	var locked: bool = not checkpoint.island_unlocked(spec.to)
	arch.set_meta("locked", locked)
	var glow := Scenery.material(AdventureContent.color(int(spec.color)), 0.42)
	# The repeated island arch is one authored, material-joined set piece. The
	# swirl, veil, lock thicket and title stay code-owned so travel and occlusion
	# behave exactly as before.
	var packed := load("res://assets/models/island-arch.glb") as PackedScene
	if packed != null:
		var arch_art: Node3D = packed.instantiate()
		# 462: the arch feet sat 0.19 mm above the Cove 'Walkable' terrain, so the
		# base faces fought the ground (22,595 cm2 at 0.19 mm). 4 mm is below the
		# eye's read and above any depth-buffer tie.
		arch_art.position.y = 0.004
		arch.add_child(arch_art)
	else:
		push_error("IslandRuntime: island-arch.glb is missing")
		var stone := Scenery.material(Color("#b9aa92"))
		var plinth := Scenery.material(Color("#68658a"))
		for side in [-1.0, 1.0]:
			Scenery.column(arch, 0.40, 2.52, Vector3(side * 2.05, 1.30, 0), stone, 8)
			Scenery.column(arch, 0.65, 0.24, Vector3(side * 2.05, 0.12, 0), plinth, 8)
		for i in 13:
			var angle := PI * i / 12
			var block := Scenery.box(arch, Vector3(0.53, 0.46, 0.73), Vector3(cos(angle) * 2.05, 2.62 + sin(angle) * 2.05, 0), stone)
			block.rotation.z = angle
	for side in [-1.0, 1.0]:
		Scenery.orb(arch, 0.19, Vector3(side * 2.05, 2.82, 0), glow)
	for side in [-1.0, 1.0]:
		var leg_body := StaticBody3D.new()
		leg_body.name = "ArchLegFoot" + ("L" if side < 0.0 else "R")
		leg_body.collision_layer = 1
		leg_body.collision_mask = 0
		var leg_cs := CollisionShape3D.new()
		leg_cs.name = "Foot"
		var leg_shape := CylinderShape3D.new()
		leg_shape.radius = ARCH_LEG_FOOT_RADIUS_627B
		leg_shape.height = ARCH_LEG_FOOT_HEIGHT_627B
		leg_cs.shape = leg_shape
		leg_body.add_child(leg_cs)
		leg_body.position = Vector3(side * ARCH_LEG_X_627B, ARCH_LEG_FOOT_Y_627B, 0.0)
		arch.add_child(leg_body)
	var swirl := Scenery.ring(arch, 1.54, 0.075, Vector3(0, 1.91, 0), glow)
	swirl.rotation.x = PI / 2
	swirl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	arch.set_meta("swirl", swirl)
	arch.set_meta("glow_mat", glow)
	var veil := glow.duplicate() as StandardMaterial3D
	veil.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	veil.albedo_color.a = 0.19
	arch.set_meta("veil_mat", veil)
	Scenery.orb(arch, 1.75, Vector3(0, 1.88, 0), veil).scale = Vector3(1, 1.06, 0.065)
	arch.set_meta("open_pulse", -1.0)
	if locked:
		var thicket := Node3D.new()
		arch.add_child(thicket)
		arch.set_meta("thicket", thicket)
		var moss := Scenery.material(Color("#576e78"))
		# 496: the seven leaning stems crossed their neighbours with their front
		# and back faces on one plane (0.00 mm coplanar pairs over up to 964 cm2
		# per arch, 6 arches per lock state): a shimmering bramble over every
		# locked arch. Each stem now sits 20 mm deeper than the last (z centre
		# 0.24 -> 0.18..0.30), so the 0.25 m deep stems still cross and still
		# read as one thicket, but no two stem faces lie within 15 mm of each
		# other (the scan tolerance and far past any z-fight range).
		for i in 7:
			var stem := Scenery.box(thicket, Vector3(0.21, 2.82, 0.25), Vector3((i - 3) * 0.49, 1.58, 0.24 + (i - 3) * 0.020), moss)
			stem.rotation.z = cos(i * 1.6) * 0.29
	var title := Label3D.new()
	# 323: the 3 m left/right stands read 22 / 23 px line height at font 52,
	# short of the 24 px floor. Raised to 60 (~15% larger glyphs), title raised
	# to 8.15 m and plate grown to 9.2 x 5.45 m at 7.53 m so its bottom edge
	# still sits just above the arch and the top margin stays ~10 px.
	# 346: grown once more by ~16% (font 66, pixel 0.0274) with the plate growth
	# and offset scaled from the same bottom anchor, so every measured margin
	# stays at least as large as 323's. The sign gains a wood and cream border
	# behind the same dark field, so it reads as a painted sign rather than a
	# floating label, without becoming a billboard.
	title.font_size = 66
	# 318: the name has to be read by a seven-year-old from the stand 288 shot it
	# from, 30.8 m away. 316 fixed the ink and left the glyphs 12-14 px tall, so
	# the world size doubles here: `pixel_size` 0.013 -> 0.026 makes the glyphs
	# 24-28 px at that stand. The name is set on two lines so the label keeps the
	# width it had — one line at twice the size would be a 15 m banner over a 4 m
	# arch.
	# 320: the 318 stand showed the arch's top ring and keystone cutting through
	# "Meadow" and the Falls wind column's translucent air cylinder (13% alpha,
	# double-sided, 6.25 m in front of the camera) washing the left half of both
	# lines. The title is raised to 7.90 m so the glyphs clear the arch, and it
	# sits on its own dark plate with cream ink, the plate and label drawn after
	# the translucent wind column (`render_priority`) so no pale veil crosses
	# the letters. Measurements and the three stands are in
	# `docs/qa/320-arch-name.md`.
	title.text = spec.title.replace(" ", "\n")
	title.pixel_size = 0.0274
	title.outline_size = 15
	title.outline_modulate = Color("#0d0907")
	title.modulate = Color("#fff8e6") if not locked else Color("#d6cfbf")
	title.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	# Draw order, low to high: wind column air (0), plate (2), dark rim (3),
	# cream fill (4). The fill must sit above the rim, or the rim's expanded
	# glyph covers the cream fill and the name reads as a dark ghost from some
	# camera angles (the 320 side stands showed exactly that). 515: the label and
	# the plate depth-test like any world object (kidseib2: signs drew over trees
	# and walls). The stack sits 0.49-0.62 m in front of the arch plane, so the
	# arch's own ring cannot cut it from the approach side, and `render_priority`
	# keeps the stack in order and above the translucent wind column.
	title.render_priority = 4
	title.outline_render_priority = 3
	title.no_depth_test = false
	arch.add_child(title)
	title.position = Vector3(0, 8.68, 0.62) + sign_shift
	arch.set_meta("title_label", title)
	# The plate: a plain dark field behind the two lines, billboarded with the
	# label, 9.2 x 5.45 m (the 323 glyph block measures about 8.2 x 4.1 m from
	# that stand). Its centre sits 0.62 m below the label origin, where the
	# label's own glyph block is centred, and it is pushed 0.5 m in front of the
	# arch plane (the title 0.1 m in front of the plate) so the nearer text always
	# draws in front of the plate and the plate covers the arch's top ring and
	# keystone instead of being cut by them. `render_priority` 2 draws it after
	# the wind column's air cylinder, so no pale veil crosses it.
	# 346: wood frame and cream inner rule, drawn behind the dark field (lower
	# render_priority) and billboarded with it. The dark plate stays the top
	# opaque layer and keeps its own 98% clean-field bar.
	# 621: the frame, rule and dark field widen by 0.60 m (11.88 / 11.58 /
	# 11.26 m wide, same heights), so "Pebblecount" keeps a clear margin at
	# both ends instead of its last "t" touching the plate border. Text size,
	# height and world placement are unchanged.
	var frame_layers: Array = [
		[Vector2(11.88, 6.94), Color("#6e4f33"), 1.2],
		[Vector2(11.58, 6.64), Color("#efdfbd"), 1.5],
	]
	# 462: each stack layer is pushed a few centimetres along its own billboard
	# normal (render_priority still fixes the stack order; 515 depth-tests all of
	# them), so the wood, cream and dark quads are no longer coplanar in depth
	# (measured 729,072 cm2 at 0.00 mm between the frame and the dark plate).
	for layer_index in frame_layers.size():
		var layer: Array = frame_layers[layer_index]
		var frame := MeshInstance3D.new()
		frame.name = "TitleFrame"
		var frame_quad := QuadMesh.new()
		frame_quad.size = layer[0] as Vector2
		frame_quad.center_offset = Vector3(0, 0, -0.02 + 0.03 * float(layer_index))
		frame.mesh = frame_quad
		var frame_mat := StandardMaterial3D.new()
		frame_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		frame_mat.albedo_color = layer[1] as Color
		frame_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		frame_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		frame_mat.disable_receive_shadows = true
		frame_mat.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
		frame_mat.render_priority = int(layer[2])
		frame_mat.no_depth_test = false
		frame.material_override = frame_mat
		frame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		arch.add_child(frame)
		frame.position = Vector3(0, 7.96, 0.49) + sign_shift
	var plate := MeshInstance3D.new()
	plate.name = "TitlePlate"
	var quad := QuadMesh.new()
	quad.size = Vector2(11.26, 6.32)
	quad.center_offset = Vector3(0, 0, 0.04)
	plate.mesh = quad
	var plate_mat := StandardMaterial3D.new()
	plate_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	plate_mat.albedo_color = Color("#1c1612")
	plate_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	plate_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	plate_mat.disable_receive_shadows = true
	plate_mat.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	plate_mat.render_priority = 2
	plate_mat.no_depth_test = false
	plate.material_override = plate_mat
	plate.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	arch.add_child(plate)
	plate.position = Vector3(0, 7.96, 0.5) + sign_shift
	arch.set_meta("title_plate", plate)
	if checkpoint.stars.has(spec.to):
		Scenery.orb(arch, 0.26, Vector3(0, 6.55, 0), glow)
	portals.append(arch)


func _add_page_story() -> void:
	if id != "words":
		return
	page_puff_friend = friends_by_id.get("Friend1") as Node3D
	if not is_instance_valid(page_puff_friend):
		return
	page_story = PagePuffStory.new()
	page_story.name = "PagePuffStory"
	# Keep the stand outside the nearby Storykeeper lesson's 10.5 m prompt
	# radius; otherwise its instruction can take the voice channel back while
	# Page Puff is still speaking. Page Puff remains on the stand's right shoulder.
	var stand_at: Vector3 = page_puff_friend.position + Vector3(-4.5, 0, 2.8)
	stand_at.y = _ground_at(stand_at.x, stand_at.z)
	page_story.position = stand_at
	# Face due south, down the broad approach from the Words arrival. Facing the
	# far spawn point would turn Page Puff behind the card board from the walk-up.
	page_story.rotation.y = 0.0
	add_child(page_story)
	var found := ""
	for page_id: String in [PagePuffStory.MOSSY, PagePuffStory.STARRY]:
		if checkpoint.story_pages.has(page_id):
			found = page_id
			break
	page_story.setup(found)
	page_story.chosen.connect(_on_page_story_chosen)
	page_story.retold.connect(func(line: Array) -> void: narrated.emit(line))


## Page Puff's choice is remembered as exactly one Story page. The unchosen
## ending has no target any more, so a later retell cannot rewrite the choice.
func _on_page_story_chosen(page_id: String) -> void:
	if page_id != PagePuffStory.MOSSY and page_id != PagePuffStory.STARRY:
		return
	# `_choose` emits once and then makes both targets inert, so this is the
	# only writer. The save and the narrative flag move together.
	checkpoint.story_pages[page_id] = true
	checkpoint.story[page_id] = true
	checkpoint.write()
	if is_instance_valid(page_puff_friend) and page_puff_friend.has_method("react"):
		page_puff_friend.react("excited", 4.0)
	if is_instance_valid(honey):
		honey.perform("curious", 3.2)
	narrated.emit(PagePuffStory.LINES[page_id])


## Two resident beats live in their own corners: Bramble Puff's quiet dell and
## Snow Puff's warm spot. They are built after the friends so the resident is
## already standing in its authored place. The prop is scenery, not a landmark
## or a lesson, and the page is paid by the island's single save writer.
func _add_character_beat() -> void:
	if id != "grove" and id != "peaks":
		return
	var data := CharacterBeat.spec(id)
	if data.is_empty():
		return
	character_beat_friend = friends_by_id.get(str(data.get("friend", ""))) as Node3D
	if not is_instance_valid(character_beat_friend):
		return
	character_beat = CharacterBeat.new()
	character_beat.name = "CharacterBeat"
	# 444: the Peaks Snow Puff hearth moves a further 3 m off the entry lane.
	var at := character_beat_friend.position + Vector3(-3.2, 0, -6.4)
	if id == "peaks":
		at += Vector3(-3.0, 0, 0)
	# Use the terrain layer, not every collider: a tree canopy under this corner
	# would otherwise place the whole prop in the air. This inward shelf is flat
	# enough that the bed's base stays on the ground from a child's eye height.
	var ground := _terrain_height(at.x, at.z)
	at.y = ground if ground != INF else _ground_at(at.x, at.z)
	character_beat.position = at
	var middle := AdventureContent.vec(definition.center)
	# Bramble's dell sits beside the Grove puzzle. Face the resident instead of
	# the island centre so the board is read from the open dell, not from under
	# the puzzle frame that fills the inward view.
	var face := character_beat_friend.position if id == "grove" else middle
	character_beat.rotation.y = atan2(face.x - at.x, face.z - at.z)
	character_beat.setup(id, checkpoint.story_pages.has(str(data.get("page", ""))))
	add_child(character_beat)
	character_beat.narrated.connect(func(line: Array) -> void: narrated.emit(line))
	character_beat.page_earned.connect(_on_character_beat_earned)


func _on_character_beat_earned(page_id: String) -> void:
	if page_id.is_empty():
		return
	checkpoint.story_pages[page_id] = true
	checkpoint.story[page_id] = true
	checkpoint.write()
	if is_instance_valid(character_beat_friend):
		var index := friends.find(character_beat_friend)
		if index >= 0 and index < friend_hops.size():
			friend_hops[index] = 1.35
	if is_instance_valid(honey):
		honey.perform("curious", 3.0)


func _add_friends() -> void:
	var cast: Node3D = load("res://assets/models/%s-friends.glb" % id).instantiate()
	add_child(cast)
	for spec: Dictionary in definition.friends:
		var friend := cast.find_child(spec.id, true, false) as Node3D
		friend.position = AdventureContent.vec(spec.at)
		var target := ZapTarget.new(Vector3(2, 1.7, 2))
		friend.add_child(target)
		target.position.y = 0.7
		target.zapped.connect(_greet.bind(friends.size(), spec.fact))
		_decorate_friend(friend)
		RenderStyle.blob_shadow(friend, 0.72, 0.24)
		_keep_out(friend)
		friends.append(friend)
		friends_by_id[str(spec.get("id", ""))] = friend
		friend_hops.append(0.0)


func _decorate_friend(friend: Node3D) -> void:
	# 454: a rebuilt one-mesh Puff carries its mouth, cheeks, shoes and tuft in
	# its baked mesh and atlas, so the old six loose primitives are skipped.
	# The GLB names the child Body; Godot's scene importer keeps one Body and
	# renames later duplicates across the scene (Body2, Body3, Body4), so find
	# the direct mesh child by class and name prefix, not by exact name.
	for child in friend.get_children():
		if not (child is MeshInstance3D):
			continue
		var baked_body := child as MeshInstance3D
		if baked_body.mesh == null or baked_body.mesh.get_surface_count() == 0 or not String(baked_body.name).begins_with("Body"):
			continue
		var baked_mat: Material = baked_body.mesh.surface_get_material(0)
		if baked_mat is BaseMaterial3D and (baked_mat as BaseMaterial3D).albedo_texture != null:
			return
	var ink := Scenery.material(Color("#25283d"))
	var blush := Scenery.material(Color("#ff9fb2"), 0.55)
	var foot := Scenery.material(Color("#6c5b7b"))
	var mouth := Scenery.orb(friend, 0.12, Vector3(0, 0.47, 0.60), ink)
	mouth.scale = Vector3(1.35, 0.45, 0.32)
	for side in [-1.0, 1.0]:
		var cheek := Scenery.orb(friend, 0.10, Vector3(side * 0.33, 0.55, 0.51), blush)
		cheek.scale = Vector3(1.3, 0.75, 0.4)
		var shoe := Scenery.orb(friend, 0.14, Vector3(side * 0.22, 0.08, 0.28), foot)
		shoe.scale = Vector3(1.1, 0.7, 1.35)
	var tuft_mesh := PrismMesh.new()
	tuft_mesh.size = Vector3(0.28, 0.36, 0.20)
	var tuft := Scenery.place(friend, tuft_mesh, Vector3(0, 1.30, 0.08), blush)
	tuft.rotation.z = PI


func _keep_out(friend: Node3D) -> void:
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	cylinder.radius = 0.78
	cylinder.height = 1.5
	shape.shape = cylinder
	shape.position.y = 0.75
	body.add_child(shape)
	friend.add_child(body)


func _greet(index: int, recording: Array) -> void:
	friend_hops[index] = 1.0
	if is_instance_valid(honey):
		honey.react("greet")
	narrated.emit(recording)


func _add_discovery(spec: Dictionary) -> void:
	var treasure := Node3D.new()
	add_child(treasure)
	treasure.position = AdventureContent.vec(spec.at) + Vector3.UP * 0.68
	var shiny := Scenery.material(AdventureContent.color(int(spec.color)), 0.40)
	match spec.trophy:
		"lamp":
			var lantern := WishingLights.LANTERN.instantiate() as Node3D
			treasure.add_child(lantern)
			lantern.position.y = -0.24
			lantern.scale = Vector3.ONE * 0.36
		"book":
			Scenery.box(treasure, Vector3(0.63, 0.16, 0.48), Vector3.ZERO, shiny)
		"ribbon":
			# A narrow ribbon with a split tail and a gold ring. The V of the
			# tail is what reads at collectible size, not the colour alone.
			var strip := Scenery.box(treasure, Vector3(0.26, 0.72, 0.045), Vector3(0, 0.08, 0), shiny)
			strip.rotation.z = 0.12
			var tail_left := Scenery.box(treasure, Vector3(0.19, 0.42, 0.045), Vector3(-0.09, -0.43, 0), shiny)
			tail_left.rotation.z = 0.32
			var tail_right := Scenery.box(treasure, Vector3(0.19, 0.42, 0.045), Vector3(0.09, -0.43, 0), shiny)
			tail_right.rotation.z = -0.32
			var ring := TorusMesh.new()
			ring.inner_radius = 0.09
			ring.outer_radius = 0.14
			Scenery.place(treasure, ring, Vector3(0, 0.50, 0), Scenery.material(Color("#ffd36e"), 0.6))
		"lantern", "chime":
			Scenery.column(treasure, 0.24, 0.49, Vector3.ZERO, shiny, 7)
		"starwell":
			# A low stone well with a bright water ring. The old "chime" column
			# read as a painted post, which is wrong for a place wishes fall into.
			var well := CylinderMesh.new()
			well.top_radius = 0.34
			well.bottom_radius = 0.43
			well.height = 0.28
			well.radial_segments = 16
			Scenery.place(treasure, well, Vector3(0, -0.08, 0), Scenery.material(Color("#8d8078")))
			var rim := TorusMesh.new()
			rim.inner_radius = 0.23
			rim.outer_radius = 0.36
			Scenery.place(treasure, rim, Vector3(0, 0.09, 0), shiny)
			Scenery.orb(treasure, 0.21, Vector3(0, 0.06, 0), Scenery.material(Color("#bff4ff"), 0.62)).scale.y = 0.18
			for spark in 3:
				Scenery.orb(treasure, 0.035, Vector3(-0.11 + spark * 0.11, 0.13, 0.04), Scenery.material(Color("#fff3b0"), 0.8))
		"boat":
			# 470: both Paper Boat finds are one authored GLB with two roots of
			# the same shape: the warm ordinary Words boat and the cooler moonlit
			# Hollow recolour (tools/build_paper_boat.py). The find node, its
			# position, spin and proximity pickup are unchanged.
			var boats := load("res://assets/models/paper-boat.glb") as PackedScene
			if boats != null:
				var scene := boats.instantiate()
				var wanted := "MoonPaperBoat" if id == "hollow" else "PaperBoat"
				var model := scene.find_child(wanted, true, false) as Node3D
				if model != null:
					scene.remove_child(model)
					model.position = Vector3.ZERO
					# 478: drop the instantiated scene root as owner so adding the
					# boat to the treasure node cannot print an owner warning.
					model.owner = null
					treasure.add_child(model)
				scene.queue_free()
		"cup":
			Scenery.column(treasure, 0.21, 0.30, Vector3(0, -0.05, 0), shiny, 12)
			var cup_handle := TorusMesh.new()
			cup_handle.inner_radius = 0.10
			cup_handle.outer_radius = 0.145
			var cup_loop := Scenery.place(treasure, cup_handle, Vector3(0.22, 0.02, 0), shiny)
			cup_loop.rotation.y = PI / 2
			Scenery.orb(treasure, 0.035, Vector3(0.05, 0.30, 0), Scenery.material(Color("#f6ffe9"), 0.5))
		"bell":
			# A flared skirt, a crown loop and a clapper. The shared "chime"
			# column read as a painted post at this size, which is wrong for a
			# find whose whole joke is that it rings.
			var bell_mesh := CylinderMesh.new()
			bell_mesh.top_radius = 0.13
			bell_mesh.bottom_radius = 0.31
			bell_mesh.height = 0.46
			bell_mesh.radial_segments = 18
			Scenery.place(treasure, bell_mesh, Vector3(0, 0.02, 0), shiny)
			var crown := TorusMesh.new()
			crown.inner_radius = 0.055
			crown.outer_radius = 0.092
			var crown_loop := Scenery.place(treasure, crown, Vector3(0, 0.29, 0), shiny)
			crown_loop.rotation.x = PI / 2
			Scenery.orb(treasure, 0.045, Vector3(0, -0.22, 0), Scenery.material(Color("#6b452c"), 0.65))
		"droplet":
			# A teardrop with one gold splash ring: at collectible size the point
			# and the ripple say "drop" before the colour does.
			var drop := Scenery.orb(treasure, 0.30, Vector3(0, 0.02, 0), shiny)
			drop.scale = Vector3(0.84, 1.28, 0.84)
			var point := CylinderMesh.new()
			point.top_radius = 0.015
			point.bottom_radius = 0.155
			point.height = 0.27
			point.radial_segments = 12
			Scenery.place(treasure, point, Vector3(0, 0.38, 0), shiny)
			var splash := Scenery.ring(treasure, 0.34, 0.035, Vector3(0, -0.30, 0), Scenery.material(Color("#ffd36e"), 0.6))
			splash.rotation.x = PI * 0.5
			Scenery.orb(treasure, 0.055, Vector3(0.31, -0.10, 0.04), shiny)
			Scenery.orb(treasure, 0.040, Vector3(-0.26, -0.05, 0.12), shiny)
		"mask":
			# A porcelain theatre mask with a gold rim, two dark almond eyes and
			# a pair of red side ribbons. The pale face is deliberately not the
			# same orange as Honey, so the find cannot read as a creature.
			var face := Scenery.orb(treasure, 0.34, Vector3.ZERO, Scenery.material(Color("#f2dfbd"), 0.58))
			face.scale = Vector3(0.92, 1.20, 0.38)
			# A flat gold plate behind the face gives the mask a real rim from
			# every angle; a torus read as a side handle when the treasure spun.
			var rim := CylinderMesh.new()
			rim.top_radius = 0.36
			rim.bottom_radius = 0.36
			rim.height = 0.024
			rim.radial_segments = 32
			var rim_node := Scenery.place(treasure, rim, Vector3(0, 0.0, -0.004), Scenery.material(Color("#ffd36e"), 0.55))
			rim_node.rotation = Vector3(PI / 2, 0, 0)
			rim_node.scale = Vector3(1.0, 1.0, 1.28)
			# The mask is a face: hold it toward the path instead of spinning it
			# edge-on like a coin.
			treasure.set_meta("fixed_front", true)
			var eye := Scenery.material(Color("#241d22"), 0.92)
			for side in [-1.0, 1.0]:
				var socket := Scenery.orb(treasure, 0.095, Vector3(side * 0.13, 0.09, 0.13), eye)
				socket.scale = Vector3(0.72, 1.10, 0.42)
				var ribbon := Scenery.box(treasure, Vector3(0.34, 0.09, 0.035), Vector3(side * 0.35, -0.12, 0.03), Scenery.material(Color("#b9384a"), 0.85))
				ribbon.rotation.z = side * 0.20
			var brow := Scenery.box(treasure, Vector3(0.46, 0.055, 0.04), Vector3(0, 0.23, 0.14), Scenery.material(Color("#ffd36e"), 0.55))
			brow.rotation.z = 0.04
		"bottle":
			# A green glass bottle with a cork and a cream scroll inside. The
			# low-tide find has to read as mail, not a spare lantern.
			var bottle_mesh := CylinderMesh.new()
			bottle_mesh.top_radius = 0.14
			bottle_mesh.bottom_radius = 0.22
			bottle_mesh.height = 0.52
			bottle_mesh.radial_segments = 14
			Scenery.place(treasure, bottle_mesh, Vector3(0, -0.10, 0), shiny)
			var neck := CylinderMesh.new()
			neck.top_radius = 0.075
			neck.bottom_radius = 0.11
			neck.height = 0.19
			neck.radial_segments = 12
			Scenery.place(treasure, neck, Vector3(0, 0.25, 0), shiny)
			var cork := Scenery.column(treasure, 0.065, 0.09, Vector3(0, 0.38, 0), Scenery.material(Color("#c09a61"), 0.9), 10)
			cork.rotation.z = 0.04
			var scroll := Scenery.box(treasure, Vector3(0.24, 0.25, 0.035), Vector3(0, -0.08, 0.20), Scenery.material(Color("#f4e6c8"), 0.8))
			scroll.rotation.z = -0.18
			Scenery.box(treasure, Vector3(0.12, 0.018, 0.012), Vector3(0, 0.01, 0.222), Scenery.material(Color("#8b3f2f"), 0.9))
		"button":
			# A brass coat button with four thread holes and a loose loop: the
			# joke is that a cloud lost it, so it must look ordinary and specific.
			var disc := CylinderMesh.new()
			disc.top_radius = 0.30
			disc.bottom_radius = 0.30
			disc.height = 0.075
			disc.radial_segments = 20
			var plate := Scenery.place(treasure, disc, Vector3.ZERO, shiny)
			# Stand the disc on its edge so the child sees the four holes, not a
			# flying saucer. The face points along +Z, toward the approach path.
			plate.rotation.x = PI * 0.5
			var hole_mat := Scenery.material(Color("#2d241b"), 0.9)
			for hx in [-0.10, 0.10]:
				for hy in [-0.10, 0.10]:
					Scenery.orb(treasure, 0.040, Vector3(hx, hy, 0.058), hole_mat)
			# A cream cross-stitch through the holes. The first rim ring read as a
			# smiley face from the path; the stitch is the detail that says button.
			var cotton := Scenery.material(Color("#f5e6c7"), 0.75)
			var stitch_a := Scenery.box(treasure, Vector3(0.42, 0.055, 0.022), Vector3(0, 0, 0.070), cotton)
			stitch_a.rotation.z = PI * 0.25
			var stitch_b := Scenery.box(treasure, Vector3(0.42, 0.055, 0.022), Vector3(0, 0, 0.070), cotton)
			stitch_b.rotation.z = -PI * 0.25
			var shank := Scenery.column(treasure, 0.055, 0.16, Vector3(0, 0.36, 0), shiny, 8)
			shank.rotation.z = 0.2
		"kettle":
			var body := Scenery.orb(treasure, 0.35, Vector3.ZERO, shiny)
			body.scale = Vector3(1.0, 0.78, 1.0)
			Scenery.orb(treasure, 0.16, Vector3(0, 0.29, 0), Scenery.material(Color("#f8df9a"), 0.7))
			var spout := Scenery.box(treasure, Vector3(0.46, 0.13, 0.13), Vector3(0.33, 0.08, 0.0), Scenery.material(Color("#c77a35"), 0.58))
			spout.rotation.z = 0.32
			var handle := TorusMesh.new()
			handle.inner_radius = 0.19
			handle.outer_radius = 0.25
			var loop := Scenery.place(treasure, handle, Vector3(0, 0.36, 0), shiny)
			loop.rotation.x = PI / 2
			for puff in 3:
				Scenery.orb(treasure, 0.065, Vector3(0.52, 0.38 + puff * 0.16, 0.0), Scenery.material(Color("#f1fff8"), 0.55))
		"paperstar":
			# A folded paper star: two crossed plates make an eight-point silhouette
			# from the approach, a cream fold at the centre and a warm ring behind so
			# it reads at ten metres. Held face-on to the path, not spinning edge-on.
			treasure.set_meta("fixed_front", true)
			for turn in 2:
				var plate := Scenery.box(treasure, Vector3(0.62, 0.16, 0.024), Vector3(0, 0.10 + 0.03 * turn, 0.012 * turn), shiny)
				plate.rotation.z = 0.0 if turn == 0 else PI * 0.25
			Scenery.orb(treasure, 0.10, Vector3(0, 0.13, 0.04), Scenery.material(Color("#fff3c6"), 0.55))
			var glow := Scenery.ring(treasure, 0.44, 0.028, Vector3(0, 0.13, -0.02), Scenery.material(Color("#ffe6a8"), 0.6))
			glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		"pebble":
			# A smooth warm pebble: one flattened stone, a pale worn top and a thin
			# seam, so it reads as a stone and not as a second lantern.
			var stone := Scenery.orb(treasure, 0.30, Vector3(0, 0.02, 0), shiny)
			stone.scale = Vector3(1.35, 0.66, 1.0)
			var worn := Scenery.orb(treasure, 0.17, Vector3(-0.05, 0.15, 0.10), Scenery.material(Color("#f6e2b8"), 0.6))
			worn.scale = Vector3(1.25, 0.35, 1.0)
			var seam := Scenery.box(treasure, Vector3(0.44, 0.02, 0.02), Vector3(0.0, 0.10, 0.26), Scenery.material(Color("#8a6a4a"), 0.85))
			seam.rotation.z = 0.18
			var halo := Scenery.ring(treasure, 0.38, 0.02, Vector3(0, -0.16, 0), Scenery.material(Color("#ffe6a8"), 0.55))
			halo.rotation.x = PI * 0.5
			halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_:
			Scenery.orb(treasure, 0.31, Vector3.ZERO, shiny).scale = Vector3(1.0, 1.28, 0.91)
	secrets[spec.id] = treasure
	secret_specs[spec.id] = spec


func _attach_stage(spec: Dictionary) -> void:
	var closed := stage_art.find_child("Puzzle%dClosed" % int(spec.art), true, false) as Node3D
	var open := stage_art.find_child("Puzzle%dOpen" % int(spec.art), true, false) as Node3D
	stage_parts[spec.id] = [closed, open]
	# Warm the baked art into the island palette and stand authored stone where it
	# shipped flat grey discs that read as slabs at the rim (QA-008, QA-020).
	StageDressing.dress(closed, definition.palette, hash(spec.id))
	StageDressing.dress(open, definition.palette, hash(spec.id) + 7)
	var colliders: Array[StaticBody3D] = []
	for stage: Node3D in [closed, open]:
		var surface := stage.find_child("WalkSurface", true, false) as MeshInstance3D
		if surface:
			surface.hide()
			surface.create_trimesh_collision()
			colliders.append(surface.get_child(0))
		else:
			colliders.append(null)
	stage_colliders[spec.id] = colliders
	_stage_state(spec.id, checkpoint.solved.has(spec.id))
	var steps: Array[Node3D] = []
	for step in range(1, int(spec.get("physical_steps", 1))):
		var part := stage_art.find_child("Puzzle%dStep%d" % [int(spec.art), step], true, false) as Node3D
		if part:
			part.hide()
			# These optional intermediate surfaces are replaced by the full
			# collision surface when the whole mechanism opens.
			var mesh := part.find_child("WalkSurface", true, false) as MeshInstance3D
			if mesh:
				mesh.hide()
				mesh.create_trimesh_collision()
				mesh.get_child(0).set_deferred("collision_layer", 0)
			steps.append(part)
	partial_stages[spec.id] = steps


func _hide_unused_stages() -> void:
	# Puzzle art ships every mechanism the source scene ever had; only the ones this
	# zone attaches get driven, so the rest would hang in the air as loose plates.
	if stage_art == null:
		return
	var keep: Array[Node] = []
	for pair: Array in stage_parts.values():
		for part in pair:
			if part != null:
				keep.append(part)
	for steps: Array in partial_stages.values():
		for part: Node in steps:
			if part != null:
				keep.append(part)
	for node in stage_art.find_children("Puzzle*", "Node3D", true, false):
		if not keep.has(node):
			node.visible = false
			# 541: an unused mechanism never shows, so its camera occluders sleep.
			for guard in node.find_children("*", "StaticBody3D", true, false):
				var unused_body := guard as StaticBody3D
				if unused_body != null and unused_body.has_meta("camera_occluder"):
					unused_body.collision_layer = 0
	# The imported grove puzzle shells include a giant translucent "pocket" that
	# is meant to be an interior backdrop; in the open it projects across most of
	# the screen as a hard-edged green wedge. Nothing gameplay depends on it.
	for shell in stage_art.find_children("pocket-static*", "MeshInstance3D", true, false):
		(shell as MeshInstance3D).visible = false


func _stage_state(key: String, open: bool) -> void:
	var stages: Array = stage_parts[key]
	var colliders: Array = stage_colliders[key]
	for part: Node3D in partial_stages.get(key, []):
		_show_partial(part, false)
	for i in 2:
		var visible_stage := (i == 1) == open
		stages[i].visible = visible_stage
		if colliders[i]:
			colliders[i].set_deferred("collision_layer", 1 if visible_stage else 0)
		# 541: a stage group that was hidden at build gets its camera occluders
		# the first time it shows, so a hidden mechanism never blocks the camera.
		if visible_stage:
			for part in stages[i].find_children("*", "MeshInstance3D", true, false):
				if _is_scenery_solid_541(part as MeshInstance3D):
					attach_camera_occluder(part as MeshInstance3D)
		for guard in stages[i].find_children("*", "StaticBody3D", true, false):
			var body := guard as StaticBody3D
			if body != null and body.has_meta("camera_occluder"):
				body.set_deferred("collision_layer", 128 if visible_stage else 0)


func _add_sparkles() -> void:
	sparkles = MultiMeshInstance3D.new()
	sparkles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sparkles)
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	var jewel := PrismMesh.new()
	jewel.size = Vector3(0.33, 0.49, 0.30)
	jewel.material = Scenery.material(Color("#ffe286"), 0.95)
	multimesh.mesh = jewel
	multimesh.instance_count = definition.sparkles.size()
	sparkles.multimesh = multimesh
	for i in definition.sparkles.size():
		if not checkpoint.collected.has("%s:%d" % [id, i]):
			active_sparkles[i] = AdventureContent.vec(definition.sparkles[i])
		multimesh.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ZERO), Vector3.ZERO))


## The opening arc gets a layer that is not a lesson: pickups, landing pads,
## breakables, a clatter stack and a bonkable resident along the walking line.
## It is added to the same three zones the child sees first, so density is a
## property of travel rather than a single decorated hub.
func _add_fun_pass() -> void:
	if id not in ["meadow", "grove", "words"]:
		return
	fun_pass = FunPass.new()
	fun_pass.name = "FunPass"
	fun_pass.setup(id, definition, checkpoint, get_tree().get_first_node_in_group("explorer") as Explorer, Callable(self, "_ground_at"))
	fun_pass.narrated.connect(func(line: Array) -> void: narrated.emit(line))
	fun_pass.prize_taken.connect(func(at: Vector3, big: bool, streak: int, total: int) -> void:
		prize_taken.emit(at, big, streak, total)
	)
	fun_pass.milestone.connect(func(count: int) -> void: milestone.emit(count))
	add_child(fun_pass)


## Piece 234: silence a zone that is about to be cached or freed. A buried sound
## belongs to a place the child has left, and a player still running out of the
## tree is what 233 logged as an engine error on every landing.
func stop_audio() -> void:
	for node in find_children("*", "AudioStreamPlayer", true, false):
		(node as AudioStreamPlayer).stop()
	for node in find_children("*", "AudioStreamPlayer3D", true, false):
		(node as AudioStreamPlayer3D).stop()


func _tick_sparkles(player: Vector3, delta: float) -> void:
	for index: int in active_sparkles.keys():
		var point: Vector3 = active_sparkles[index]
		var distance := point.distance_to(player)
		if distance < 1.12:
			active_sparkles.erase(index)
			sparkles.multimesh.set_instance_transform(index, Transform3D(Basis.IDENTITY.scaled(Vector3.ZERO), point))
			sparkle_found.emit("%s:%d" % [id, index])
			continue
		if distance < (7.3 if checkpoint.upgrades.has("magnet") else 3.3):
			point = point.lerp(player, 1.0 - exp(-delta * 6.0))
			active_sparkles[index] = point
		var sway := Vector3.UP * sin(time * 2.6 + index) * 0.13
		sparkles.multimesh.set_instance_transform(index, Transform3D(Basis(Vector3.UP, time + index), point + sway))


func refresh_portals() -> Array[String]:
	var opened: Array[String] = []
	for portal in portals:
		var destination: String = portal.get_meta("destination")
		if portal.get_meta("locked") and checkpoint.island_unlocked(destination):
			portal.set_meta("locked", false)
			portal.set_meta("told", false)
			portal.set_meta("open_pulse", 0.0)
			portal_open_events += 1
			var thicket: Node = portal.get_meta("thicket")
			if is_instance_valid(thicket):
				thicket.queue_free()
			var label: Label3D = portal.get_meta("title_label")
			if is_instance_valid(label):
				# 320: the unlocked ink is the cream the plate is built with.
				label.modulate = Color("#fff3d9")
			opened.append(destination)
	return opened


func unlock_hollow() -> void:
	refresh_portals()


## 238: the four finds that live inside an island. Each is a small built thing in
## ground the placement scan found empty, 2–12 m off the worn trail, and each is
## taken with the bundle's own hold, so no control is added and the pad and the
## touch button already work.
##
## The Falls' find is the glide-only one: it sits on the top of a new stone pillar
## two metres below the wind perch, seven and a half metres out from the perch's
## edge. A jump from that edge carries about six metres and lands on the Falls
## floor; the sail carries her onto the top. `docs/qa/238-secrets.md` holds the
## numbers, and the meadow's own stone and the market's honey drop are built by
## the hub because they stand in the Meadow's world.
const FINDS := {
	"falls": {
		"flag": "find-falls-wind",
		"kind": "wind-shell",
		"cover": "ledge",
		"ledge": true,
	},
	"peaks": {
		"flag": "find-peaks-cairn",
		"at": Vector3(-14.0, 0.0, -14.0),
		"kind": "tin-bell",
		"cover": "cairn",
		"find_at": Vector3(0.52, 0.0, 0.42),
		"yaw": 0.4,
	},
	"words": {
		"flag": "find-words-shade",
		"at": Vector3(18.0, 0.0, 22.0),
		"kind": "paper-bird",
		"cover": "board",
		"find_at": Vector3(0.10, 0.0, 0.42),
		"yaw": -0.6,
	},
	"cove": {
		"flag": "find-cove-pool",
		"at": Vector3(14.0, 0.0, 6.0),
		"kind": "sea-glass",
		"cover": "pool",
		"yaw": 0.0,
	},
}
## The wind ledge, in plan. Its top is 1.3 m under the perch's own top; its near
## edge stands 10.47 m from the take-off on the perch's rim, which is 1.09 m past
## the furthest a plain jump from that rim crosses the ledge's height (9.38 m,
## measured), and it is deep enough that the sail's own footing is well inside
## it. A plain jump also lands 4.94 m under the top, on the Falls floor.
## `docs/qa/238-secrets.md` holds every number.
const FIND_LEDGE := Vector3(24.0, 0.0, 36.2)
const FIND_LEDGE_SIZE := Vector2(6.0, 7.5)
## 1.3 m: the drop sets both reaches. A bigger drop lets the jump reach further
## (it falls longer) while the sail reaches much further still, so the window
## between them is narrow at a small drop and wide at a large one — but a large
## drop pushes the sail past any ledge short enough to read as a ledge.
const FIND_LEDGE_DROP := 1.3


var roll_stands: Array = []


func _add_roll_stands() -> void:
	var rows: Array = definition.get("rolls", [])
	if rows.is_empty():
		return
	var script: GDScript = preload("res://world/roll_stand.gd")
	for row: Dictionary in rows:
		if not bool(row.get("placed", false)):
			continue
		var stand: Node3D = script.new()
		stand.name = "Roll_" + String(row.get("id", "stand"))
		stand.setup(checkpoint, row)
		add_child(stand)
		roll_stands.append(stand)


func _tick_roll_stands(delta: float, explorer: Explorer) -> void:
	for stand in roll_stands:
		if is_instance_valid(stand):
			stand.tick(delta, explorer)


func _add_finds() -> void:
	if not FINDS.has(id):
		return
	var spec: Dictionary = FINDS[id].duplicate()
	spec["zone"] = id
	if bool(spec.get("ledge", false)):
		_add_find_ledge()
		if not is_instance_valid(find_ledge):
			return
		spec["at"] = Vector3(FIND_LEDGE.x, find_ledge.get_meta("top", 0.0), FIND_LEDGE.z)
		spec["on_top"] = true
	var find := FoundSecret.new()
	find.name = "Find"
	find.setup(checkpoint, spec)
	find.found.connect(func(at: Vector3) -> void: find_taken.emit(at))
	add_child(find)
	finds.append(find)


## The glide-only ledge. A stone pillar in the empty grass north-east of the wind
## perch, its top two metres below the perch's: close enough that the child on the
## perch sees it and wants it, far enough that only the sail crosses the gap.
## Solid on purpose — it is the one surface in this piece a child lands on —
## layer 1, mask 0, exactly like the perch's own body.
func _add_find_ledge() -> void:
	var ground := _terrain_height(FIND_LEDGE.x, FIND_LEDGE.z)
	if not is_finite(ground):
		ground = _ground_at(FIND_LEDGE.x, FIND_LEDGE.z)
	# The far half of the sill overhangs the slope into the valley, so the stone
	# is rooted at the lowest ground under its own footprint, not at the middle.
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		var sample := _terrain_height(FIND_LEDGE.x + corner.x * FIND_LEDGE_SIZE.x * 0.5, FIND_LEDGE.z + corner.y * FIND_LEDGE_SIZE.y * 0.5)
		if is_finite(sample):
			ground = minf(ground, sample)
	var perch_top := ground + 6.45
	if is_instance_valid(wind_perch):
		perch_top = wind_perch.position.y + 6.45
	var top := perch_top - FIND_LEDGE_DROP
	# The foot sits a metre into the ground so the stone cannot show a gap on a
	# slope; the top is what the child stands on and what the probe reads.
	var foot := ground - 1.0
	var height := maxf(1.2, top - foot)
	var stone := Scenery.material(AdventureContent.color(int(definition.palette.get("edge", 0xE4D5B8))).lerp(AdventureContent.color(int(definition.palette.get("trunk", 0x7D6E58))), 0.34), 0.92)
	var pale := Scenery.material(AdventureContent.color(int(definition.palette.get("edge", 0xE4D5B8))).lightened(0.06), 0.92)
	var moss := Scenery.material(Color("#6f8f52"), 0.10)
	find_ledge = Node3D.new()
	find_ledge.name = "FindLedge"
	find_ledge.set_meta("top", foot + height)
	find_ledge.position = Vector3(FIND_LEDGE.x, foot, FIND_LEDGE.z)
	add_child(find_ledge)
	# 502: the wider cap sat across the body top: its bottom face cut the body
	# sides (8 crossings, 26.93 m) and its top was 3 mm under the body top
	# (coplanar row, 450000 cm2). The body now stops 20 mm under the cap bottom
	# and the cap top is the one landing face at height (collision top unchanged).
	Scenery.box(find_ledge, Vector3(FIND_LEDGE_SIZE.x, height - 0.22, FIND_LEDGE_SIZE.y), Vector3(0, (height - 0.22) * 0.5, 0), stone)
	Scenery.box(find_ledge, Vector3(FIND_LEDGE_SIZE.x + 0.3, 0.20, FIND_LEDGE_SIZE.y + 0.3), Vector3(0, height - 0.10, 0), pale)
	Scenery.box(find_ledge, Vector3(FIND_LEDGE_SIZE.x - 0.4, 0.06, FIND_LEDGE_SIZE.y - 0.4), Vector3(0, height + 0.01, 0), moss)
	# A fallen stone at its foot and two chips in the face, so it is a rock in the
	# Falls band and not a floating block.
	var foot_rock := Scenery.box(find_ledge, Vector3(1.1, 0.62, 0.95), Vector3(-2.05, 1.30, 1.25), stone)
	foot_rock.rotation.y = 0.4
	var chip := Scenery.box(find_ledge, Vector3(0.7, 0.5, 0.6), Vector3(1.85, 1.55, -1.15), pale)
	chip.rotation.y = -0.3
	var body := StaticBody3D.new()
	body.name = "FindLedgeBody"
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(FIND_LEDGE_SIZE.x + 0.3, height, FIND_LEDGE_SIZE.y + 0.3)
	shape.shape = box
	shape.position = Vector3(0, height * 0.5, 0)
	body.add_child(shape)
	find_ledge.add_child(body)


## The HUD line for the nearest find in reach, or empty. The meadow asks the
## zone for this, so a find's prompt is written in one place like every other.
func nearest_find_prompt(at: Vector3) -> String:
	for find in finds:
		if not is_instance_valid(find):
			continue
		var line := find.prompt_text()
		if not line.is_empty():
			return line
	return ""


## 238: the finds tick themselves; the island only hands each one the child,
## because a zone is built before the meadow passes the player in.
func _tick_finds(player: Explorer) -> void:
	for find in finds:
		if is_instance_valid(find) and find.explorer != player:
			find.bind(player)


## 267: QA switch, not a game feature. Show every direct child of the runtime
## from the start, so a group that the game holds hidden until its reveal comes
## into view as the child approaches instead of on the reveal frame. Prints how
## many were hidden, so a run says plainly whether there was anything to show.
func _qa_reveal_all() -> void:
	if OS.get_environment("STARLIGHT_QA_REVEAL_ALL_VISIBLE") != "1":
		return
	var hidden := 0
	for child in get_children():
		if not (child is Node3D):
			continue
		if not (child as Node3D).visible:
			hidden += 1
			(child as Node3D).visible = true
	print("REVEAL267 zone=%s hidden_children_shown=%d" % [id, hidden])


## 680: ambient life for the first islands only (AmbientLife.ZONES). The node
## places its own homes beside the arrival path and does nothing per frame for
## a cluster the child is not near.
func _add_ambient_life() -> void:
	if not AmbientLife.ZONES.has(id):
		return
	ambient_life = AmbientLife.new()
	ambient_life.name = "AmbientLife"
	ambient_life.setup(id, definition, _scenery_exclusions())
	add_child(ambient_life)


## 266: QA bisect, not a game feature. Hide exactly one reveal group for the
## whole run so the reveal frame can be timed with that group's first draw
## removed. Names are matched on the runtime's direct children; a child whose
## name is auto-generated is addressed as `unnamed1`, `unnamed2`, in order.
## With no switch set nothing is touched.
func _qa_hide_group() -> void:
	var want := OS.get_environment("STARLIGHT_QA_HIDE_GROUP")
	if want.is_empty():
		return
	var unnamed := 0
	for child in get_children():
		if not (child is Node3D):
			continue
		var label := String(child.name)
		if label.begins_with("@"):
			unnamed += 1
			label = "unnamed%d" % unnamed
		if label.to_lower().findn(want.to_lower()) < 0:
			continue
		(child as Node3D).visible = false
		print("HIDE266 group=%s matched=%s meshes=%d" % [
			label, want, child.find_children("*", "MeshInstance3D", true, false).size()])


## 265: what a reveal group costs to build, printed on every zone build. Four
## lines, measured not guessed, so the note can say where the making goes.
func _timed_build(label: String, step: Callable) -> void:
	var started := Time.get_ticks_msec()
	step.call()
	print("GROUP265 build=%s zone=%s ms=%d" % [label, id, Time.get_ticks_msec() - started])


func _add_curios() -> void:
	var scenery: Node3D = load("res://assets/models/%s-curios.glb" % id).instantiate()
	add_child(scenery)
	for spec: Dictionary in definition.curios:
		var prop := scenery.find_child(spec.model, true, false) as Node3D
		if spec.has("offset"):
			prop.position += AdventureContent.vec(spec.offset)
		var at := {"stone": 0.96, "mote": 1.2, "petal": 0.95, "dust": 0.6}
		var target := ZapTarget.new(Vector3(1.64, 1.45, 1.64))
		prop.add_child(target)
		target.position.y = at.get(spec.kind, 0.55)
		var body := StaticBody3D.new()
		body.collision_layer = 1
		body.collision_mask = 0
		var shape := CollisionShape3D.new()
		var cylinder := CylinderShape3D.new()
		cylinder.radius = 0.52 if spec.kind == "stone" else 0.26
		cylinder.height = 0.9 if spec.kind == "stone" else 0.5
		shape.shape = cylinder
		shape.position.y = cylinder.height * 0.5
		body.add_child(shape)
		prop.add_child(body)
		var item := {"model": prop, "target": target, "ready": 0.0, "spec": spec, "gaze": 0.0, "told": false}
		target.zapped.connect(_zap_curio.bind(item))
		curios.append(item)


func _zap_curio(item: Dictionary) -> void:
	if item.spec.kind == "stone":
		narrated.emit(item.spec.effect)
	elif item.ready <= 0:
		_rest_curio(item)
		narrated.emit(item.spec.effect)
	else:
		narrated.emit(item.spec.regrowth)


func _rest_curio(item: Dictionary) -> void:
	item.ready = float(item.spec.regrow)
	var model: Node3D = item.model
	var tween := model.create_tween()
	tween.tween_property(model, "scale", Vector3(0.70, 0.25, 0.70), 0.22)


func _tick_curios(delta: float, player: Explorer) -> void:
	var camera := player.camera
	var forward := -camera.global_basis.z
	var nearest: Dictionary = {}
	var score := 0.88
	for item in curios:
		if item.ready > 0.0:
			item.ready -= delta
			if item.ready <= 0.0:
				item.model.create_tween().tween_property(item.model, "scale", Vector3.ONE, 0.5)
			continue
		var prop: ZapTarget = item.target
		var ray := prop.global_position - camera.global_position
		var facing := forward.dot(ray.normalized())
		if item.spec.kind == "stone":
			item.gaze = float(item.gaze) + delta if facing > 0.946 and ray.length() < 4.6 else 0.0
			if item.gaze > 0.7 and not item.told:
				item.told = true
				narrated.emit(item.spec.effect)
		elif item.spec.gather and facing >= score and ray.length() < 7.5:
			nearest = item
			score = facing
	for gate: Dictionary in gate_items.values():
		var prop: ZapTarget = gate.target
		var ray := prop.global_position - camera.global_position
		var facing := forward.dot(ray.normalized())
		if ray.length() < 5.7 and not gate.told:
			gate.told = true
			narrated.emit(gate.spec.gate.teach)
		if gate.spec.gate.kind == "drift" and facing >= score and ray.length() < 7.5:
			nearest = gate
			score = facing
	if nearest.is_empty() or not player.using_whisk or not player.zap_held():
		gather_time = 0.0
		gather_target = null
		return
	if gather_target != nearest.target:
		gather_target = nearest.target
		gather_time = 0.0
	gather_time += delta
	if gather_time < 1.7:
		return
	gather_time = 0.0
	if nearest.has("gate"):
		_open_secret_gate(nearest)
	else:
		_rest_curio(nearest)
		bundle_gathered.emit(nearest.spec.kind)
		narrated.emit(catalog.garden.gifts[nearest.spec.kind].gathered if catalog.garden.gifts.has(nearest.spec.kind) else nearest.spec.effect)


func _add_secret_gate(spec: Dictionary) -> void:
	var gate := ZapTarget.new(Vector3(1.6, 1.9, 1.48))
	add_child(gate)
	gate.position = AdventureContent.vec(spec.gate.at) + Vector3.UP * 0.66
	var veil := Scenery.material(Color("#a0e6ff") if spec.gate.kind != "drift" else Color("#90ec90"), 0.33)
	for i in 5:
		var leaf := Scenery.orb(gate, 0.34, Vector3((i - 2) * 0.26, sin(i * 0.7) * 0.56, 0), veil)
		leaf.scale = Vector3(0.75, 1.74, 0.53)
	var item := {"gate": true, "target": gate, "spec": spec, "told": false}
	gate_items[spec.gate.id] = item
	if spec.gate.kind != "drift":
		gate.zapped.connect(_open_secret_gate.bind(item))


func _open_secret_gate(item: Dictionary) -> void:
	var spec: Dictionary = item.spec
	if checkpoint.gates.has(spec.gate.id):
		return
	checkpoint.gates[spec.gate.id] = true
	checkpoint.write()
	item.target.queue_free()
	gate_items.erase(spec.gate.id)
	_add_discovery(spec)
	narrated.emit(spec.gate.open)


func _add_shard() -> void:
	for spec: Dictionary in catalog.hub.ornaments:
		if spec.get("zone") != id or checkpoint.shards.has(spec.id):
			continue
		shard_spec = spec
		var at := AdventureContent.vec(definition.shard)
		var crystal := PrismMesh.new()
		crystal.size = Vector3(0.57, 0.95, 0.42)
		var glow := Scenery.material(AdventureContent.color(int(spec.color)), 0.8)
		shard = Scenery.place(self, crystal, at + Vector3.UP * 1.17, glow)
		Scenery.column(self, 0.72, 0.31, at + Vector3.UP * 0.13, Scenery.material(Color("#7b6d91")))
		Scenery.ring(self, 0.68, 0.07, at + Vector3.UP * 0.32, glow)
		break


func _step_forward(lesson: LessonStation, step: int) -> void:
	var key: String = lesson.definition.id
	var parts: Array = partial_stages.get(key, [])
	if step > parts.size():
		return
	_stage_state(key, false)
	stage_parts[key][0].hide()
	if stage_colliders[key][0]:
		stage_colliders[key][0].set_deferred("collision_layer", 0)
	_show_partial(parts[step - 1], true)


func _show_partial(part: Node3D, showing: bool) -> void:
	part.visible = showing
	var mesh := part.find_child("WalkSurface", true, false)
	if mesh:
		mesh.get_child(0).set_deferred("collision_layer", 1 if showing else 0)
