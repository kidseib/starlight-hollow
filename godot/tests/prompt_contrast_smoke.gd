extends SceneTree

## WCAG contrast for the two HUD prompt colors over every authored zone palette.
##
## The prompt is drawn as 17 px #ffe0a3 on a rounded badge whose fill is
## #25273edf. The hint line is 16 px cream #fff2d2 on the same badge. The badge
## is translucent, so the color a child actually sees is the sRGB composite of
## that fill over the scene. This test samples every sky, fog, grass, edge,
## trunk, leaf, crystal, accent, sun and ambient color in content.json, plus
## pure white and pure black, and applies the WCAG 2.x relative-luminance
## formula without a "large text" discount.

const Hud := preload("res://ui/hud.gd")
const BADGE_FILL := Hud.BADGE_FILL
const BADGE_ALPHA := Hud.BADGE_FILL.a
const PROMPT := Hud.PROMPT_TEXT
const CREAM := Hud.HINT_TEXT
const MIN_CONTRAST := 7.0
const ZONES := ["meadow", "grove", "falls", "peaks", "words", "cove", "hollow"]

var errors := 0
var samples := 0
var worst_prompt := 99.0
var worst_cream := 99.0
var worst_prompt_at := ""
var worst_cream_at := ""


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
	for zone_id: String in ZONES:
		_check(zones.has(zone_id), "%s palette is present" % zone_id)
		if not zones.has(zone_id):
			continue
		var palette: Dictionary = zones[zone_id].get("palette", {})
		_check(not palette.is_empty(), "%s palette has colors" % zone_id)
		for key: String in palette:
			var color := _from_rgb_int(int(palette[key]))
			_sample("%s/%s" % [zone_id, key], color)
	# No authored palette can be brighter or darker than these two extremes.
	_sample("white", Color.WHITE)
	_sample("black", Color.BLACK)
	print("Contrast samples: %d" % samples)
	print("Prompt %s worst %.2f:1 at %s (required %.1f:1)" % [PROMPT.to_html(false), worst_prompt, worst_prompt_at, MIN_CONTRAST])
	print("Cream  %s worst %.2f:1 at %s (required %.1f:1)" % [CREAM.to_html(false), worst_cream, worst_cream_at, MIN_CONTRAST])
	_check(samples >= 7 * 10 + 2, "Every zone palette contributed samples")
	_finish()


func _sample(where: String, background: Color) -> void:
	samples += 1
	var badge := Color(
		BADGE_FILL.r * BADGE_ALPHA + background.r * (1.0 - BADGE_ALPHA),
		BADGE_FILL.g * BADGE_ALPHA + background.g * (1.0 - BADGE_ALPHA),
		BADGE_FILL.b * BADGE_ALPHA + background.b * (1.0 - BADGE_ALPHA),
		1.0
	)
	var prompt := _contrast(PROMPT, badge)
	var cream := _contrast(CREAM, badge)
	if prompt < worst_prompt:
		worst_prompt = prompt
		worst_prompt_at = where
	if cream < worst_cream:
		worst_cream = cream
		worst_cream_at = where
	_check(prompt >= MIN_CONTRAST, "Prompt over %s keeps %.2f:1" % [where, prompt])
	_check(cream >= MIN_CONTRAST, "Hint over %s keeps %.2f:1" % [where, cream])


func _contrast(a: Color, b: Color) -> float:
	var la := _luminance(a)
	var lb := _luminance(b)
	return (maxf(la, lb) + 0.05) / (minf(la, lb) + 0.05)


func _luminance(c: Color) -> float:
	return 0.2126 * _linear(c.r) + 0.7152 * _linear(c.g) + 0.0722 * _linear(c.b)


func _linear(channel: float) -> float:
	# WCAG 2.x uses the sRGB transfer function, not a raw 2.2 power.
	return channel / 12.92 if channel <= 0.04045 else pow((channel + 0.055) / 1.055, 2.4)


func _from_rgb_int(value: int) -> Color:
	return Color8((value >> 16) & 0xff, (value >> 8) & 0xff, value & 0xff)


func _check(ok: bool, message: String) -> void:
	if ok:
		print("PASS: " + message)
	else:
		errors += 1
		print("FAIL: " + message)


func _finish() -> void:
	print("Prompt contrast smoke: %d failure(s)" % errors)
	quit(1 if errors else 0)
