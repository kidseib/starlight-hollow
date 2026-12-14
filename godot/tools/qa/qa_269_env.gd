extends "res://tools/qa/qa_base.gd"

## 269: proof that `qa.ps1 -Env KEY=VALUE` reaches the Godot process.
##
## 268 lost an experiment because the runner had no such parameter and the run
## went out with the switch off while the note claimed it was on. This probe
## prints what the process actually sees, so a log can be checked instead of
## trusted.
##
##   powershell -File tools/qa/windows/qa.ps1 -Out build/qa/269-env \
##     -Scenario tools/qa/qa_269_env.gd -Env STARLIGHT_QA_NO_VOICE=1


func _scenario() -> void:
	var no_voice := OS.get_environment("STARLIGHT_QA_NO_VOICE")
	var text_only := OS.get_environment("STARLIGHT_QA_CAPTION_TEXT_ONLY")
	print("ENV269 NO_VOICE='%s' CAPTION_TEXT_ONLY='%s'" % [no_voice, text_only])
	_check(no_voice == "1", "STARLIGHT_QA_NO_VOICE reached the Godot process")
	_check(text_only == "", "a switch that was not asked for is not set")
