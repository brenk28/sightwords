extends Control
## Full-screen settings overlay with word list editing, display options,
## and speech configuration. Built programmatically for reliability.

signal settings_saved

var words_edit: TextEdit
var random_check: CheckBox
var auto_check: CheckBox
var speech_check: CheckBox
var rate_slider: HSlider
var rate_label: Label
var pitch_slider: HSlider
var pitch_label: Label
var voice_option: OptionButton
var speech_controls: VBoxContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP

	# Dim background overlay
	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	bg.color = Color(0, 0, 0, 0.5)
	bg.gui_input.connect(_on_bg_input)
	bg.mouse_filter = MOUSE_FILTER_STOP
	add_child(bg)

	# Center panel
	var panel_container := PanelContainer.new()
	panel_container.anchor_left = 0.5
	panel_container.anchor_top = 0.5
	panel_container.anchor_right = 0.5
	panel_container.anchor_bottom = 0.5
	panel_container.offset_left = -300
	panel_container.offset_top = -280
	panel_container.offset_right = 300
	panel_container.offset_bottom = 280

	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color.WHITE
	panel_style.corner_radius_top_left = 12
	panel_style.corner_radius_top_right = 12
	panel_style.corner_radius_bottom_left = 12
	panel_style.corner_radius_bottom_right = 12
	panel_style.shadow_color = Color(0, 0, 0, 0.15)
	panel_style.shadow_size = 12
	panel_style.content_margin_left = 24
	panel_style.content_margin_right = 24
	panel_style.content_margin_top = 20
	panel_style.content_margin_bottom = 20
	panel_container.add_theme_stylebox_override("panel", panel_style)
	add_child(panel_container)

	# Scroll container for all content
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel_container.add_child(scroll)

	var main_vbox := VBoxContainer.new()
	main_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_vbox.add_theme_constant_override("separation", 12)
	scroll.add_child(main_vbox)

	# --- Header ---
	var header := HBoxContainer.new()
	main_vbox.add_child(header)

	var title := Label.new()
	title.text = "Settings"
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color(0.1, 0.1, 0.1))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)

	var close_btn := Button.new()
	close_btn.text = "X"
	close_btn.flat = true
	close_btn.add_theme_font_size_override("font_size", 18)
	close_btn.pressed.connect(hide_settings)
	header.add_child(close_btn)

	# Description
	var desc := Label.new()
	desc.text = "Configure your sight words and display preferences"
	desc.add_theme_font_size_override("font_size", 14)
	desc.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	main_vbox.add_child(desc)

	main_vbox.add_child(HSeparator.new())

	# --- Word List Section ---
	var word_section_label := Label.new()
	word_section_label.text = "Sight Words List"
	word_section_label.add_theme_font_size_override("font_size", 16)
	word_section_label.add_theme_color_override("font_color", Color(0.2, 0.2, 0.2))
	main_vbox.add_child(word_section_label)

	var word_hint := Label.new()
	word_hint.text = "Enter one word per line"
	word_hint.add_theme_font_size_override("font_size", 13)
	word_hint.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))
	main_vbox.add_child(word_hint)

	words_edit = TextEdit.new()
	words_edit.custom_minimum_size = Vector2(0, 150)
	words_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words_edit.add_theme_font_size_override("font_size", 14)
	main_vbox.add_child(words_edit)

	main_vbox.add_child(HSeparator.new())

	# --- Display Options ---
	var display_label := Label.new()
	display_label.text = "Display Options"
	display_label.add_theme_font_size_override("font_size", 16)
	display_label.add_theme_color_override("font_color", Color(0.2, 0.2, 0.2))
	main_vbox.add_child(display_label)

	random_check = CheckBox.new()
	random_check.text = "Random order"
	random_check.add_theme_font_size_override("font_size", 15)
	main_vbox.add_child(random_check)

	auto_check = CheckBox.new()
	auto_check.text = "Auto-advance (3 seconds)"
	auto_check.add_theme_font_size_override("font_size", 15)
	main_vbox.add_child(auto_check)

	main_vbox.add_child(HSeparator.new())

	# --- Speech Settings ---
	var speech_section := VBoxContainer.new()
	speech_section.add_theme_constant_override("separation", 8)
	main_vbox.add_child(speech_section)

	var speech_header_label := Label.new()
	speech_header_label.text = "Speech Settings"
	speech_header_label.add_theme_font_size_override("font_size", 16)
	speech_header_label.add_theme_color_override("font_color", Color(0.2, 0.2, 0.2))
	speech_section.add_child(speech_header_label)

	speech_check = CheckBox.new()
	speech_check.text = "Read words aloud"
	speech_check.add_theme_font_size_override("font_size", 15)
	speech_check.toggled.connect(_on_speech_toggled)
	speech_section.add_child(speech_check)

	# Speech controls container (toggled by speech_check)
	speech_controls = VBoxContainer.new()
	speech_controls.add_theme_constant_override("separation", 8)
	speech_section.add_child(speech_controls)

	# Speech Rate
	rate_label = Label.new()
	rate_label.text = "Speech Rate: 0.8x"
	rate_label.add_theme_font_size_override("font_size", 14)
	rate_label.add_theme_color_override("font_color", Color(0.4, 0.4, 0.4))
	speech_controls.add_child(rate_label)

	rate_slider = HSlider.new()
	rate_slider.min_value = 0.5
	rate_slider.max_value = 2.0
	rate_slider.step = 0.1
	rate_slider.value = 0.8
	rate_slider.custom_minimum_size = Vector2(0, 24)
	rate_slider.value_changed.connect(_on_rate_changed)
	speech_controls.add_child(rate_slider)

	# Speech Pitch
	pitch_label = Label.new()
	pitch_label.text = "Speech Pitch: 1.0"
	pitch_label.add_theme_font_size_override("font_size", 14)
	pitch_label.add_theme_color_override("font_color", Color(0.4, 0.4, 0.4))
	speech_controls.add_child(pitch_label)

	pitch_slider = HSlider.new()
	pitch_slider.min_value = 0.5
	pitch_slider.max_value = 2.0
	pitch_slider.step = 0.1
	pitch_slider.value = 1.0
	pitch_slider.custom_minimum_size = Vector2(0, 24)
	pitch_slider.value_changed.connect(_on_pitch_changed)
	speech_controls.add_child(pitch_slider)

	# Voice Selection
	var voice_label := Label.new()
	voice_label.text = "Voice"
	voice_label.add_theme_font_size_override("font_size", 14)
	voice_label.add_theme_color_override("font_color", Color(0.4, 0.4, 0.4))
	speech_controls.add_child(voice_label)

	voice_option = OptionButton.new()
	voice_option.add_theme_font_size_override("font_size", 14)
	voice_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	speech_controls.add_child(voice_option)

	main_vbox.add_child(HSeparator.new())

	# --- Action Buttons ---
	var btn_hbox := HBoxContainer.new()
	btn_hbox.add_theme_constant_override("separation", 8)
	main_vbox.add_child(btn_hbox)

	var reset_btn := Button.new()
	reset_btn.text = "Reset to Default"
	reset_btn.add_theme_font_size_override("font_size", 15)
	reset_btn.pressed.connect(_on_reset_pressed)
	btn_hbox.add_child(reset_btn)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_hbox.add_child(spacer)

	var save_btn := Button.new()
	save_btn.text = "Save Changes"
	save_btn.add_theme_font_size_override("font_size", 15)

	var save_style := StyleBoxFlat.new()
	save_style.bg_color = Color(0.31, 0.27, 0.90)  # indigo-600
	save_style.corner_radius_top_left = 6
	save_style.corner_radius_top_right = 6
	save_style.corner_radius_bottom_left = 6
	save_style.corner_radius_bottom_right = 6
	save_style.content_margin_left = 16
	save_style.content_margin_right = 16
	save_style.content_margin_top = 8
	save_style.content_margin_bottom = 8
	save_btn.add_theme_stylebox_override("normal", save_style)
	save_btn.add_theme_color_override("font_color", Color.WHITE)

	var save_hover := save_style.duplicate()
	save_hover.bg_color = Color(0.26, 0.22, 0.80)
	save_btn.add_theme_stylebox_override("hover", save_hover)

	var save_pressed_style := save_style.duplicate()
	save_pressed_style.bg_color = Color(0.22, 0.18, 0.70)
	save_btn.add_theme_stylebox_override("pressed", save_pressed_style)

	save_btn.pressed.connect(_on_save_pressed)
	btn_hbox.add_child(save_btn)


