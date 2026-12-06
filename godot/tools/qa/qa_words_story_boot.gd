extends "res://tools/qa/qa_base.gd"

## Separate-process evidence for Page Puff's ending. The parent capture writes
## the save and launches this scenario in a new Godot process after its own
## in-process rebuild; this script only loads that save, walks to the stand and
## asserts the earned page, framed art, lamp and unchosen-card guard.

func _scenario() -> void:
	capture_enabled = false
	await _skip_cinematic()
	if game.island.id != "words":
		game._travel("words")
		await _frames(12)
	_check(game.island.id == "words", "A separate OS process reaches Letterleaf Grove")
	var story := game.island.page_story as PagePuffStory
	_check(story != null and story.chosen_id == PagePuffStory.STARRY, "A separate OS process loads the remembered daring ending")
	_check(story != null and story.page.visible and story.page_frame.visible and story.page_starry.visible, "A separate OS process restores the framed daring page")
	_check(story != null and story.starry_tableau.visible and story.lamp.light_energy > 0.0, "A separate OS process restores the shelf and warm lamp")
	_check(story != null and story.targets[PagePuffStory.MOSSY].collision_layer == 0, "A separate OS process keeps the unchosen card inert")
	_check(game.progress.story_pages.size() == 1 and game.progress.story_pages.has(PagePuffStory.STARRY), "A separate OS process does not duplicate the ending page")
	game.hud.toggle_codex()
	game.hud.codex_page = 1
	game.hud._render_codex()
	var pages_label := game.hud.codex_content.get_child(2) as Label
	_check(pages_label != null and pages_label.text == "Story pages   1", "A separate OS process shows one Story page in the Codex")
	var ending_label := game.hud.codex_content.get_child(3) as Label
	_check(ending_label != null and ending_label.text == "Page Puff's ending   The Daring Ending", "A separate OS process names the daring ending in the Codex")
	game.hud._close_codex()
