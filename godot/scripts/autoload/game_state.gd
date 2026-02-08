extends Node
## Global state management singleton for the Sight Words application.
## Manages the word list, current index, display settings, and persistence.

signal word_changed(word: String)
signal index_changed(index: int)
signal settings_changed()

var words: PackedStringArray = []
var current_index: int = 0
var random_order: bool = false
var auto_advance: bool = false
var speech_enabled: bool = true
var speech_rate: float = 0.8
var speech_pitch: float = 1.0
var speech_voice: String = ""

const CONFIG_PATH = "user://settings.cfg"

const DEFAULT_WORDS: PackedStringArray = [
	"I", "the", "am", "like", "to", "a", "have", "he", "is", "we",
	"my", "make", "for", "me", "with", "are", "that", "of", "they", "you",
	"do", "one", "two", "three", "four", "five", "here", "go", "from", "yellow",
	"what", "when", "why", "who", "come", "play", "any", "down", "her", "how",
	"away", "give", "little", "funny", "were", "some", "find", "again", "over", "all",
	"now", "pretty", "brown", "black", "white", "good", "open", "could", "please", "want",
	"every", "be", "saw", "our", "eat", "soon", "walk", "into", "there"
]


func _ready() -> void:
	load_settings()
	if words.is_empty():
		words = DEFAULT_WORDS.duplicate()


func get_current_word() -> String:
	if words.is_empty():
		return ""
	if current_index < 0 or current_index >= words.size():
		current_index = 0
	return words[current_index]


func next_word() -> void:
	if words.is_empty():
		return

	if random_order:
		if words.size() > 1:
			var new_index := current_index
			while new_index == current_index:
				new_index = randi() % words.size()
			current_index = new_index
	else:
		current_index = (current_index + 1) % words.size()

	index_changed.emit(current_index)
	word_changed.emit(get_current_word())


func reset_index() -> void:
	current_index = 0
	index_changed.emit(current_index)
	word_changed.emit(get_current_word())


func get_word_count() -> int:
	return words.size()


func save_settings() -> void:
	var config := ConfigFile.new()
	var words_array: Array = []
	for w in words:
		words_array.append(w)
	config.set_value("words", "list", words_array)
	config.set_value("display", "random_order", random_order)
	config.set_value("display", "auto_advance", auto_advance)
	config.set_value("speech", "enabled", speech_enabled)
	config.set_value("speech", "rate", speech_rate)
	config.set_value("speech", "pitch", speech_pitch)
	config.set_value("speech", "voice", speech_voice)
	config.save(CONFIG_PATH)
	settings_changed.emit()


func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(CONFIG_PATH) != OK:
		words = DEFAULT_WORDS.duplicate()
		return

	var loaded_words = config.get_value("words", "list", [])
	if loaded_words is Array and loaded_words.size() > 0:
		words = PackedStringArray()
		for w in loaded_words:
			words.append(str(w))
	else:
		words = DEFAULT_WORDS.duplicate()

	random_order = config.get_value("display", "random_order", false)
	auto_advance = config.get_value("display", "auto_advance", false)
	speech_enabled = config.get_value("speech", "enabled", true)
	speech_rate = config.get_value("speech", "rate", 0.8)
	speech_pitch = config.get_value("speech", "pitch", 1.0)
	speech_voice = config.get_value("speech", "voice", "")
