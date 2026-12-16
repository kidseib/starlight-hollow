extends "res://tools/qa/qa_base.gd"

## One voice line at a time, and a line that waits is not dropped.
##
## Starts a real story line, asks for a conversation line while it speaks, and
## checks the channel: one Ogg stream sounding, the second line queued rather
## than cutting in. Then it lets the story line finish and proves the queued
## line speaks in its turn.

const STORY := ["landmark-cove", "This lighthouse has kept every boat safe. Its light still remembers the way home."]
const WAITING := ["return-grove-7e2b4c11", "A paper lantern in the grove. It is keeping the arch company.", true]


func _scenario() -> void:
	await _wait_control()
	await _go("meadow", true)
	game._record(STORY)
	await _frames(10)
	_check(game.voice.playing, "A story line takes the voice channel")
	var first := _playing_path()
	print("CHANNEL first=%s ogg_playing=%d" % [first.get_file(), _ogg_playing()])
	_check(_ogg_playing() == 1, "Exactly one spoken file sounds at a time (%d)" % _ogg_playing())
	game._record(WAITING)
	await _frames(10)
	print("CHANNEL after_queue=%s ogg_playing=%d queued=%d" % [_playing_path().get_file(), _ogg_playing(), game.line_queue.size()])
	_check(_playing_path() == first, "The story line keeps the channel")
	_check(_ogg_playing() == 1, "Still one spoken file at a time (%d)" % _ogg_playing())
	_check(not game.line_queue.is_empty(), "The waiting line sits on the queue")
	var deadline := Time.get_ticks_msec() + 30000
	var heard := false
	while Time.get_ticks_msec() < deadline:
		if _playing_path().contains("return-grove"):
			heard = true
			break
		await physics_frame
	print("CHANNEL queued_line_heard=%s" % str(heard))
	_check(heard, "The queued line speaks once the story line ends")
	_check(_ogg_playing() == 1, "One spoken file at a time after the changeover (%d)" % _ogg_playing())
	_complete()


func _playing_path() -> String:
	if not is_instance_valid(game) or game.voice.stream == null:
		return ""
	return str(game.voice.stream.resource_path)


## Spoken lines are the only Ogg streams in the game, so this is the count of
## voices that can be heard at once.
func _ogg_playing() -> int:
	var count := 0
	for node in game.find_children("*", "AudioStreamPlayer", true, false):
		var player := node as AudioStreamPlayer
		if player != null and player.playing and player.stream is AudioStreamOggVorbis:
			count += 1
	return count
