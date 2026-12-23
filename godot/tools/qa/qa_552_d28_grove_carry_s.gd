# Piece 552 guard (D28): in Letterleaf Grove, with the letter S carried, the
# sleeping letter U at (24, 19) shows the prompt pill in third person and the
# Listen key (R) captions the Grove line "Place the letter S in the Sun Arch
# first." on the HUD (and never the bramble word-puzzle hint).
#   qa.ps1 -Out build/qa/552/d28 -Scenario tools/qa/qa_552_d28_grove_carry_s.gd
# The fixture is a live Grove save in the opening arc (the 551 hand-walk state):
# zone grove, three Meadow sunbeams, no letter rescued, Sun Arch empty.
# On 33adf62 the prompt passes and the R caption fails: the Listen line has an
# empty clip id and `meadow._on_island_narrated` drops empty-clip lines in the
# opening arc. After the 552 fix both hold.
extends "res://tools/qa/qa_base.gd"

const GROVE_SAVE := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\"],\"ended\":false,\"gates\":[],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[],\"pages\":{},\"placed\":[],\"profile\":\"normal\",\"quest_items\":[],\"quests\":[],\"return_lights\":[],\"revision\":26,\"shards\":[],\"solved\":[],\"stars\":[],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"grove\"}"

const WANT_PROMPT := "Place the letter S in the Sun Arch first"
const WANT_LISTEN := "Place the letter S in the Sun Arch first."

var lines: Array = []


func _initialize() -> void:
	super._initialize()
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(GROVE_SAVE)
	f.close()


func _stand(at: Vector3) -> void:
	explorer.global_position = Vector3(at.x, game.island._ground_at(at.x, at.z) + 0.05, at.z)
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	explorer._apply_view()


func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.6)
	_ensure_playing()
	await _frames(8)
	game.island.narrated.connect(func(line: Array) -> void: lines.append(str(line)))
	game.hud.captions_enabled = true
	var island: IslandRuntime = game.island
	var hud = game.hud
	var quest: IslandQuest = island.quest
	var story: GroveStory = island.grove_story
	_check(island.id == "grove" and quest != null and story != null and not quest.complete, "D28: the fixture loads into a live Letterleaf Grove quest")
	# The real rescue path: S is carried, U is still asleep.
	quest._take_item("grove-letter-s", true)
	await _frames(4)
	_check(quest.carrying == "grove-letter-s", "D28: the letter S is carried ('%s')" % quest.carrying)
	var u_node: Node3D = story.entries["grove-letter-u"].node
	_check(not bool(story.entries["grove-letter-u"].done) and u_node.is_visible_in_tree(), "D28: the letter U is still asleep and visible at (24, 19)")
	_check(explorer.third_person, "D28: the guard stands in the default third-person view")
	for d in [1.5, 2.5, 4.0]:
		for whisk in [false, true]:
			explorer.using_whisk = whisk
			_stand(Vector3(u_node.global_position.x, 0, u_node.global_position.z + d))
			await _frames(12)
			var prompt: String = hud.prompt_text
			print("P552_D28 d=%.1f whisk=%s prompt='%s'" % [d, str(whisk), prompt])
			_check(prompt.contains(WANT_PROMPT), "D28: third person, %.1f m, whisk=%s: the prompt names what is missing ('%s')" % [d, str(whisk), prompt])
			_check(not prompt.contains("Find the letter S"), "D28: third person, %.1f m, whisk=%s: the old wording is gone" % [d, str(whisk)])
	# R (Listen) beside the letter U with S carried: the Grove line, not a lesson hint.
	explorer.using_whisk = true
	_stand(Vector3(u_node.global_position.x + 0.4, 0, u_node.global_position.z + 1.3))
	await _frames(12)
	# Let the "You did it!" reward line finish, as it would in play before a child presses R.
	for i in 600:
		if not game.voice.playing:
			break
		await _frames(1)
	await _frames(6)
	for attempt in 2:
		lines.clear()
		game.hud.caption.text = ""
		game.hud.caption_time = 0.0
		await _tap(KEY_R)
		await _seconds(1.0)
		var heard := " ".join(lines)
		var caption := str(game.hud.caption.text)
		await _frames(3)
		var card: bool = game.hud.caption_card.visible
		print("P552_D28_R attempt=%d lines='%s' caption='%s' card=%s time=%.2f active=%s captions=%s hold=%s" % [attempt, heard, caption, str(card), float(game.hud.caption_time), str(explorer.active), str(game.hud.captions_enabled), str(game.hud.captions_held())])
		_check(lines.size() > 0 and lines[0].contains(WANT_LISTEN), "D28: R beside U emits the Grove line to the island ('%s')" % heard)
		_check(caption.contains(WANT_LISTEN), "D28: R beside U shows the Grove line on the HUD caption ('%s')" % caption)
		_check(card, "D28: the caption card is on screen after R (caption_time %.2f)" % float(game.hud.caption_time))
		_check(not caption.contains("mmm... oss") and not caption.contains("zap the stone"), "D28: R does not show the bramble word-puzzle hint ('%s')" % caption)
	# The nearest lesson (the Sleepy Bramble word puzzle) is more than 8 m away, so
	# the absence of its hint above is not an accident of distance.
	var near_lesson: float = 99.0
	var near_name := ""
	for l in island.lessons:
		var gap: float = l.position.distance_to(u_node.global_position)
		if gap < near_lesson:
			near_lesson = gap
			near_name = str(l.name)
	print("P552_D28_LESSON nearest=%s gap=%.2f" % [near_name, near_lesson])
	_check(near_lesson > 8.0, "D28: the nearest lesson (%s) is %.2f m from the letter U" % [near_name, near_lesson])
	_complete()