func show_settings() -> void:
	# Populate fields from GameState
	var word_text := ""
	for w in GameState.words:
		if word_text != "":
			word_text += "\n"
		word_text += w
	words_edit.text = word_text

	random_check.button_pressed = GameState.random_order
	auto_check.button_pressed = GameState.auto_advance
	speech_check.button_pressed = GameState.speech_enabled
	rate_slider.value = GameState.speech_rate
	pitch_slider.value = GameState.speech_pitch

	_update_rate_label()
	_update_pitch_label()
	_populate_voices()
	_update_speech_controls_visibility()

	visible = true


func hide_settings() -> void:
	visible = false


func _populate_voices() -> void:
	voice_option.clear()
	voice_option.add_item("Default System Voice")

	var voice_list := TTSManager.get_voice_info()
	var current_id := TTSManager.get_current_voice_id()
	var selected_idx := 0

	for i in range(voice_list.size()):
		var v := voice_list[i]
		var voice_name := str(v.get("name", "Unknown"))
		var lang := str(v.get("language", ""))
		var display_text: String
		if lang != "":
			display_text = "%s (%s)" % [voice_name, lang]
		else:
			display_text = voice_name
		voice_option.add_item(display_text)
		voice_option.set_item_metadata(i + 1, str(v.get("id", "")))
		if str(v.get("id", "")) == current_id:
			selected_idx = i + 1

	voice_option.selected = selected_idx


