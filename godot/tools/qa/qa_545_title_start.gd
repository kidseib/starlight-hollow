# Piece 545 guard B: the Play button always leaves the title screen when it is
# pressed, however the window was launched (headless or windowed).
#
# The old tree only hid the title card at the end of `_begin_play()`'s hidden
# warm-up (0.66-0.82 s on this machine), so the card stayed up after the Play
# press and a run with the click dropped could not see the title left inside
# its wait. Now the press hides the card at once.
#
#   powershell -File godot/tools/qa/windows/qa.ps1 -Out build/qa/545/title \
#     -Scenario tools/qa/qa_545_title_start.gd
#   Godot_v4.7.2-stable_win64_console.exe --headless --path godot \
#     --audio-driver Dummy --script res://tools/qa/qa_545_title_start.gd -- <outdir>
extends "res://tools/qa/qa_base.gd"

## A returning save (three sunbeams, the opening arc open): the Play press goes
## straight to `_begin_play()` and its hidden warm-up, not to the cold open.
const RETURNING_SAVE := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\"],\"ended\":false,\"gates\":[\"falls-mill-sluice\"],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[],\"pages\":{},\"placed\":[],\"profile\":\"normal\",\"quest_items\":[\"grove-letter-s\",\"grove-letter-u\",\"grove-letter-n\",\"falls-paddle-one\",\"falls-paddle-two\",\"falls-paddle-three\"],\"quests\":[\"grove-lost-letters\",\"falls-wheel-repair\"],\"return_lights\":[],\"revision\":83,\"shards\":[],\"solved\":[],\"stars\":[\"grove\"],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\",\"rescue-grove-letter-s\",\"rescue-grove-letter-u\",\"rescue-grove-letter-n\",\"star-shard\",\"star-planted\",\"story-falls-arrive\",\"wick-honey\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"falls\"}"

func _initialize() -> void:
	super._initialize()
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(RETURNING_SAVE)
	f.close()


## The guard presses Play itself, so the harness must leave the title up.
func boot_with_play() -> bool:
	return false


func _scenario() -> void:
	var headless := DisplayServer.get_name() == "headless"
	var tag := "headless" if headless else "windowed"
	print("P545_MODE %s" % tag)
	var hud = game.hud
	await _frames(4)
	_check(hud.start_card.visible, "P545 %s: the title card is up at boot" % tag)
	var button: Button = hud.enter_button
	_check(is_instance_valid(button) and button.visible, "P545 %s: the Play button is on the card" % tag)
	# The press: the button's own pressed signal, the same one a click, Enter,
	# gamepad A or touch fires.
	button.pressed.emit()
	await _frames(3)
	_check(not hud.start_card.visible, "P545 %s: the title card leaves within 3 frames of the Play press" % tag)
	_check(not hud.intro_shade.visible, "P545 %s: the title shade leaves with it" % tag)
	# The press was real: control arrives and the card does not come back.
	var waited := 0
	while waited < 600 and not explorer.active:
		await _frames(1)
		waited += 1
	print("P545_ACTIVE %s frames=%d" % [tag, waited])
	_check(explorer.active, "P545 %s: the child reaches control after Play" % tag)
	await _frames(6)
	_check(not hud.start_card.visible, "P545 %s: the title card stays gone once control arrives" % tag)
	_check(game.entered, "P545 %s: the game marks itself entered" % tag)
	_complete()
