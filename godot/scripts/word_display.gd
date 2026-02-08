extends CenterContainer
## Word display component. Shows the current sight word in a styled card.
## Handles click and spacebar input to advance words.

var word_label: Label
var _panel: PanelContainer


func _ready() -> void:
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_STOP

	# Card panel
	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(600, 250)

	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color.WHITE
	panel_style.corner_radius_top_left = 16
	panel_style.corner_radius_top_right = 16
	panel_style.corner_radius_bottom_left = 16
	panel_style.corner_radius_bottom_right = 16
	panel_style.shadow_color = Color(0, 0, 0, 0.1)
	panel_style.shadow_size = 8
	panel_style.shadow_offset = Vector2(0, 4)
	panel_style.content_margin_left = 40
	panel_style.content_margin_right = 40
	panel_style.content_margin_top = 40
	panel_style.content_margin_bottom = 40
	_panel.add_theme_stylebox_override("panel", panel_style)
	add_child(_panel)

	# Word label (large centered text)
	word_label = Label.new()
	word_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	word_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	word_label.add_theme_font_size_override("font_size", 96)
	word_label.add_theme_color_override("font_color", Color(0.1, 0.1, 0.1))
	word_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	word_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_panel.add_child(word_label)

	# Connect to state
	GameState.word_changed.connect(_on_word_changed)
	update_display()


func update_display() -> void:
	var word := GameState.get_current_word()
	if word == "":
		word_label.text = "No words added yet.\nOpen Settings to add words!"
		word_label.add_theme_font_size_override("font_size", 28)
		word_label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))
	else:
		word_label.text = word
		word_label.add_theme_font_size_override("font_size", 96)
		word_label.add_theme_color_override("font_color", Color(0.1, 0.1, 0.1))
	_animate_fade_in()


func _animate_fade_in() -> void:
	word_label.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(word_label, "modulate:a", 1.0, 0.3).set_ease(Tween.EASE_OUT)


func _on_word_changed(_word: String) -> void:
	update_display()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_advance_word()


func _advance_word() -> void:
	GameState.next_word()
	if GameState.speech_enabled and TTSManager.is_supported():
		TTSManager.speak(GameState.get_current_word())