func _on_save_pressed() -> void:
	# Parse word list
	var lines := words_edit.text.split("\n")
	var word_list := PackedStringArray()
	for line in lines:
		var trimmed := line.strip_edges()
		if trimmed != "":
			word_list.append(trimmed)

	# Apply settings to GameState
	GameState.words = word_list
	GameState.random_order = random_check.button_pressed
	GameState.auto_advance = auto_check.button_pressed
	GameState.speech_enabled = speech_check.button_pressed
	GameState.speech_rate = rate_slider.value
	GameState.speech_pitch = pitch_slider.value

	# Apply voice selection
	var sel := voice_option.selected
	if sel > 0 and sel < voice_option.item_count:
		var voice_id = voice_option.get_item_metadata(sel)
		if voice_id != null and str(voice_id) != "":
			TTSManager.set_voice_by_id(str(voice_id))
	else:
		GameState.speech_voice = ""

	GameState.save_settings()
	GameState.reset_index()
	settings_saved.emit()
	hide_settings()


func _on_reset_pressed() -> void:
	var word_text := ""
	for w in GameState.DEFAULT_WORDS:
		if word_text != "":
			word_text += "\n"
		word_text += w
	words_edit.text = word_text


func _on_bg_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		hide_settings()


func _on_speech_toggled(_enabled: bool) -> void:
	_update_speech_controls_visibility()


func _update_speech_controls_visibility() -> void:
	speech_controls.visible = speech_check.button_pressed


func _on_rate_changed(_value: float) -> void:
	_update_rate_label()


func _on_pitch_changed(_value: float) -> void:
	_update_pitch_label()


func _update_rate_label() -> void:
	rate_label.text = "Speech Rate: %.1fx" % rate_slider.value


func _update_pitch_label() -> void:
	pitch_label.text = "Speech Pitch: %.1f" % pitch_slider.value
