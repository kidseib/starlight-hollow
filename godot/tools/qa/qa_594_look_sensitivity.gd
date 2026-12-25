# Piece 594 guard (item 11, default mouse-look sensitivity):
#   578: mouse yaw was about 0.12 deg/px, so a half turn needed a full desk
#   sweep. This guard boots a new profile (no saved setting), and requires:
#     - a new profile's Look sensitivity default is 2.0 (old: 1.0), twice the
#       old default; the shipped LOOK_STEP is unchanged;
#     - the measured yaw for injected mouse pixels in this window is at least
#       0.25 deg/px (old: about 0.14 deg/px in a 1280x720 window);
#     - the pause menu's Look sensitivity slider still exists and can go above
#       the new default (max 3.0), so a child can ask for more or less.
#   qa.ps1 -Out build/qa/594/look -Scenario tools/qa/qa_594_look_sensitivity.gd
extends "res://tools/qa/qa_base.gd"

const SAVE := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[\"meadow:9\",\"meadow:1\",\"meadow:4\"],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\"],\"ended\":false,\"gates\":[],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[\"peaks\",\"cove\",\"grove\"],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[],\"pages\":{},\"placed\":[],\"profile\":\"dev\",\"quest_items\":[],\"quests\":[],\"return_lights\":[],\"revision\":40,\"shards\":[],\"solved\":[],\"stars\":[],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\",\"star-lantern-lit\",\"star-planted\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"meadow\"}"


var saved_settings := ""
var had_settings := false


func _initialize() -> void:
	super._initialize()
	# New profile: start with no saved comfort settings at all, and put the
	# machine's dev settings back at the end of the run.
	var path := ProjectSettings.globalize_path(StoragePaths.settings_path("dev"))
	had_settings = FileAccess.file_exists(path)
	if had_settings:
		var old := FileAccess.open(path, FileAccess.READ)
		if old != null:
			saved_settings = old.get_as_text()
			old.close()
	DirAccess.remove_absolute(path)
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(SAVE)
	f.close()


func _wait_veil() -> void:
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			return
		await _frames(1)


func _scenario() -> void:
	await _skip_cinematic()
	await _wait_veil()
	await _seconds(0.5)
	_ensure_playing()
	await _frames(8)
	var sens: float = explorer.sensitivity
	var per_px: float = explorer.look_gain_per_pixel()
	print("P594 SENSITIVITY default=%.3f look_step=%.4f rad_per_px_at_canvas=%.6f canvas_deg_per_px=%.4f window_scale=%.4f" % [
		sens, Explorer.LOOK_STEP, per_px, rad_to_deg(per_px), look_window_scale(),
	])
	_check(is_equal_approx(sens, 2.0),
		"594 look: a new profile's Look sensitivity default is 2.0 (old: 1.0; got %.2f)" % sens)
	_check(is_equal_approx(Explorer.LOOK_STEP, 0.0027),
		"594 look: the shipped mouse step is still 0.0027 rad (%.4f)" % Explorer.LOOK_STEP)
	_check(per_px >= 0.0053,
		"594 look: the shipped step times the default asks at least 0.0053 rad per canvas pixel (old 0.0027; got %.4f)" % per_px)
	var measured: bool = await _measure_look_gain()
	var deg_per_px: float = rad_to_deg(look_gain)
	print("P594 LOOK_GAIN measured=%s per_px=%.6f deg_per_px=%.4f window_scale=%.4f sensitivity=%.2f" % [
		str(measured), look_gain, deg_per_px, look_window_scale(), explorer.sensitivity,
	])
	_check(measured and look_gain > 0.0, "594 look: the look gain was measured through the real mouse chain")
	_check(measured and deg_per_px >= 0.25,
		"594 look: a real injected mouse pixel turns at least 0.25 deg in this window (old about 0.14 at 1280x720; got %.4f)" % deg_per_px)
	# The pause menu's comfort slider: still there, still live, and now reaches
	# above the new default so a child can choose more or less.
	game.hud.parent_unlocked = true
	game.hud._show_comfort()
	await _frames(4)
	var look_slider: HSlider = null
	for node in game.hud.comfort.find_children("*", "HSlider", true, false):
		var slider: HSlider = node
		if slider.max_value > 0.5 and (is_equal_approx(slider.min_value, 0.25) or slider.max_value >= 2.5):
			look_slider = slider
			break
	print("P594 SLIDER found=%s min=%.2f max=%.2f value=%.2f" % [
		str(look_slider != null),
		look_slider.min_value if look_slider != null else -1.0,
		look_slider.max_value if look_slider != null else -1.0,
		look_slider.value if look_slider != null else -1.0,
	])
	_check(look_slider != null, "594 look: the comfort screen still has its Look sensitivity slider")
	_check(look_slider != null and is_equal_approx(look_slider.max_value, 3.0),
		"594 look: the slider can go above the new default (max 3.0; old max 2.0; got %.2f)" % (look_slider.max_value if look_slider != null else -1.0))
	_check(look_slider != null and is_equal_approx(look_slider.value, 2.0),
		"594 look: the slider starts at the new default (got %.2f)" % (look_slider.value if look_slider != null else -1.0))
	if look_slider != null:
		look_slider.value = 1.0
		await _frames(2)
		_check(is_equal_approx(explorer.sensitivity, 1.0),
			"594 look: the slider still drives the explorer's sensitivity (got %.2f)" % explorer.sensitivity)
		look_slider.value = 2.0
		await _frames(2)
	game.hud._close_modal(game.hud.comfort)
	await _frames(2)
	var path := ProjectSettings.globalize_path(StoragePaths.settings_path("dev"))
	if had_settings:
		var old := FileAccess.open(path, FileAccess.WRITE)
		if old != null:
			old.store_string(saved_settings)
			old.close()
	else:
		DirAccess.remove_absolute(path)
	_complete()
