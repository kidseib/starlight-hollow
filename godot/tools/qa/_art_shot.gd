extends "res://tools/qa/qa_base.gd"


func _scenario() -> void:
	await _skip_cinematic()
	await _frames(20)
	_unlock_all()
	_cross_arch("peaks")
	await _frames(40)
	await _capture("peaks-arrival")
	_cross_arch("grove")
	await _frames(40)
	await _capture("grove-arrival")
