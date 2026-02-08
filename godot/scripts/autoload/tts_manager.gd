extends Node
## Text-to-speech manager singleton.
## Wraps Godot's DisplayServer TTS API with voice selection and settings support.

var voices: Array[Dictionary] = []
var selected_voice_id: String = ""


func _ready() -> void:
	_load_voices()


func _load_voices() -> void:
	voices = []
	var raw_voices = DisplayServer.tts_get_voices()
	for v in raw_voices:
		voices.append(v)

	# Try to restore the saved voice preference
	if GameState.speech_voice != "" and _voice_exists(GameState.speech_voice):
		selected_voice_id = GameState.speech_voice
	elif voices.size() > 0:
		# Prefer an English voice
		for v in voices:
			var lang := str(v.get("language", ""))
			if lang.to_lower().begins_with("en"):
				selected_voice_id = str(v.get("id", ""))
				break
		# Fallback to first available voice
		if selected_voice_id == "" and voices.size() > 0:
			selected_voice_id = str(voices[0].get("id", ""))


func is_supported() -> bool:
	return voices.size() > 0


func speak(text: String) -> void:
	if not GameState.speech_enabled:
		return
	if selected_voice_id.is_empty():
		return

	# Stop any current speech before starting new
	DisplayServer.tts_stop()

	# DisplayServer.tts_speak(text, voice, volume, pitch, rate, utterance_id, interrupt)
	DisplayServer.tts_speak(
		text,
		selected_voice_id,
		50,  # volume (0-100)
		GameState.speech_pitch,
		GameState.speech_rate,
		0,    # utterance_id
		true  # interrupt
	)


func stop() -> void:
	DisplayServer.tts_stop()


func get_voice_names() -> PackedStringArray:
	var names := PackedStringArray()
	for v in voices:
		names.append(str(v.get("name", "Unknown")))
	return names


func get_voice_info() -> Array[Dictionary]:
	return voices


func set_voice_by_id(voice_id: String) -> void:
	if _voice_exists(voice_id):
		selected_voice_id = voice_id
		GameState.speech_voice = voice_id


func set_voice_by_name(voice_name: String) -> void:
	for v in voices:
		if str(v.get("name", "")) == voice_name:
			selected_voice_id = str(v.get("id", ""))
			GameState.speech_voice = selected_voice_id
			return


func get_current_voice_name() -> String:
	for v in voices:
		if str(v.get("id", "")) == selected_voice_id:
			return str(v.get("name", ""))
	return ""


func get_current_voice_id() -> String:
	return selected_voice_id


func _voice_exists(voice_id: String) -> bool:
	for v in voices:
		if str(v.get("id", "")) == voice_id:
			return true
	return false
